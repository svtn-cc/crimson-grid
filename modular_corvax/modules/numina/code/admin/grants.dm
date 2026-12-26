#ifdef NUMINA_ENABLED
/**
 * Save one Path for the next spawn. The player may be using a different body now.
 *
 * Grants are stored apart from the player's sheet, so they can mix classes and survive a class change.
 * Return FALSE if the slot has nothing to remove.
 *
 * Arguments:
 * * path_id - Text ID of the Path in the Numina catalog.
 * * rank - Whole number from 0 to 5. Zero removes the Path.
 */
/datum/admin_preference_editor/proc/numina_save_rank(path_id, rank)
	var/datum/preference/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	var/datum/preference/grant_entry = GLOB.preference_entries[/datum/preference/numina_admin/grants]
	var/list/current = target_prefs.read_preference(sheet.type)
	var/list/saved_grants = target_prefs.read_preference(grant_entry.type)
	var/own_rank = current["paths"]?[path_id] || 0
	if(!rank && !own_rank && !saved_grants[path_id])
		return FALSE
	var/list/grants = saved_grants.Copy()
	// The higher rank wins at spawn, so store a grant only when it beats the player's own dots.
	if(rank > own_rank)
		grants[path_id] = rank
	else
		grants -= path_id
	target_prefs.write_preference(grant_entry, grants)
	// Lower the player's own dots too, or they would keep the Path above the requested rank.
	if(own_rank > rank)
		target_prefs.write_preference(sheet, numina_edit_path(current, path_id, rank))
	return target_prefs.save_character()

/**
 * Set how many dots the character has in one pool. Ranks the player already bought stay.
 *
 * Arguments:
 * * pool - Text ID of the pool.
 * * amount - New whole number of dots, from zero to the size of the largest class.
 */
/datum/admin_preference_editor/proc/numina_save_dots(pool, amount)
	var/datum/preference/dots_entry = GLOB.preference_entries[/datum/preference/numina_admin/dots]
	var/list/saved_dots = target_prefs.read_preference(dots_entry.type)
	var/list/dots = saved_dots.Copy()
	dots[pool] = amount
	target_prefs.write_preference(dots_entry, dots)
	return target_prefs.save_character()

/**
 * Change one Path on the current body without copying the saved character's other Paths.
 *
 * Return FALSE if the body has nothing to remove.
 *
 * Arguments:
 * * body - Living mortal currently controlled by the selected player.
 * * path_id - Text ID of the Path in the Numina catalog.
 * * rank - Whole number from 0 to 5. Zero removes the Path.
 */
/datum/admin_preference_editor/proc/numina_apply_rank(mob/living/carbon/human/body, path_id, rank)
	var/datum/component/numina/active_sheet = body.GetComponent(/datum/component/numina)
	if(!rank && !active_sheet?.selected_paths?[path_id])
		return FALSE
	if(!active_sheet)
		active_sheet = body.AddComponent(/datum/component/numina)
	// A body spawned without a job has a sheet but no owner yet, so its buttons would never appear.
	active_sheet.bind_character(body.mind)
	active_sheet.set_path_rank(path_id, rank)
	return TRUE

/**
 * Restore one point or fill the pool. Return the actual change for the admin log.
 *
 * Return null if the pool did not increase. This never changes permanent Willpower.
 *
 * Arguments:
 * * body - Living mortal currently controlled by the selected player.
 * * full - Boolean. TRUE fills the pool, FALSE restores one point.
 */
/datum/admin_preference_editor/proc/numina_restore_willpower(mob/living/carbon/human/body, full)
	var/current = body.st_get_stat(STAT_TEMPORARY_WILLPOWER)
	var/maximum = body.st_get_stat(STAT_PERMANENT_WILLPOWER)
	if(current >= maximum)
		return
	body.st_change_stat(STAT_TEMPORARY_WILLPOWER, full ? maximum - current : 1)
	var/after = body.st_get_stat(STAT_TEMPORARY_WILLPOWER)
	if(after <= current)
		return
	body.update_action_buttons()
	return "Willpower [current] -> [after]"
#endif
