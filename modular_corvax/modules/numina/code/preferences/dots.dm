#ifdef NUMINA_ENABLED
/// Dot pools shown to admins. True Faith is rare, so it never shares dots with other classes.
GLOBAL_LIST_INIT(numina_pools, list(
	NUMINA_POOL_COMMON = "Психические силы и Ведовство",
	NUMINA_POOL_FAITH = "Истинная Вера",
))

/**
 * Tell which pool pays for the Paths of a class.
 *
 * Arguments:
 * * class_id - Text ID of the Numina class.
 */
/proc/numina_pool(class_id)
	return class_id == NUMINA_FAITH ? NUMINA_POOL_FAITH : NUMINA_POOL_COMMON

/**
 * Count the dots needed to fill the largest class in a pool. More than that could never be spent.
 *
 * Arguments:
 * * pool - Text ID of the pool.
 */
/proc/numina_max_dots(pool)
	var/list/totals = list()
	. = 0
	for(var/path_id, path_type in GLOB.numina_paths)
		var/datum/discipline/numina/path = path_type
		var/class_id = path::numina_class
		if(numina_pool(class_id) != pool)
			continue
		totals[class_id] += NUMINA_MAX_RANK
		. = max(., totals[class_id])

/**
 * Number of dots an admin gave this character in each pool. A missing pool uses the default.
 *
 * Future progression only needs to raise these numbers.
 */
/datum/preference/numina_admin/dots
	savefile_key = "numina_dots"

/**
 * Drop unknown pools and broken numbers so they fall back to the default.
 *
 * Arguments:
 * * input - Saved value. It must be a list of whole numbers keyed by pool ID.
 * * preferences - Character preferences that own the dots.
 */
/datum/preference/numina_admin/dots/deserialize(input, datum/preferences/preferences)
	if(!islist(input))
		return null
	var/list/saved = input
	var/list/dots = list()
	for(var/pool in GLOB.numina_pools)
		var/amount = saved[pool]
		if(IS_FINITE(amount) && ISINTEGER(amount) && amount >= 0)
			dots[pool] = min(amount, numina_max_dots(pool))
	return dots

/**
 * Return how many dots this character can spend on the Paths of one pool.
 *
 * A number set by an admin replaces the default.
 *
 * Arguments:
 * * pool - Text ID of the pool.
 */
/datum/preferences/proc/numina_budget(pool)
	var/list/dots = read_preference(/datum/preference/numina_admin/dots)
	if(!isnull(dots[pool]))
		return dots[pool]
	return pool == NUMINA_POOL_FAITH ? NUMINA_DEFAULT_FAITH_DOTS : NUMINA_DEFAULT_DOTS

/**
 * Limit new spending but allow players to lower ranks above the budget.
 *
 * An admin can reduce the pool after the dots were spent, so the sheet may already be over it.
 * Only the difference between the requested rank and the old rank counts as new spending.
 *
 * Arguments:
 * * paths - Current ranks keyed by Path ID.
 * * path_id - Text ID of the Path in the Numina catalog.
 * * rank - Requested whole rank from 0 to 5, not the number of dots to add.
 * * budget - Total number of dots the player may allocate in this class.
 */
/proc/numina_can_spend(list/paths, path_id, rank, budget)
	if(rank <= paths[path_id])
		return TRUE
	// Replace the old rank in the total instead of charging for both ranks.
	var/remaining = budget - rank
	for(var/id in paths)
		if(id != path_id)
			remaining -= paths[id]
	return remaining >= 0
#endif
