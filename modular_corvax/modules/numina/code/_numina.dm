#ifdef NUMINA_ENABLED
GLOBAL_LIST_INIT(numina_classes, list(
	NUMINA_PSYCHIC = "Психические силы",
	NUMINA_HEDGE = "Ведовство",
	NUMINA_FAITH = "Истинная Вера",
))
GLOBAL_LIST_INIT(numina_paths, numina_catalog())

/**
 * Registers Numina when a character finishes spawning.
 */
/datum/modpack/numina
	name = "Нумина"
	desc = "Сверхъестественные способности смертных."
	author = "Svotin"

/**
 * Wait for job assignment so powers go to the player, not the character preview.
 */
/datum/modpack/numina/post_initialize()
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_spawn))

/**
 * Start Willpower recovery and grant the saved Paths if the job left the player mortal.
 *
 * A job can change the character after preferences were applied.
 *
 * Arguments:
 * * source - Signal source for the completed job spawn.
 * * job - Job assigned to the character.
 * * character - Body that received the job equipment.
 * * player_client - Client joining the round with this character.
 */
/datum/modpack/numina/proc/on_spawn(datum/source, datum/job/job, mob/living/carbon/human/character, client/player_client)
	SIGNAL_HANDLER
	if(!ishuman(character) || isdummy(character) || !player_client || !character.mind)
		return
	var/datum/component/numina/numina = character.GetComponent(/datum/component/numina)
	if(!ismundane(character))
		if(numina)
			qdel(numina)
		return
	// Mortals without a Path recover Willpower too.
	if(!numina)
		numina = character.AddComponent(/datum/component/numina)
	numina.bind_character(character.mind)

/**
 * Map saved IDs to Path types and catch broken rank definitions at startup.
 *
 * Save files store the IDs. The HUD needs the matching types to create actions.
 */
/proc/numina_catalog()
	var/list/paths = list()
	for(var/datum/discipline/numina/path as anything in valid_subtypesof(/datum/discipline/numina))
		var/path_id = path::id
		if(!istext(path_id) || findtextEx(path_id, "numina_") != 1 || paths[path_id])
			CRASH("Invalid or duplicate Numina ID [path_id] on [path]")
		if(!(path::numina_class in GLOB.numina_classes) || path::selectable)
			CRASH("Invalid Numina class or vampire menu registration on [path]")
		var/root = path::power_type
		paths[path_id] = path
		if(!ispath(root, /datum/discipline_power/numina))
			CRASH("Invalid Numina power root on [path]")
		// DarkPack picks powers by list position, so their order must match their ranks.
		var/list/powers = subtypesof(root)
		if(length(powers) != NUMINA_MAX_RANK)
			CRASH("[path] must declare five powers")
		for(var/rank in 1 to length(powers))
			var/datum/discipline_power/numina/power = powers[rank]
			if(power::level != rank)
				CRASH("[power] must be declared at rank [rank]")
	return paths

/**
 * Base Path for mortal powers. Vampire discipline menus skip these types.
 */
/datum/discipline/numina
	abstract_type = /datum/discipline/numina
	icon = 'modular_corvax/modules/numina/icons/numina.dmi'
	selectable = FALSE
	action_type = /datum/action/discipline/numina
	power_type = /datum/discipline_power/numina
	/// The class that lists this Path in the character menu.
	var/numina_class

/**
 * Shared action button for selecting a rank and using a mortal power.
 */
/datum/action/discipline/numina
	vampiric = FALSE
	background_icon = 'modular_corvax/modules/numina/icons/numina.dmi'
#endif
