#ifdef NUMINA_ENABLED
/**
 * Shared type for the five Astral Projection ranks.
 */
/datum/discipline_power/numina/astral
	abstract_type = /datum/discipline_power/numina/astral

/**
 * Astral sight and contact with travelers outside their bodies.
 */
/datum/discipline_power/numina/astral/sight
	name = "Астральное зрение"
	desc = "Смотрите в астрал и говорите с теми, кто покинул тело."
	level = 1

/**
 * A short journey that leaves the physical body unconscious.
 */
/datum/discipline_power/numina/astral/depart
	name = "Выход из тела"
	desc = "Покиньте тело и исследуйте окрестности. В это время тело останется без сознания."
	level = 2

/**
 * A visible form that can whisper to the living.
 */
/datum/discipline_power/numina/astral/manifest
	name = "Проявление"
	desc = "Покажитесь живым и говорите с ними шёпотом до возвращения в тело."
	level = 3

/**
 * Extended travel outside the physical body.
 */
/datum/discipline_power/numina/astral/long_journey
	name = "Долгое путешествие"
	desc = "Покиньте тело надолго и отправляйтесь в астрал."
	level = 4

/**
 * Concealment from other travelers and observers with astral sight.
 */
/datum/discipline_power/numina/astral/conceal
	name = "Сокрытие в астрале"
	desc = "Скройтесь от других астральных путешественников и тех, кто видит астрал."
	level = 5
#endif
