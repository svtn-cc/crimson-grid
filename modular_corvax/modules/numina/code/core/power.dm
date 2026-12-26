#ifdef NUMINA_ENABLED
/**
 * Base power for mortals. Uses Willpower and checks focus before activation.
 */
/datum/discipline_power/numina
	abstract_type = /datum/discipline_power/numina
	vitae_cost = 0
	spawns_magic_effect = FALSE
	/// A rank must enable activation before it can spend Willpower.
	var/implemented = FALSE
	/// How long the owner must prepare before paying Willpower.
	var/preparation_time = 0
	/// Flags that change what can interrupt do_after for this power.
	var/preparation_flags = NONE
	/// Keep focus after the power starts.
	var/requires_concentration = FALSE
	/// Allow a new power to end this one automatically.
	var/yields_focus = FALSE

/**
 * Check current Willpower instead of a vampire's blood pool.
 */
/datum/discipline_power/numina/can_afford()
	return owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) >= willpower_cost

/**
 * Keep the action button disabled when the rank cannot be used.
 *
 * DarkPack also calls this before targeting and payment, so an unfinished rank never costs anything.
 *
 * Arguments:
 * * alert - Boolean. TRUE lets the parent explain why activation failed.
 */
/datum/discipline_power/numina/can_activate_untargeted(alert = FALSE)
	return implemented && ..()

/**
 * Check ownership, driving and focus without interrupting the current power.
 *
 * Arguments:
 * * alert - Boolean. TRUE tells the owner why activation failed.
 */
/datum/discipline_power/numina/check_discipline_flags(alert = FALSE)
	if(!..())
		return FALSE
	var/datum/component/numina/numina = owner.GetComponent(/datum/component/numina)
	if(!numina?.is_practitioner())
		return FALSE
	if(istype(owner.loc, /obj/darkpack_car))
		var/obj/darkpack_car/car = owner.loc
		if(car.driver == owner)
			if(alert)
				to_chat(owner, span_warning("За рулём нельзя применить \"[src]\"!"))
			return FALSE
	// Instant powers that need no focus can run alongside a held power.
	if((preparation_time || requires_concentration) && numina.focus && numina.focus != src && !numina.focus.yields_focus)
		if(alert)
			to_chat(owner, span_warning("Вы уже сосредоточены на силе \"[numina.focus]\"!"))
		return FALSE
	return TRUE

/**
 * Delay the first payment until preparation succeeds. Refreshes still pay immediately.
 *
 * A failed preparation must not cost the player a point.
 *
 * Arguments:
 * * commit - Boolean. TRUE pays after preparation instead of checking the cost.
 */
/datum/discipline_power/numina/spend_resources(commit = FALSE)
	// DarkPack calls this before pre_activation_checks, when the cast can still fail.
	if(mid_activate && !commit)
		return can_afford()
	return ..()

/**
 * Prepare the power and check the target again before spending Willpower.
 *
 * Arguments:
 * * target - Target of the power, or null for a power without a target.
 */
/datum/discipline_power/numina/pre_activation_checks(atom/target)
	var/datum/component/numina/numina = owner.GetComponent(/datum/component/numina)
	if(!numina || !check_discipline_flags())
		return FALSE
	// Only starting a new power should interrupt the old one, not checking its button.
	if((preparation_time || requires_concentration) && numina.focus && numina.focus != src)
		numina.interrupt_focus()
	if(preparation_time)
		numina.focus = src
		RegisterSignal(owner, COMSIG_MOB_AFTER_APPLY_DAMAGE, PROC_REF(on_damage))
		var/completed = do_after(owner, preparation_time, target, preparation_flags, extra_checks = CALLBACK(src, PROC_REF(can_continue), numina, target))
		if(QDELETED(src) || QDELETED(owner) || QDELETED(numina))
			return FALSE
		UnregisterSignal(owner, COMSIG_MOB_AFTER_APPLY_DAMAGE)
		// Another power may have taken focus while do_after was waiting.
		if(numina.focus != src)
			return FALSE
		numina.focus = null
		if(!completed)
			return FALSE
	if(!check_discipline_flags() || (target_type != NONE && !can_still_affect(target)))
		return FALSE
	return spend_resources(TRUE)

/**
 * Stop do_after if the owner loses focus or can no longer reach the target.
 *
 * The timed action calls this repeatedly while the owner prepares the power.
 *
 * Arguments:
 * * numina - Sheet that held focus when preparation began.
 * * target - Target of the power, or null for a power without a target.
 */
/datum/discipline_power/numina/proc/can_continue(datum/component/numina/numina, atom/target)
	return !QDELETED(numina) && numina.focus == src && check_discipline_flags() && (target_type == NONE || can_still_affect(target, FALSE))

/**
 * Interrupt preparation only if the owner actually took damage.
 *
 * Arguments:
 * * source - Body that sent the signal.
 * * damage_dealt - Number of damage points the owner actually took.
 */
/datum/discipline_power/numina/proc/on_damage(mob/living/source, damage_dealt)
	SIGNAL_HANDLER
	var/datum/component/numina/numina = source.GetComponent(/datum/component/numina)
	if(damage_dealt > 0 && numina?.focus == src)
		numina.interrupt_focus()

/**
 * Keep focus for powers that need concentration after a successful cast.
 *
 * Arguments:
 * * target - Target of the power, or null for a power without a target.
 */
/datum/discipline_power/numina/activate(atom/target)
	. = ..()
	if(. && requires_concentration)
		var/datum/component/numina/numina = owner.GetComponent(/datum/component/numina)
		numina.focus = src

/**
 * Release focus without clearing a newer power that replaced this one.
 *
 * Arguments:
 * * target - Target of the power, or null for a power without a target.
 * * direct - Boolean. TRUE ends the power early and cancels its timer.
 */
/datum/discipline_power/numina/deactivate(atom/target, direct = FALSE)
	var/datum/component/numina/numina = owner.GetComponent(/datum/component/numina)
	if(numina?.focus == src)
		numina.focus = null
	return ..()
#endif
