#ifdef NUMINA_ENABLED
/**
 * Reject clicks if the player reconnected or changed slots while the editor was open.
 *
 * Return FALSE if the editor no longer points to the same preferences.
 */
/datum/admin_preference_editor/proc/numina_target_valid()
	if(not_found || !target_prefs || !target_ckey || !selected_slot || selected_slot != target_prefs.default_slot)
		return FALSE
	var/client/connected = GLOB.directory[target_ckey]
	// An offline copy must not overwrite the player's new session.
	if(loaded_offline)
		return !connected && target_prefs.parent?.ckey == target_ckey
	return connected?.prefs == target_prefs

/**
 * Explain why the slot cannot be saved. The live body can still receive the edit.
 *
 * Return the reason as text, or null if the selected slot can be changed.
 *
 * Arguments:
 * * connected - Current client of the selected account, or null if offline.
 */
/datum/admin_preference_editor/proc/numina_slot_block(client/connected)
	if(!target_prefs.has_character_in_slot(selected_slot))
		return "В выбранном слоте нет персонажа."
	if(!target_prefs.savefile.path)
		return "У аккаунта нет файла сохранения."
	if(target_prefs.read_preference(/datum/preference/choiced/splats) != SPLAT_NONE)
		return "[target_prefs.read_preference(/datum/preference/name/real_name)] не смертный."
	// Closing the character menu would overwrite an admin edit with the player's draft.
	if(length(connected?.screen_maps))
		return "У игрока открыто меню создания персонажа."

/**
 * Explain why the current body cannot receive a grant. This does not block saving.
 *
 * Return the reason as text, or null if the current body can receive changes.
 *
 * Arguments:
 * * connected - Current client of the selected account, or null if offline.
 */
/datum/admin_preference_editor/proc/numina_body_block(client/connected)
	if(!connected)
		return "Игрок не в сети."
	var/mob/living/carbon/human/body = connected.mob
	if(!ishuman(body))
		return "Игрок не управляет человеком."
	if(body.stat == DEAD)
		return "Текущий персонаж мёртв."
	if(!ismundane(body))
		return "Текущий персонаж не смертный."
	if(!body.mind)
		return "У текущего тела нет разума."
	var/datum/component/numina/numina = body.GetComponent(/datum/component/numina)
	if(numina?.original_mind && !numina.is_practitioner())
		return "Игрок управляет чужим телом."

/**
 * Build the admin cards and show which changes will last beyond this round.
 *
 * Return null if the target changed. The window itself already checks admin rights.
 */
/datum/admin_preference_editor/proc/numina_data()
	if(!numina_target_valid())
		return null
	var/client/connected = GLOB.directory[target_ckey]
	var/slot_block = numina_slot_block(connected)
	var/body_block = numina_body_block(connected)
	var/mob/living/carbon/human/body = body_block ? null : connected.mob
	var/datum/component/numina/numina = body?.GetComponent(/datum/component/numina)
	var/list/sheet = target_prefs.read_preference(/datum/preference/choiced/numina)
	var/list/shown_paths
	// Show live ranks when the dots can only change the current body.
	if(slot_block)
		shown_paths = numina?.selected_paths
	else
		shown_paths = numina_merge_ranks(sheet["paths"], target_prefs.read_preference(/datum/preference/numina_admin/grants))
	var/list/paths = list()
	for(var/path_id, path_type in GLOB.numina_paths)
		var/datum/discipline/numina/path = path_type
		paths += list(list(
			"id" = path_id,
			"name" = path::name,
			"desc" = path::desc,
			"icon" = path::icon,
			"icon_state" = path::icon_state,
			"max_level" = NUMINA_MAX_RANK,
			"category" = GLOB.numina_classes[path::numina_class],
			"level" = shown_paths?[path_id] || 0,
			"live_level" = numina?.selected_paths?[path_id] || 0,
		))
	var/list/pools = list()
	for(var/pool, pool_name in GLOB.numina_pools)
		var/spent = 0
		// Only the player's own dots use the pool. Admin grants are free.
		if(numina_pool(sheet["class"]) == pool)
			for(var/path_id, rank in sheet["paths"])
				spent += rank
		pools += list(list(
			"id" = pool,
			"name" = pool_name,
			"dots" = target_prefs.numina_budget(pool),
			"max" = numina_max_dots(pool),
			"spent" = spent,
		))
	var/list/data = list(
		"paths" = paths,
		"pools" = pools,
		"slot_block" = slot_block,
		"body_block" = body_block,
		"body" = null,
	)
	if(body)
		data["body"] = list(
			"ref" = REF(body),
			"name" = body.real_name,
			"will" = body.st_get_stat(STAT_TEMPORARY_WILLPOWER),
			"maximum" = body.st_get_stat(STAT_PERMANENT_WILLPOWER),
		)
	return data

/**
 * Check the target again, then log only the changes that succeeded.
 *
 * A rank edit may affect the slot, the live body or both. Return TRUE if anything changed.
 *
 * Arguments:
 * * user - Admin using the preference editor.
 * * params - Operation, account, slot, body reference and requested change.
 */
/datum/admin_preference_editor/proc/numina_act(mob/user, list/params)
	if(!numina_target_valid())
		return FALSE
	if(params["ckey"] != target_ckey || params["slot"] != selected_slot)
		return FALSE
	var/client/connected = GLOB.directory[target_ckey]
	var/mob/living/carbon/human/body = numina_body_block(connected) ? null : connected.mob
	var/operation = params["operation"]
	var/detail
	var/scope
	if(operation == "rank")
		var/path_id = params["path"]
		var/rank = params["rank"]
		if(!istext(path_id) || !numina_valid_rank(rank))
			return FALSE
		if(!GLOB.numina_paths[path_id])
			return FALSE
		var/slot_block = numina_slot_block(connected)
		// A click meant for this round must not save if the player just closed their menu.
		if(params["save"] != !slot_block || params["body"] != (body ? REF(body) : null))
			to_chat(user, span_warning("Персонаж или доступность слота изменились. Обновите редактор."))
			return FALSE
		// The slot and the body can belong to different characters. Change each separately.
		if(!slot_block && numina_save_rank(path_id, rank))
			scope = "slot [selected_slot]"
		if(body && numina_apply_rank(body, path_id, rank))
			scope = scope ? "[scope], round [REF(body)]" : "round [REF(body)]"
		if(!scope)
			return FALSE
		detail = "[path_id]: [rank]"
	else if(operation == "dots")
		var/pool = params["pool"]
		var/amount = params["amount"]
		if(!istext(pool) || !GLOB.numina_pools[pool] || !IS_FINITE(amount) || !ISINTEGER(amount) || amount < 0 || amount > numina_max_dots(pool))
			return FALSE
		if(numina_slot_block(connected) || !numina_save_dots(pool, amount))
			return FALSE
		scope = "slot [selected_slot]"
		detail = "[pool] dots: [amount]"
	else if(operation == "will")
		if(!body || REF(body) != params["body"])
			return FALSE
		detail = numina_restore_willpower(body, params["full"])
		if(!detail)
			return FALSE
		scope = "round [REF(body)]"
	else
		return FALSE
	log_admin("[key_name(user)] changed Numina for [target_ckey] ([scope]): [detail].")
	message_admins("[key_name_admin(user)] changed Numina for [target_ckey] ([scope]): [detail].")
	return TRUE
#endif
