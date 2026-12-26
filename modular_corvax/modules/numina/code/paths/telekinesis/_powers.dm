#ifdef NUMINA_ENABLED
/**
 * Shared targeting rules for lifting and holding objects at a distance.
 */
/datum/discipline_power/numina/telekinesis
	abstract_type = /datum/discipline_power/numina/telekinesis
	name = "Телекинез"
	desc = "Поднимите цель силой мысли. Чтобы удержать её, не двигайтесь и не отводите взгляд."

/**
 * First weight tier for tiny items.
 */
/datum/discipline_power/numina/telekinesis/tiny
	name = "Крошечные предметы"
	level = 1

/**
 * Second weight tier for ordinary items.
 */
/datum/discipline_power/numina/telekinesis/ordinary
	name = "Обычные предметы"
	level = 2

/**
 * Third tier for bulky objects and disarming opponents.
 */
/datum/discipline_power/numina/telekinesis/bulky
	name = "Громоздкие предметы и обезоруживание"
	level = 3

/**
 * Fourth tier for people and light structures.
 */
/datum/discipline_power/numina/telekinesis/heavy
	name = "Люди и лёгкие конструкции"
	level = 4

/**
 * Highest tier for heavy structures and vehicles.
 */
/datum/discipline_power/numina/telekinesis/massive
	name = "Тяжёлые конструкции и автомобили"
	level = 5
#endif
