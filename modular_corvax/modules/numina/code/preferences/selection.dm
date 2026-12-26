#ifdef NUMINA_ENABLED
/**
 * Check if the account may play this class. Admins can still grant any class for the current round.
 *
 * Arguments:
 * * class_id - Text ID of the Numina class.
 */
/datum/preferences/proc/numina_class_allowed(class_id)
	switch(class_id)
		if(NUMINA_FAITH)
			return has_whitelist(WHITELIST_TRUE_FAITH)
		if(NUMINA_PSYCHIC)
			return has_whitelist(WHITELIST_NUMINA_PSYCHIC)
		if(NUMINA_HEDGE)
			return has_whitelist(WHITELIST_NUMINA_HEDGE)
	return FALSE

/**
 * Accept whole ranks only. Zero means remove the Path, not a saved rank.
 *
 * Arguments:
 * * rank - Candidate number from the editor or the save file.
 */
/proc/numina_valid_rank(rank)
	return IS_FINITE(rank) && ISINTEGER(rank) && rank >= 0 && rank <= NUMINA_MAX_RANK

/**
 * Build a new sheet so a rejected edit cannot change the cached ranks.
 *
 * The class stays selected without any Paths, so the player's tab does not close.
 *
 * Arguments:
 * * current - Existing sheet with a class ID and a map of Path ranks.
 * * path_id - Text ID of a Path from the class in the sheet.
 * * rank - Whole number from 0 to 5. Zero removes the Path.
 */
/proc/numina_edit_path(list/current, path_id, rank)
	var/list/current_paths = current["paths"]
	var/list/paths = current_paths.Copy()
	if(rank)
		paths[path_id] = rank
	else
		paths -= path_id
	return list("class" = current["class"], "paths" = paths)

/**
 * Combine the player's own dots with admin grants. The higher rank wins for each Path.
 *
 * Arguments:
 * * own - Ranks the player bought, keyed by Path ID. Null if there are none.
 * * granted - Ranks given by an admin, keyed by Path ID.
 */
/proc/numina_merge_ranks(list/own, list/granted)
	var/list/ranks = own ? own.Copy() : list()
	for(var/path_id, rank in granted)
		ranks[path_id] = max(ranks[path_id], rank)
	return ranks

/**
 * Explain why a granted Path keeps this character out of the round, or return null.
 *
 * An admin can grant any Path mid-round. The whitelist matters when the character joins again.
 */
/datum/preferences/proc/get_numina_access_problem()
	if(read_preference(/datum/preference/choiced/splats) != SPLAT_NONE)
		return null
	var/list/grants = read_preference(/datum/preference/numina_admin/grants)
	for(var/path_id in grants)
		var/datum/discipline/numina/path = GLOB.numina_paths[path_id]
		var/class_id = path::numina_class
		if(!numina_class_allowed(class_id))
			return "Персонажу выдан Путь \"[path::name]\", а для класса \"[GLOB.numina_classes[class_id]]\" нужен отдельный вайтлист. Подайте заявку в Discord или попросите администрацию снять этот Путь."

/**
 * Ignore a saved class after access is revoked without deleting the player's choices.
 *
 * Return null when the character cannot use the saved selection.
 */
/datum/preferences/proc/numina_sheet()
	var/datum/preference/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	var/list/value = read_preference(sheet.type)
	if(sheet.is_accessible(src) && numina_class_allowed(value["class"]) && sheet.is_valid(value, src))
		return value

/**
 * Base for values that only admins can change. Each one is a list saved in the character slot.
 */
/datum/preference/numina_admin
	abstract_type = /datum/preference/numina_admin
	savefile_identifier = PREFERENCE_CHARACTER
	can_randomize = FALSE
	should_update_preview = FALSE

/**
 * Hide the value from the menu and reject player edits. Admins write it directly.
 *
 * Arguments:
 * * preferences - Character preferences used to check account access.
 */
/datum/preference/numina_admin/is_accessible(datum/preferences/preferences)
	..()
	return FALSE

/**
 * Start new characters with nothing set by an admin.
 */
/datum/preference/numina_admin/create_default_value()
	return list()

/**
 * Accept any list. Reading the value has already removed the invalid entries.
 *
 * Arguments:
 * * value - List with the entries set by an admin.
 * * preferences - Character preferences that own the value.
 */
/datum/preference/numina_admin/is_valid(value, datum/preferences/preferences)
	return islist(value)

/**
 * Do nothing here. The class preference applies grants together with the player's own dots.
 *
 * Arguments:
 * * target - Character receiving the preferences.
 * * value - List with the entries set by an admin.
 * * preferences - Character preferences that own the value.
 */
/datum/preference/numina_admin/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/**
 * Paths given to this character by an admin. They can come from any class.
 *
 * This is separate from the player's sheet, so changing the class does not erase them.
 */
/datum/preference/numina_admin/grants
	savefile_key = "numina_grants"

/**
 * Drop unknown Paths and broken ranks, so one bad entry does not cost the other grants.
 *
 * Arguments:
 * * input - Saved value. Grants must be a list of ranks keyed by Path ID.
 * * preferences - Character preferences that own the grants.
 */
/datum/preference/numina_admin/grants/deserialize(input, datum/preferences/preferences)
	if(!islist(input))
		return null
	var/list/saved = input
	var/list/grants = list()
	for(var/path_id in saved)
		if(!istext(path_id) || !GLOB.numina_paths[path_id])
			continue
		var/rank = saved[path_id]
		if(rank && numina_valid_rank(rank))
			grants[path_id] = rank
	return grants

/**
 * Stores the chosen class and Path ranks together in one character preference.
 */
/datum/preference/choiced/numina
	category = PREFERENCE_CATEGORY_FEATURES
	priority = PREFERENCE_PRIORITY_WORLD_OF_DARKNESS
	main_feature_name = "Нумина"
	should_generate_icons = TRUE
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "numina_selection"
	can_randomize = FALSE
	should_update_preview = FALSE

/**
 * Include an explicit empty choice so players can remove their class.
 */
/datum/preference/choiced/numina/init_possible_values()
	return list("numina_none") + assoc_to_keys(GLOB.numina_classes)

/**
 * Match each class ID to its icon in the portrait picker.
 *
 * Arguments:
 * * value - Class ID as text, including numina_none for the empty choice.
 */
/datum/preference/choiced/numina/icon_for(value)
	return uni_icon('modular_corvax/modules/numina/icons/numina.dmi', value)

/**
 * Send display names separately so translated labels never become save keys.
 */
/datum/preference/choiced/numina/compile_constant_data()
	. = ..()
	.[CHOICED_PREFERENCE_DISPLAY_NAMES] = list("numina_none" = "Без Нумины") + GLOB.numina_classes

/**
 * Show the picker only to mortals with at least one class unlocked.
 *
 * Arguments:
 * * preferences - Character preferences used to check account access.
 */
/datum/preference/choiced/numina/is_accessible(datum/preferences/preferences)
	if(!..() || preferences.read_preference(/datum/preference/choiced/splats) != SPLAT_NONE)
		return FALSE
	for(var/class_id in GLOB.numina_classes)
		if(preferences.numina_class_allowed(class_id))
			return TRUE
	return FALSE

/**
 * Show only the class in the portrait picker and hide it if its access was revoked.
 *
 * The picker expects a single ID, not the full list of ranks.
 *
 * Arguments:
 * * user - Player using the character menu.
 * * value - Saved sheet containing the selected class and Path ranks.
 */
/datum/preference/choiced/numina/compile_ui_data(mob/user, list/value)
	return user?.client?.prefs.numina_class_allowed(value["class"]) ? value["class"] : "numina_none"

/**
 * Start new characters without a class, even if the account has access.
 */
/datum/preference/choiced/numina/create_default_value()
	return list()

/**
 * Read the full sheet instead of the single ID expected by a normal choice preference.
 *
 * Arguments:
 * * input - Saved value. A Numina sheet must be a list.
 * * preferences - Character preferences used to check account access.
 */
/datum/preference/choiced/numina/deserialize(input, datum/preferences/preferences)
	return islist(input) ? input : null

/**
 * Check only the shape of the sheet, so it can still be saved after a whitelist was revoked.
 *
 * Access and the dot budget are checked where the sheet is edited or applied.
 *
 * Arguments:
 * * value - Candidate sheet, or an empty list for no Numina.
 * * preferences - Character preferences used to check account access.
 */
/datum/preference/choiced/numina/is_valid(list/value, datum/preferences/preferences)
	if(!islist(value))
		return FALSE
	if(!length(value))
		return TRUE
	var/class_id = value["class"]
	var/list/paths = value["paths"]
	if(length(value) != 2 || !istext(class_id) || !GLOB.numina_classes[class_id] || !islist(paths))
		return FALSE
	for(var/path_id in paths)
		if(!istext(path_id))
			return FALSE
		var/datum/discipline/numina/path = GLOB.numina_paths[path_id]
		var/rank = paths[path_id]
		if(!path || path::numina_class != class_id || !rank || !numina_valid_rank(rank))
			return FALSE
	return TRUE

/**
 * Copy the player's dots and admin grants before spawn. The job handler adds the buttons later.
 *
 * Arguments:
 * * target - Character receiving the saved ranks before job assignment.
 * * value - Saved sheet as a list, or an empty list for no Numina.
 * * preferences - Character preferences used to check account access.
 */
/datum/preference/choiced/numina/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	if(isdummy(target))
		return
	// Reapplying preferences must not replace a character's live ranks.
	var/datum/component/numina/numina = target.GetComponent(/datum/component/numina)
	if(numina?.original_mind)
		return
	var/list/paths
	if(preferences.read_preference(/datum/preference/choiced/splats) == SPLAT_NONE)
		// Grants need no check here. get_join_problem() already stops players without access.
		var/list/own
		if(is_valid(value, preferences) && preferences.numina_class_allowed(value["class"]))
			own = value["paths"]
		paths = numina_merge_ranks(own, preferences.read_preference(/datum/preference/numina_admin/grants))
	if(!length(paths))
		if(numina)
			qdel(numina)
		return
	if(!numina)
		numina = target.AddComponent(/datum/component/numina)
	numina.selected_paths = paths
#endif
