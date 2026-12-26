#ifdef NUMINA_ENABLED
/**
 * Shared type for the five Pyrokinesis ranks.
 */
/datum/discipline_power/numina/pyrokinesis
	abstract_type = /datum/discipline_power/numina/pyrokinesis

/**
 * Small flames at the fingertips for lighting objects.
 */
/datum/discipline_power/numina/pyrokinesis/candle
	name = "Свеча"
	desc = "Зажгите на пальцах крохотные огоньки вместо зажигалки."
	level = 1

/**
 * Flames on empty hands for burning strikes.
 */
/datum/discipline_power/numina/pyrokinesis/torch
	name = "Пламя в ладони"
	desc = "Охватите руки пламенем, чтобы обжигать противника ударами кулаков. Если взять что-нибудь в руку, огонь на ней погаснет."
	level = 2

/**
 * A focused fire on an object or a patch of ground.
 */
/datum/discipline_power/numina/pyrokinesis/campfire
	name = "Костёр"
	desc = "Сосредоточьтесь на предмете или участке пола, чтобы разжечь небольшой огонь."
	level = 3

/**
 * A directed flame that can miss a moving target.
 */
/datum/discipline_power/numina/pyrokinesis/engulf
	name = "Пожар"
	desc = "Не отводите взгляда от цели, чтобы поджечь её и землю вокруг. Если цель увернётся, пламя пролетит мимо."
	level = 4

/**
 * Expanding rings of fire that can outlast the caster's focus.
 */
/datum/discipline_power/numina/pyrokinesis/inferno
	name = "Пекло"
	desc = "Стойте на месте, чтобы кольца огня расходились от вас во все стороны. Если прервать Пекло, уже зажжённый огонь не погаснет."
	level = 5
#endif
