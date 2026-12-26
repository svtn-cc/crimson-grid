#ifdef NUMINA_ENABLED
/**
 * Shared type for the five Psychometry ranks.
 */
/datum/discipline_power/numina/psychometry
	abstract_type = /datum/discipline_power/numina/psychometry

/**
 * Identify the owner or last person to handle an object.
 */
/datum/discipline_power/numina/psychometry/owner_trace
	name = "Владелец"
	desc = "Коснитесь вещи, чтобы узнать, кому она принадлежит или кто касался её последним."
	level = 1

/**
 * Read traces of contact and blood on an object.
 */
/datum/discipline_power/numina/psychometry/touches
	name = "Следы прикосновений"
	desc = "Узнайте, кто трогал вещь и чья кровь на ней осталась."
	level = 2

/**
 * Trace theft and violence in the history of an object.
 */
/datum/discipline_power/numina/psychometry/past
	name = "История вещи"
	desc = "Узнайте, у кого забрали вещь и кого ею ранили."
	level = 3

/**
 * See through the owner's eyes while standing still.
 */
/datum/discipline_power/numina/psychometry/eyes
	name = "Глазами владельца"
	desc = "Посмотрите на мир чужими глазами. Не двигайтесь, иначе видение прервётся."
	level = 4

/**
 * Locate the person whose traces remain on an object.
 */
/datum/discipline_power/numina/psychometry/trail
	name = "Поиск владельца"
	desc = "Почувствуйте, в какой стороне искать человека, который оставил след на вещи."
	level = 5
#endif
