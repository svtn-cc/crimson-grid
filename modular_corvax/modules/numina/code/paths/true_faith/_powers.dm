#ifdef NUMINA_ENABLED
/**
 * Shared type for the five True Faith ranks.
 */
/datum/discipline_power/numina/true_faith
	abstract_type = /datum/discipline_power/numina/true_faith

/**
 * Repel supernatural creatures with a raised holy symbol.
 */
/datum/discipline_power/numina/true_faith/repel
	name = "Отвержение"
	desc = "Поднимите святой символ и не сводите глаз с нечисти. Она может в страхе отступить, а при касании получить ожог. С поднятым символом вы идёте медленнее."
	level = 1

/**
 * Sense nearby supernatural creatures during quiet prayer.
 */
/datum/discipline_power/numina/true_faith/sense_evil
	name = "Чутьё на нечисть"
	desc = "Помолитесь в тишине и одиночестве, чтобы почувствовать, нет ли поблизости нечисти. Для этого нужно постоять на месте."
	level = 2

/**
 * Mental protection against outside control and illusions.
 */
/datum/discipline_power/numina/true_faith/clear_mind
	name = "Ясный разум"
	desc = "Ваша вера хранит разум от чужой власти и наваждений."
	level = 3

/**
 * Protection against supernatural charm and blood bonds.
 */
/datum/discipline_power/numina/true_faith/steadfast_heart
	name = "Твёрдое сердце"
	desc = "Ваша вера хранит сердце от чужого обаяния, а кровь вампира не подчинит вас."
	level = 4

/**
 * A prayer that drives away vampires within hearing range.
 */
/datum/discipline_power/numina/true_faith/banishment
	name = "Изгнание"
	desc = "Громко молитесь, и Сородичи, которые вас слышат, в ужасе бегут. Пока молитесь, стойте на месте."
	level = 5
#endif
