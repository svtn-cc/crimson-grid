#ifdef NUMINA_ENABLED
/**
 * Show the full Faith rank alongside the selected power's description.
 *
 * Arguments:
 * * button - HUD button whose tooltip needs the current Faith rank.
 * * force - Boolean. TRUE refreshes the button even if its name did not change.
 */
/datum/action/discipline/numina/faith/update_button_name(atom/movable/screen/movable/action_button/button, force = FALSE)
	desc = "[discipline.current_power.desc]<br>Истинная Вера: [discipline.level]"
	return ..()

/**
 * Separate protection button granted with True Faith.
 */
/datum/action/numina_protection
	action_disabled = TRUE
	name = "Божественная защита"
	desc = "Доверьтесь вере, чтобы противостоять чужому влиянию."
	button_icon = 'modular_corvax/modules/numina/icons/numina.dmi'
	button_icon_state = "shield"
	background_icon = 'modular_corvax/modules/numina/icons/numina.dmi'
	background_icon_state = "bg_discipline"
	check_flags = AB_CHECK_CONSCIOUS | AB_CHECK_INCAPACITATED

/datum/component/numina
	/// Companion button for characters with a True Faith rank.
	var/datum/action/numina_protection/protection

/**
 * Give the protection button with the first Faith rank and remove it with the last.
 *
 * Arguments:
 * * rank - Current Faith rank. Zero or null removes the button.
 */
/datum/component/numina/proc/sync_protection(rank)
	if(!rank)
		QDEL_NULL(protection)
		return
	if(!protection)
		protection = new(src)
	if(!protection.owner && is_owner_present())
		protection.Grant(parent)
#endif
