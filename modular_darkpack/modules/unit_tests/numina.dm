#ifdef NUMINA_ENABLED
/**
 * Check that access follows the account and live edits update only the intended actions.
 */
/datum/unit_test/numina_admin/Run()
	var/datum/preferences/prefs = new(new /datum/client_interface)
	var/datum/preference/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	var/astral_id = /datum/discipline/numina/astral::id
	var/faith_id = /datum/discipline/numina/faith::id
	var/list/choice = list("class" = NUMINA_PSYCHIC, "paths" = list((astral_id) = 5))
	TEST_ASSERT(!sheet.is_accessible(prefs), "Numina must require an account whitelist.")
	TEST_ASSERT(!prefs.update_preference(sheet, choice), "Hidden selections must reject edits.")
	prefs.grant_whitelist(WHITELIST_TRUE_FAITH)
	TEST_ASSERT(sheet.is_accessible(prefs), "The True Faith whitelist must open the menu.")
	TEST_ASSERT(prefs.numina_class_allowed(NUMINA_FAITH), "The True Faith whitelist must allow Faith.")
	TEST_ASSERT(!prefs.numina_class_allowed(NUMINA_PSYCHIC), "The True Faith whitelist must not allow Psychic Paths.")
	TEST_ASSERT(!prefs.numina_class_allowed(NUMINA_HEDGE), "The True Faith whitelist must not allow Hedge Paths.")
	prefs.revoke_whitelist(WHITELIST_TRUE_FAITH)
	prefs.grant_whitelist(WHITELIST_NUMINA_HEDGE)
	TEST_ASSERT(sheet.is_accessible(prefs), "The Hedge whitelist must open the menu.")
	TEST_ASSERT(prefs.numina_class_allowed(NUMINA_HEDGE), "The Hedge whitelist must allow Hedge Paths.")
	TEST_ASSERT(!prefs.numina_class_allowed(NUMINA_PSYCHIC), "The Hedge whitelist must not allow Psychic Paths.")
	prefs.revoke_whitelist(WHITELIST_NUMINA_HEDGE)
	prefs.grant_whitelist(WHITELIST_NUMINA_PSYCHIC)
	TEST_ASSERT(sheet.is_accessible(prefs), "The Psychic whitelist must open the menu.")
	TEST_ASSERT(prefs.numina_class_allowed(NUMINA_PSYCHIC), "The Psychic whitelist must allow Psychic Paths.")
	TEST_ASSERT(!prefs.numina_class_allowed(NUMINA_HEDGE), "The Psychic whitelist must not allow Hedge Paths.")
	TEST_ASSERT(!prefs.numina_class_allowed(NUMINA_FAITH), "The Psychic whitelist must not allow Faith.")
	var/mob/living/carbon/human/consistent/character = EASY_ALLOCATE()
	character.mind_initialize()
	sheet.apply_to_human(character, choice, prefs)
	var/datum/component/numina/numina = character.GetComponent(/datum/component/numina)
	TEST_ASSERT_EQUAL(numina?.selected_paths?[astral_id], 5, "A whitelisted sheet must apply.")
	prefs.revoke_whitelist(WHITELIST_NUMINA_PSYCHIC)
	sheet.apply_to_human(character, choice, prefs)
	TEST_ASSERT(isnull(character.GetComponent(/datum/component/numina)), "A revoked whitelist must stop the saved sheet.")
	prefs.grant_whitelist(WHITELIST_NUMINA_PSYCHIC)
	sheet.apply_to_human(character, choice, prefs)
	numina = character.GetComponent(/datum/component/numina)
	numina.bind_character(character.mind)
	var/datum/action/discipline/astral = numina.actions_by_path[astral_id]
	TEST_ASSERT_EQUAL(astral.discipline.level, 5, "Spawn must grant the selected rank.")
	var/telekinesis_id = /datum/discipline/numina/telekinesis::id
	numina.set_path_rank(telekinesis_id, 3)
	numina.set_path_rank(astral_id, 2)
	TEST_ASSERT_EQUAL(numina.selected_paths[telekinesis_id], 3, "Editing a Path must not overwrite another Path on the current body.")
	astral = numina.actions_by_path[astral_id]
	TEST_ASSERT_EQUAL(astral.discipline.level, 2, "Changing the saved rank must update the action.")
	numina.set_path_rank(faith_id, 3)
	TEST_ASSERT_EQUAL(numina.actions_by_path[astral_id], astral, "Granting another class must keep the existing action.")
	TEST_ASSERT(numina.protection?.owner == character, "Faith must grant protection immediately.")
	numina.set_path_rank(faith_id, 0)
	TEST_ASSERT(!numina.protection && !numina.actions_by_path[faith_id], "Clearing Faith must remove both actions.")
	TEST_ASSERT_EQUAL(numina.actions_by_path[astral_id], astral, "Clearing Faith must keep the other class.")
	qdel(prefs)

/**
 * Check Path ranks, class limits and the shape of the saved sheet.
 */
/datum/unit_test/numina_selection/Run()
	var/datum/preferences/prefs = new(new /datum/client_interface)
	prefs.grant_whitelist(WHITELIST_NUMINA_PSYCHIC)
	prefs.grant_whitelist(WHITELIST_NUMINA_HEDGE)
	prefs.grant_whitelist(WHITELIST_TRUE_FAITH)
	var/datum/preference/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	TEST_ASSERT_EQUAL(sheet.compile_ui_data(null, sheet.create_default_value()), "numina_none", "A new mortal must start without Numina.")
	var/astral_id = /datum/discipline/numina/astral::id
	var/telekinesis_id = /datum/discipline/numina/telekinesis::id
	var/pyrokinesis_id = /datum/discipline/numina/pyrokinesis::id
	var/list/paths = list((astral_id) = 5, (telekinesis_id) = 5)
	var/list/choice = list("class" = NUMINA_PSYCHIC, "paths" = paths)
	TEST_ASSERT(sheet.is_valid(choice, prefs), "Two full Paths must fit the ten test dots.")
	paths[pyrokinesis_id] = 1
	TEST_ASSERT(sheet.is_valid(choice, prefs), "A sheet filled by an admin must still load.")
	TEST_ASSERT(!numina_can_spend(paths, pyrokinesis_id, 2, 10), "Players cannot add dots above the budget.")
	TEST_ASSERT(numina_can_spend(paths, astral_id, 4, 10), "Players must be able to lower an over-budget sheet.")
	paths -= pyrokinesis_id
	TEST_ASSERT(!numina_can_spend(paths, pyrokinesis_id, 1, 10), "Players cannot buy an eleventh dot.")
	paths[telekinesis_id] = 1
	paths[astral_id] = 6
	TEST_ASSERT(!sheet.is_valid(choice, prefs), "A Path cannot exceed five ranks.")
	paths[astral_id] = 1.5
	TEST_ASSERT(!sheet.is_valid(choice, prefs), "Ranks must be whole dots.")
	choice["paths"] = list((/datum/discipline/numina/healing::id) = 1)
	TEST_ASSERT(!sheet.is_valid(choice, prefs), "A psychic cannot select Healing.")
	choice = list("class" = NUMINA_FAITH, "paths" = list((/datum/discipline/numina/faith::id) = 2))
	TEST_ASSERT(sheet.is_valid(choice, prefs), "Faith must not require extra fields.")
	choice["extra"] = TRUE
	TEST_ASSERT(!sheet.is_valid(choice, prefs), "Unknown fields must be rejected.")
	qdel(prefs)

/**
 * Admin grants must mix classes, survive a class change and stay out of the player's reach.
 */
/datum/unit_test/numina_grants/Run()
	var/datum/preferences/prefs = new(new /datum/client_interface)
	prefs.grant_whitelist(WHITELIST_NUMINA_PSYCHIC)
	prefs.grant_whitelist(WHITELIST_NUMINA_HEDGE)
	var/datum/preference/sheet = GLOB.preference_entries[/datum/preference/choiced/numina]
	var/datum/preference/grants = GLOB.preference_entries[/datum/preference/numina_admin/grants]
	var/astral_id = /datum/discipline/numina/astral::id
	var/healing_id = /datum/discipline/numina/healing::id
	var/faith_id = /datum/discipline/numina/faith::id
	TEST_ASSERT(!prefs.update_preference(grants, list((healing_id) = 5)), "Players must not write their own grants.")
	TEST_ASSERT(prefs.write_preference(grants, list((astral_id) = 4, (healing_id) = 5, (faith_id) = 3, "unknown" = 5)), "Admins must be able to write grants.")
	TEST_ASSERT(!("unknown" in prefs.read_preference(grants.type)), "Unknown Paths must be dropped.")

	var/list/psychic = list("class" = NUMINA_PSYCHIC, "paths" = list((astral_id) = 2))
	var/mob/living/carbon/human/consistent/character = EASY_ALLOCATE()
	sheet.apply_to_human(character, psychic, prefs)
	var/datum/component/numina/numina = character.GetComponent(/datum/component/numina)
	TEST_ASSERT_EQUAL(numina?.selected_paths[astral_id], 4, "The higher of the two ranks must apply.")
	TEST_ASSERT_EQUAL(numina.selected_paths[healing_id], 5, "A grant from another class must apply.")
	TEST_ASSERT_EQUAL(numina.selected_paths[faith_id], 3, "A grant must work on a body without a whitelist.")
	TEST_ASSERT(prefs.get_join_problem(), "A grant without a whitelist must stop the next join.")
	prefs.grant_whitelist(WHITELIST_TRUE_FAITH)
	TEST_ASSERT(!prefs.get_numina_access_problem(), "Whitelists for every granted class must allow joining.")

	sheet.apply_to_human(character, list("class" = NUMINA_HEDGE, "paths" = list()), prefs)
	TEST_ASSERT_EQUAL(numina.selected_paths[astral_id], 4, "Grants must survive a class change.")
	prefs.revoke_whitelist(WHITELIST_NUMINA_PSYCHIC)
	prefs.revoke_whitelist(WHITELIST_NUMINA_HEDGE)
	psychic["paths"] = list((astral_id) = 5)
	sheet.apply_to_human(character, psychic, prefs)
	TEST_ASSERT_EQUAL(numina.selected_paths[astral_id], 4, "Without whitelists only the granted rank must remain.")
	TEST_ASSERT_EQUAL(numina.selected_paths[healing_id], 5, "Revoking every whitelist must keep the grants.")

	// This body never went through a job, so nothing has bound its sheet to a mind.
	character.mind_initialize()
	var/datum/admin_preference_editor/editor = new
	editor.numina_apply_rank(character, healing_id, 3)
	var/datum/action/discipline/healing = numina.actions_by_path[healing_id]
	TEST_ASSERT(healing?.owner == character, "A live grant must give buttons to a body spawned without a job.")
	qdel(editor)
	qdel(prefs)

/**
 * The two dot pools must stay separate, and only admins may change them.
 */
/datum/unit_test/numina_dots/Run()
	var/datum/preferences/prefs = new(new /datum/client_interface)
	var/datum/preference/dots = GLOB.preference_entries[/datum/preference/numina_admin/dots]
	TEST_ASSERT_EQUAL(numina_pool(NUMINA_PSYCHIC), numina_pool(NUMINA_HEDGE), "Psychic Phenomena and Hedge Magic must share a pool.")
	TEST_ASSERT_NOTEQUAL(numina_pool(NUMINA_FAITH), numina_pool(NUMINA_HEDGE), "True Faith must have its own pool.")
	TEST_ASSERT_EQUAL(prefs.numina_budget(NUMINA_POOL_COMMON), NUMINA_DEFAULT_DOTS, "An unset pool must use the default.")
	TEST_ASSERT_EQUAL(prefs.numina_budget(NUMINA_POOL_FAITH), NUMINA_DEFAULT_FAITH_DOTS, "An unset Faith pool must use its own default.")
	TEST_ASSERT(!prefs.update_preference(dots, list(NUMINA_POOL_FAITH = 5)), "Players must not set their own dots.")
	prefs.write_preference(dots, list(NUMINA_POOL_FAITH = 0))
	TEST_ASSERT_EQUAL(prefs.numina_budget(NUMINA_POOL_FAITH), 0, "Zero dots must not fall back to the default.")
	TEST_ASSERT_EQUAL(prefs.numina_budget(NUMINA_POOL_COMMON), NUMINA_DEFAULT_DOTS, "Changing one pool must not change the other.")
	prefs.write_preference(dots, list(NUMINA_POOL_FAITH = 50, NUMINA_POOL_COMMON = 2.5))
	TEST_ASSERT_EQUAL(prefs.numina_budget(NUMINA_POOL_FAITH), NUMINA_MAX_RANK, "A pool cannot exceed what its class can spend.")
	TEST_ASSERT_EQUAL(prefs.numina_budget(NUMINA_POOL_COMMON), NUMINA_DEFAULT_DOTS, "A broken number must fall back to the default.")
	qdel(prefs)

/**
 * Check when recovery stops and when the character keeps or loses the sheet.
 */
/datum/unit_test/numina_character/Run()
	var/mob/living/carbon/human/consistent/character = EASY_ALLOCATE()
	character.mind_initialize()
	var/datum/component/numina/numina = character.AddComponent(/datum/component/numina)
	numina.bind_character(character.mind)
	character.st_set_stat(STAT_PERMANENT_WILLPOWER, 4)
	var/maximum = character.st_get_stat(STAT_PERMANENT_WILLPOWER)
	character.st_set_stat(STAT_TEMPORARY_WILLPOWER, maximum - 1)
	numina.recover_willpower()
	numina.recover_willpower()
	TEST_ASSERT_EQUAL(character.st_get_stat(STAT_TEMPORARY_WILLPOWER), maximum, "Recovery must stop at permanent Willpower.")
	numina.set_path_rank(/datum/discipline/numina/faith::id, 1)
	character.death()
	TEST_ASSERT_EQUAL(character.GetComponent(/datum/component/numina), numina, "Death must keep the original sheet.")
	numina.suspend_sheet(character)
	numina.on_return(character, null, character.mind)
	character.revive()
	TEST_ASSERT(numina.is_practitioner(), "Revival should preserve the original character's powers.")
	TEST_ASSERT(numina.protection?.owner == character, "Returning to a dead body must keep every button after revival.")
	TEST_ASSERT(character.add_splat(/datum/splat/vampire/ghoul), "Ghouling failed.")
	TEST_ASSERT(isnull(character.GetComponent(/datum/component/numina)), "Ghouling must remove Numina.")
#endif
