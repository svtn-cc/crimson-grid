#ifdef NUMINA_ENABLED
/**
 * Shared type for the five Cyberkinesis ranks.
 */
/datum/discipline_power/numina/cyberkinesis
	abstract_type = /datum/discipline_power/numina/cyberkinesis

/**
 * Read the internal state of a device.
 */
/datum/discipline_power/numina/cyberkinesis/diagnostics
	name = "Чутьё на технику"
	desc = "Прислушайтесь к работе устройства и узнайте, что у него внутри."
	level = 1

/**
 * Disrupt a device or put it out of service.
 */
/datum/discipline_power/numina/cyberkinesis/interference
	name = "Помехи"
	desc = "Нарушьте работу устройства. Сильные помехи могут вывести его из строя."
	level = 2

/**
 * Read records stored on a device.
 */
/datum/discipline_power/numina/cyberkinesis/data
	name = "Чтение данных"
	desc = "Прочтите записи, которые хранит устройство."
	level = 3

/**
 * Use Cyberkinesis on a visible device without touching it.
 */
/datum/discipline_power/numina/cyberkinesis/reach
	name = "Действие на расстоянии"
	desc = "Вам больше не нужно касаться устройства. Достаточно его видеть."
	level = 4

/**
 * Control a device at the risk of injury if it is destroyed.
 */
/datum/discipline_power/numina/cyberkinesis/control
	name = "Управление устройством"
	desc = "Подчините одно устройство. Если его уничтожат, вы пострадаете."
	level = 5
#endif
