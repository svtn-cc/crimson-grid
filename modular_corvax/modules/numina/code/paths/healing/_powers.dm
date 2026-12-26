#ifdef NUMINA_ENABLED
/**
 * Shared type for the five Healing ranks.
 */
/datum/discipline_power/numina/healing
	abstract_type = /datum/discipline_power/numina/healing

/**
 * Identify an illness or injury by touch.
 */
/datum/discipline_power/numina/healing/diagnosis
	name = "Диагностика"
	desc = "Коснитесь пациента, чтобы понять, что у него болит."
	level = 1

/**
 * Relieve pain and treat minor ailments.
 */
/datum/discipline_power/numina/healing/relief
	name = "Облегчение страданий"
	desc = "Избавьте пациента от лёгкой болезни или на время заглушите боль."
	level = 2

/**
 * Treat fractures and bleeding or induce a healing trance.
 */
/datum/discipline_power/numina/healing/recovery
	name = "Восстановление"
	desc = "Срастите переломы и остановите кровь или погрузите пациента в целебный транс."
	level = 3

/**
 * Trade the healer's strength for immediate treatment of wounds and burns.
 */
/datum/discipline_power/numina/healing/mending
	name = "Мгновенное исцеление"
	desc = "Залечите раны и ожоги пациента ценой собственных сил."
	level = 4

/**
 * Treat severe illness or take the burden of an injury.
 */
/datum/discipline_power/numina/healing/greater
	name = "Высшее исцеление"
	desc = "Очистите организм от недугов или примите на себя тяжёлые раны пациента."
	level = 5
#endif
