#ifdef NUMINA_ENABLED
/**
 * Unbinding comes with Curses and cannot be bought as a separate Path.
 */
/datum/discipline/numina/unbinding
	abstract_type = /datum/discipline/numina/unbinding
	id = "numina_unbinding"
	name = "Снятие проклятия"
	icon = 'modular_corvax/modules/numina/icons/numina.dmi'
	icon_state = "unbind"
	power_type = /datum/discipline_power/numina/ritual/unbinding

/**
 * Add or remove the Unbinding button when the character gains or loses Curses.
 *
 * Arguments:
 * * rank - Current Curses rank. Zero or null removes Unbinding.
 */
/datum/component/numina/proc/sync_unbinding(rank)
	var/key = /datum/discipline/numina/unbinding::id
	var/datum/action/discipline/action = LAZYACCESS(actions_by_path, key)
	if(!rank && action)
		if(focus?.discipline == action.discipline)
			interrupt_focus()
		LAZYREMOVE(actions_by_path, key)
		qdel(action)
	else if(rank && !action)
		// Unbinding has one power even when the owner has several ranks in Curses.
		var/datum/discipline/numina/unbinding/path = new(1)
		action = new path.action_type(parent, path)
		LAZYSET(actions_by_path, key, action)
		if(is_owner_present())
			action.Grant(parent)

/**
 * Shared type for placing and removing curses.
 */
/datum/discipline_power/numina/ritual
	abstract_type = /datum/discipline_power/numina/ritual

/**
 * Base curse targeting a person directly or through a photograph.
 */
/datum/discipline_power/numina/ritual/curse
	abstract_type = /datum/discipline_power/numina/ritual/curse
	desc = "Наведите порчу на человека перед вами или на того, кто запечатлён на снимке."

/**
 * First curse rank for minor mishaps.
 */
/datum/discipline_power/numina/ritual/curse/minor
	name = "Мелкие неприятности"
	level = 1

/**
 * Second curse rank for repeated bad luck.
 */
/datum/discipline_power/numina/ritual/curse/streak
	name = "Полоса неудач"
	level = 2

/**
 * Third curse rank for a serious turn of fortune.
 */
/datum/discipline_power/numina/ritual/curse/fate
	name = "Злой рок"
	level = 3

/**
 * Fourth curse rank for severe misfortune.
 */
/datum/discipline_power/numina/ritual/curse/misery
	name = "Несчастье"
	level = 4

/**
 * Highest rank of the Curses Path.
 */
/datum/discipline_power/numina/ritual/curse/doom
	name = "Проклятие"
	level = 5

/**
 * Separate power group for removing a curse rather than placing one.
 */
/datum/discipline_power/numina/ritual/unbinding
	abstract_type = /datum/discipline_power/numina/ritual/unbinding

/**
 * The single Unbinding rank shared by all characters with Curses.
 */
/datum/discipline_power/numina/ritual/unbinding/lift
	name = "Снятие проклятия"
	desc = "Коснитесь человека или возьмите его снимок, чтобы почувствовать и снять проклятие."
	level = 1
#endif
