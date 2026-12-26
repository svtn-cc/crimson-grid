#ifdef NUMINA_ENABLED
/// Key used to find and remove the Willpower candle on the owner's HUD.
#define NUMINA_HUD_KEY "numina_willpower"

/**
 * A candle that shows the owner how much Willpower remains.
 */
/atom/movable/screen/numina_willpower
	name = "Воля"
	icon = 'modular_corvax/modules/numina/icons/willpower.dmi'
	screen_loc = "EAST-2:26,CENTER-1:19"

/**
 * Show the fraction of Willpower left so the same candle works for any maximum.
 */
/atom/movable/screen/numina_willpower/update_icon_state()
	var/mob/living/character = get_mob()
	if(!character)
		return ..()
	var/maximum = character.st_get_stat(STAT_PERMANENT_WILLPOWER)
	var/current = character.st_get_stat(STAT_TEMPORARY_WILLPOWER)
	// Keep the flame lit until the last point is spent.
	var/stage = maximum && current > 0 ? clamp(ceil(current * 10 / maximum), 1, 10) : 0
	icon_state = "willpower[stage]"
	return ..()

/**
 * Show the exact pool and recovery time only to the owner.
 *
 * Arguments:
 * * location - Map location string supplied by BYOND for this mouse event.
 * * control - Name of the interface control that received the mouse event.
 * * params - Mouse event parameters encoded by BYOND as text.
 */
/atom/movable/screen/numina_willpower/MouseEntered(location, control, params)
	. = ..()
	var/mob/living/character = get_mob()
	// Observers share this HUD but must not read the exact numbers.
	if(!character || usr != character)
		return
	var/datum/component/numina/numina = character.GetComponent(/datum/component/numina)
	if(!numina)
		return
	var/maximum = character.st_get_stat(STAT_PERMANENT_WILLPOWER)
	var/current = character.st_get_stat(STAT_TEMPORARY_WILLPOWER)
	var/details = "Запас Воли: [current] / [maximum]"
	if(numina.recovery_timer && current < maximum)
		details += "<br>До восстановления: [DisplayTimeText(timeleft(numina.recovery_timer))]"
	openToolTip(usr, src, params, title = name, content = details)

/**
 * Close the tooltip when the pointer leaves so old values do not stay on screen.
 *
 * Arguments:
 * * location - Map location string supplied by BYOND for this mouse event.
 * * control - Name of the interface control that received the mouse event.
 * * params - Mouse event parameters encoded by BYOND as text.
 */
/atom/movable/screen/numina_willpower/MouseExited(location, control, params)
	closeToolTip(usr)
	return ..()

/**
 * Show the candle only while the owner can use at least one Path.
 */
/datum/component/numina/proc/sync_candle()
	SIGNAL_HANDLER
	var/mob/living/character = parent
	var/datum/hud/display = character.hud_used
	// The job can be assigned before the HUD exists. The HUD creation signal calls us again.
	if(!display || QDELETED(display))
		return
	if(!is_practitioner() || !length(selected_paths))
		display.remove_screen_object(NUMINA_HUD_KEY)
		return
	var/atom/movable/screen/candle = display.screen_objects[NUMINA_HUD_KEY]
	if(!candle)
		candle = display.add_screen_object(/atom/movable/screen/numina_willpower, NUMINA_HUD_KEY, HUD_GROUP_INFO, update_screen = TRUE)
	candle.update_icon()

/**
 * Remove the candle when the character dies, changes bodies or loses Numina.
 */
/datum/component/numina/proc/remove_candle()
	var/mob/living/character = parent
	character.hud_used?.remove_screen_object(NUMINA_HUD_KEY, !QDELETED(character))

/**
 * Redraws this mob's own candle, if its HUD has one.
 */
/mob/living/proc/numina_update_candle()
	hud_used?.screen_objects?[NUMINA_HUD_KEY]?.update_icon()

/**
 * Refresh the candle even when another system spends or restores Willpower.
 *
 * Arguments:
 * * our_mob - Character whose Willpower changed.
 * * initial - Boolean. TRUE when the stat is first applied to the character.
 */
/datum/st_stat/pooled/temporary_willpower/update_mob(mob/living/our_mob, initial)
	. = ..()
	our_mob.numina_update_candle()

/**
 * Recalculate the displayed fraction when the maximum changes.
 *
 * Arguments:
 * * our_mob - Character whose Willpower changed.
 * * initial - Boolean. TRUE when the stat is first applied to the character.
 */
/datum/st_stat/pooled/permanent_willpower/update_mob(mob/living/our_mob, initial)
	. = ..()
	our_mob.numina_update_candle()

#undef NUMINA_HUD_KEY
#endif
