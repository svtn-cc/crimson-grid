#ifdef NUMINA_ENABLED
/**
 * Keeps live Path ranks, focus and Willpower recovery with the original mortal.
 */
/datum/component/numina
	dupe_mode = COMPONENT_DUPE_UNIQUE
	/// Only this mind can use the body's Paths after a mind swap.
	var/datum/weakref/original_mind
	/// Current ranks by Path ID, from any class. A missing entry means the Path is not learned.
	var/list/selected_paths
	/// Keep actions by Path ID so changing one rank preserves the other cooldowns.
	var/list/actions_by_path
	/// The one power the character is preparing or holding.
	var/datum/discipline_power/numina/focus
	/// The HUD uses this timer to show when the next Willpower point returns.
	var/recovery_timer

/**
 * Reject non-human owners before setting up human stats and HUD actions.
 */
/datum/component/numina/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

/**
 * Link the sheet to its owner once so repeated grants cannot start a second recovery timer.
 *
 * Arguments:
 * * character_mind - Mind that owns the powers on this body.
 */
/datum/component/numina/proc/bind_character(datum/mind/character_mind)
	if(original_mind)
		return
	original_mind = WEAKREF(character_mind)
	RegisterSignal(parent, COMSIG_LIVING_GAINED_SPLAT, PROC_REF(on_splat))
	RegisterSignal(parent, COMSIG_MOB_MIND_TRANSFERRED_OUT_OF, PROC_REF(on_leave))
	RegisterSignal(parent, COMSIG_MOB_MIND_TRANSFERRED_INTO, PROC_REF(on_return))
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(parent, COMSIG_MOB_HUD_CREATED, PROC_REF(sync_candle))
	RegisterSignal(parent, COMSIG_LIVING_REVIVE, PROC_REF(on_revive))
	// Willpower recovery is off for now. Uncomment to turn it back on.
	// recovery_timer = addtimer(CALLBACK(src, PROC_REF(recover_willpower)), NUMINA_RECOVERY_INTERVAL, TIMER_LOOP | TIMER_STOPPABLE | TIMER_DELETE_ME)
	for(var/path_id in selected_paths)
		update_path(path_id)
	sync_candle()

/**
 * Stop recovery and remove all buttons and effects when the body loses its sheet.
 */
/datum/component/numina/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_LIVING_GAINED_SPLAT, COMSIG_MOB_MIND_TRANSFERRED_OUT_OF, COMSIG_MOB_MIND_TRANSFERRED_INTO, COMSIG_LIVING_DEATH, COMSIG_MOB_HUD_CREATED, COMSIG_LIVING_REVIVE))
	remove_candle()
	if(recovery_timer)
		deltimer(recovery_timer)
	interrupt_focus()
	QDEL_NULL(protection)
	QDEL_LIST_ASSOC_VAL(actions_by_path)

/**
 * Check that the original mortal is in this body. Buttons depend on this, even on a dead body.
 *
 * A visitor in the same body does not inherit the original owner's powers.
 */
/datum/component/numina/proc/is_owner_present()
	var/mob/living/character = parent
	return character.mind && character.mind == original_mind?.resolve() && ismundane(character)

/**
 * Check that the owner is present and alive before using powers or recovering Willpower.
 */
/datum/component/numina/proc/is_practitioner()
	var/mob/living/character = parent
	return character.stat != DEAD && is_owner_present()

/**
 * Restore one point per timer tick, up to the character's permanent Willpower.
 */
/datum/component/numina/proc/recover_willpower()
	if(!is_practitioner())
		return
	var/mob/living/character = parent
	if(character.st_get_stat(STAT_TEMPORARY_WILLPOWER) < character.st_get_stat(STAT_PERMANENT_WILLPOWER))
		character.st_change_stat(STAT_TEMPORARY_WILLPOWER, 1)
		character.update_action_buttons()

/**
 * Remove mortal powers when the owner gains any splat. Numina only work for mortals.
 */
/datum/component/numina/proc/on_splat()
	SIGNAL_HANDLER
	qdel(src)

/**
 * Stop the current power on death but keep the ranks for revival.
 */
/datum/component/numina/proc/on_death()
	SIGNAL_HANDLER
	interrupt_focus()
	remove_candle()

/**
 * Restore the Willpower display without restarting the recovery timer.
 */
/datum/component/numina/proc/on_revive()
	SIGNAL_HANDLER
	sync_candle()

/**
 * Hide powers when the owner leaves so another mind cannot use them.
 *
 * Arguments:
 * * source - Body that sent the signal.
 * * new_body - Body receiving the departing mind.
 * * leaving - Mind leaving the body that owns this sheet.
 */
/datum/component/numina/proc/on_leave(mob/living/source, mob/new_body, datum/mind/leaving)
	SIGNAL_HANDLER
	if(leaving == original_mind.resolve())
		suspend_sheet(source)

/**
 * Detach the buttons without deleting their powers or resetting cooldowns.
 *
 * Arguments:
 * * source - Body that sent the signal.
 */
/datum/component/numina/proc/suspend_sheet(mob/living/source)
	interrupt_focus()
	remove_candle()
	if(protection?.owner == source)
		protection.Remove(source)
	for(var/id in actions_by_path)
		var/datum/action/discipline/action = actions_by_path[id]
		if(action.owner == source)
			action.Remove(source)

/**
 * Give the buttons back only when the original owner returns.
 *
 * Arguments:
 * * source - Body that sent the signal.
 * * old_body - Body the arriving mind came from.
 * * arriving - Mind taking control of this body.
 */
/datum/component/numina/proc/on_return(mob/living/source, mob/old_body, datum/mind/arriving)
	SIGNAL_HANDLER
	// A mind can replace the owner without triggering on_leave first.
	if(arriving != original_mind.resolve())
		suspend_sheet(source)
		return
	if(!ismundane(source))
		return
	sync_candle()
	sync_protection(selected_paths?[/datum/discipline/numina/faith::id])
	for(var/id in actions_by_path)
		var/datum/action/discipline/action = actions_by_path[id]
		if(!action.owner)
			action.Grant(source)

/**
 * Change one live rank. The slot being edited may belong to another character.
 *
 * Other Paths stay as they are, because an admin may mix classes on one character.
 *
 * Arguments:
 * * path_id - Text ID of the Path in the Numina catalog.
 * * rank - Whole number from 0 to 5. Zero removes the Path.
 */
/datum/component/numina/proc/set_path_rank(path_id, rank)
	if(rank)
		LAZYSET(selected_paths, path_id, rank)
	else
		LAZYREMOVE(selected_paths, path_id)
	update_path(path_id)
	sync_candle()

/**
 * Rebuild one Path button so removed powers run their cleanup.
 *
 * Arguments:
 * * path_id - Text ID of the Path in the Numina catalog.
 */
/datum/component/numina/proc/update_path(path_id)
	var/rank = selected_paths?[path_id]
	if(path_id == /datum/discipline/numina/faith::id)
		sync_protection(rank)
	if(path_id == /datum/discipline/numina/curses::id)
		sync_unbinding(rank)
	var/datum/action/discipline/action = LAZYACCESS(actions_by_path, path_id)
	// Recreating an unchanged action would reset its cooldowns.
	if(action && action.discipline.level == rank)
		return
	if(action)
		if(focus?.discipline == action.discipline)
			interrupt_focus()
		// set_level() drops powers without calling post_loss(). Delete the whole action instead.
		LAZYREMOVE(actions_by_path, path_id)
		qdel(action)
	if(!rank)
		return
	var/path_type = GLOB.numina_paths[path_id]
	var/datum/discipline/numina/path = new path_type(rank)
	action = new path.action_type(parent, path)
	LAZYSET(actions_by_path, path_id, action)
	if(is_owner_present())
		action.Grant(parent)

/**
 * Cancel preparation or end the active power when the owner loses focus.
 */
/datum/component/numina/proc/interrupt_focus()
	SIGNAL_HANDLER
	var/datum/discipline_power/numina/power = focus
	// A power still in preparation stops when can_continue sees the empty focus.
	focus = null
	if(power?.active)
		power.deactivate(direct = TRUE)
#endif
