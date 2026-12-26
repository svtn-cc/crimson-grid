#ifdef NUMINA_ENABLED
/**
 * Connects character creation to the saved Numina sheet and validates dot changes.
 */
/datum/preference_middleware/numina
	action_delegations = list("numina_update" = PROC_REF(update_selection))

/**
 * Build the shared Path descriptions and dice pools for the character menu.
 */
/datum/preference_middleware/numina/get_constant_data()
	var/list/paths = list()
	for(var/path_id in GLOB.numina_paths)
		var/datum/discipline/numina/path = GLOB.disciplines[GLOB.numina_paths[path_id]]
		if(length(path.rank_names) != NUMINA_MAX_RANK)
			CRASH("Invalid rank names on [path.type]")
		var/list/ranks = list()
		for(var/i in 1 to NUMINA_MAX_RANK)
			// A rank can list different stats or a plain label such as "no roll".
			var/pool = path.roll_overrides?["[i]"] || path.dice_pool
			if(islist(pool))
				var/list/names = list()
				for(var/datum/st_stat/stat_type as anything in pool)
					names += stat_type::name
				pool = names.Join(" + ")
			ranks += list(list("name" = path.rank_names[i], "roll" = pool))
		paths += list(list(
			"id" = path_id,
			"class_id" = path.numina_class,
			"name" = path.name,
			"desc" = path.desc,
			"icon" = initial(path.icon),
			"icon_state" = path.icon_state,
			"max_level" = length(ranks),
			"ranks" = ranks,
		))
	return paths

/**
 * Lock only slots that this player has already used in the current round.
 *
 * Arguments:
 * * user - Player using the character menu.
 */
/datum/preference_middleware/numina/proc/is_locked(mob/user)
	return "[preferences.default_slot]" in user.persistent_client.joined_as_slots

/**
 * Send the selected class and its ranks so the UI can draw the right tab.
 *
 * Arguments:
 * * user - Player using the character menu.
 */
/datum/preference_middleware/numina/get_ui_data(mob/user)
	var/datum/preference/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	// TGUI merges updates: omitting the key would keep the previous slot's tab.
	if(!sheet.visible_in_page(preferences))
		return list("numina" = null)
	var/list/selection = preferences.numina_sheet()
	var/class_id = selection?["class"]
	if(!class_id)
		return list("numina" = null)
	// Name the granted Paths so the player does not spend dots on something already given.
	var/list/granted = list()
	var/list/grants = preferences.read_preference(/datum/preference/numina_admin/grants)
	for(var/path_id, rank in grants)
		var/datum/discipline/numina/path = GLOB.numina_paths[path_id]
		granted += "[path::name] [rank]"
	return list("numina" = list(
		"name" = GLOB.numina_classes[class_id],
		"budget" = preferences.numina_budget(numina_pool(class_id)),
		"locked" = is_locked(user),
		"selection" = selection,
		"granted" = granted,
	))

/**
 * Handle class changes here so the portrait picker cannot submit its own ranks.
 *
 * Return TRUE for every Numina request, including rejected choices, to stop normal writes.
 *
 * Arguments:
 * * user - Player using the character menu.
 * * preference - Text key of the preference being changed.
 * * value - Class ID as text, or numina_none to clear the selection.
 */
/datum/preference_middleware/numina/pre_set_preference(mob/user, preference, value)
	if(preference != "numina_selection")
		return FALSE
	var/datum/preference/choiced/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	if(!sheet.visible_in_page(preferences) || is_locked(user) || !(value in sheet.get_choices()))
		return TRUE
	var/list/selection = preferences.read_preference(sheet.type)
	if(value != "numina_none" && !preferences.numina_class_allowed(value))
		to_chat(user, span_warning("Этот класс вам недоступен."))
		return TRUE
	if(value != sheet.compile_ui_data(user, selection))
		var/list/new_sheet = value == "numina_none" ? list() : list("class" = value, "paths" = list())
		preferences.update_preference(sheet, new_sheet)
	return TRUE

/**
 * Apply one rank change to the current slot. Never trust a full sheet from the client.
 *
 * Return FALSE for stale slots, invalid ranks or changes the player cannot afford.
 *
 * Arguments:
 * * params - Slot, class, Path ID and new rank submitted by the picker.
 * * user - Player using the character menu.
 */
/datum/preference_middleware/numina/proc/update_selection(list/params, mob/user)
	var/datum/preference/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	if(!sheet.visible_in_page(preferences) || is_locked(user) || params["slot"] != preferences.default_slot)
		return FALSE
	var/list/current = preferences.numina_sheet()
	if(!current?["class"] || params["class"] != current["class"])
		return FALSE
	var/path_id = params["path"]
	var/rank = params["rank"]
	if(!istext(path_id) || !numina_valid_rank(rank))
		return FALSE
	var/datum/discipline/numina/path = GLOB.numina_paths[path_id]
	if(!path || path::numina_class != current["class"])
		return FALSE
	if(!numina_can_spend(current["paths"], path_id, rank, preferences.numina_budget(numina_pool(current["class"]))))
		return FALSE
	return preferences.update_preference(sheet, numina_edit_path(current, path_id, rank))
#endif
