/**
 * Put the chosen Path on the morality stat of the preference stats, then recalculate stats that
 * depend on other stats.
 *
 * update_middleware_stats() counts Humanity or Enlightenment only when the morality stat has a Path.
 * The Path preference sets it on the spawned mob's copy of the stats, not on this list, so without
 * this call the score stays at its starting value.
 */
/datum/preferences/proc/update_derived_stats()
	var/datum/st_stat/morality_path/morality/stat_morality = preference_storyteller_stats[STAT_MORALITY]
	if(!stat_morality)
		return
	var/datum/morality/path_type = read_preference(/datum/preference/choiced/vtm_morality)
	stat_morality.morality_path = GLOB.morality_paths[path_type::name]
	update_middleware_stats(preference_storyteller_stats)

/**
 * Load a character slot and count its morality score from the loaded virtues.
 *
 * The loaded stats are new datums without a Path, and the saved score may be stale.
 */
/datum/preferences/load_character(slot)
	. = ..()
	update_derived_stats()

/**
 * Recalculates the morality score when the player picks another Path.
 */
/datum/preference_middleware/morality_recalc

/datum/preference_middleware/morality_recalc/post_set_preference(mob/user, preference, value)
	if(preference == /datum/preference/choiced/vtm_morality::savefile_key)
		preferences.update_derived_stats()
