#ifdef NUMINA_ENABLED
/datum/discipline/numina
	/// Names in the same order as the five dots on the character sheet.
	var/list/rank_names
	/// Stats shown for ranks that use the standard roll.
	var/list/dice_pool
	/// Rank numbers are text keys so missing ranks do not shift the other entries.
	var/list/roll_overrides

/**
 * Astral Projection groups powers for leaving the body and exploring the astral plane.
 */
/datum/discipline/numina/astral
	power_type = /datum/discipline_power/numina/astral
	id = "numina_astral"
	icon_state = "numina_astral"
	numina_class = NUMINA_PSYCHIC
	name = "Астральная проекция"
	desc = "Покиньте тело и исследуйте город в астрале."
	rank_names = list("Астральное зрение", "Выход из тела", "Проявление", "Долгое путешествие", "Сокрытие в астрале")
	dice_pool = list(STAT_PERCEPTION, STAT_AWARENESS)
	roll_overrides = list("1" = "Без броска", "3" = "Без броска", "5" = list(STAT_MANIPULATION, STAT_AWARENESS))

/**
 * Cyberkinesis groups powers for reading and controlling electronic devices.
 */
/datum/discipline/numina/cyberkinesis
	power_type = /datum/discipline_power/numina/cyberkinesis
	id = "numina_cyberkinesis"
	icon_state = "numina_cyberkinesis"
	numina_class = NUMINA_PSYCHIC
	name = "Киберкинез"
	desc = "Почувствуйте, как работает электроника, и подчините её своей воле."
	rank_names = list("Чутьё на технику", "Помехи", "Чтение данных", "Действие на расстоянии", "Управление устройством")
	dice_pool = list(STAT_MANIPULATION, STAT_TECHNOLOGY)
	roll_overrides = list("4" = "Пассивно")

/**
 * Psychometry groups powers for tracing the history and owners of objects.
 */
/datum/discipline/numina/psychometry
	power_type = /datum/discipline_power/numina/psychometry
	id = "numina_psychometry"
	icon_state = "numina_psychometry"
	numina_class = NUMINA_PSYCHIC
	name = "Психометрия"
	desc = "Коснитесь вещи, чтобы узнать её прошлое и отыскать владельца."
	rank_names = list("Владелец", "Следы прикосновений", "История вещи", "Глазами владельца", "Поиск владельца")
	dice_pool = list(STAT_PERCEPTION, STAT_EMPATHY)

/**
 * Pyrokinesis groups powers for starting and directing fires.
 */
/datum/discipline/numina/pyrokinesis
	power_type = /datum/discipline_power/numina/pyrokinesis
	id = "numina_pyrokinesis"
	icon_state = "numina_pyrokinesis"
	numina_class = NUMINA_PSYCHIC
	name = "Пирокинез"
	desc = "Зажгите пламя силой мысли."
	rank_names = list("Свеча", "Пламя в ладони", "Костёр", "Пожар", "Пекло")
	dice_pool = list(STAT_MANIPULATION, STAT_AWARENESS)

/**
 * Telekinesis groups powers for moving targets without touching them.
 */
/datum/discipline/numina/telekinesis
	power_type = /datum/discipline_power/numina/telekinesis
	id = "numina_telekinesis"
	icon_state = "numina_telekinesis"
	numina_class = NUMINA_PSYCHIC
	name = "Телекинез"
	desc = "Передвигайте и бросайте предметы, не прикасаясь к ним."
	rank_names = list("Крошечные предметы", "Обычные предметы", "Громоздкие предметы и обезоруживание", "Люди и лёгкие конструкции", "Тяжёлые конструкции и автомобили")
	dice_pool = list(STAT_WITS, STAT_AWARENESS)

/**
 * Curses groups the five levels of misfortune and grants a separate Unbinding action.
 */
/datum/discipline/numina/curses
	power_type = /datum/discipline_power/numina/ritual/curse
	id = "numina_curses"
	icon_state = "numina_curses"
	numina_class = NUMINA_HEDGE
	name = "Проклятия"
	desc = "Навлеките несчастья на человека или избавьте его от чужого проклятия."
	rank_names = list("Мелкие неприятности", "Полоса неудач", "Злой рок", "Несчастье", "Проклятие")
	dice_pool = list(STAT_MANIPULATION, STAT_INTIMIDATION)

/**
 * Healing groups powers for diagnosing and treating injuries.
 */
/datum/discipline/numina/healing
	power_type = /datum/discipline_power/numina/healing
	id = "numina_healing"
	icon_state = "numina_healing"
	numina_class = NUMINA_HEDGE
	name = "Исцеление"
	desc = "Распознайте недуг и облегчите страдания больного прикосновением."
	rank_names = list("Диагностика", "Облегчение страданий", "Восстановление", "Мгновенное исцеление", "Высшее исцеление")
	dice_pool = list(STAT_MANIPULATION, STAT_MEDICINE)

/**
 * True Faith groups powers that protect the believer and repel supernatural creatures.
 */
/datum/discipline/numina/faith
	power_type = /datum/discipline_power/numina/true_faith
	action_type = /datum/action/discipline/numina/faith
	id = "numina_true_faith"
	icon_state = "numina_faith"
	numina_class = NUMINA_FAITH
	name = "Истинная Вера"
	desc = "Силой веры отгоняйте нечисть и оберегайте свой разум."
	rank_names = list("Отвержение", "Чутьё на нечисть", "Ясный разум", "Твёрдое сердце", "Изгнание")
	roll_overrides = list(
		"1" = "Вера против постоянной Воли цели",
		"2" = "Без броска",
		"3" = "Пассивно",
		"4" = "Пассивно",
		"5" = "Смелость цели против 9",
	)
#endif
