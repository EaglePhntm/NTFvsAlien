// Latching and adult aphrotoxin hugger behavior restored from the base carrier implementation.

/datum/action/ability/activable/xeno/throw_hugger/use_ability(atom/A)
	//target a hugger on the ground to store it directly (unless its a fake/harmless hugger)
	if(istype(A, /obj/item/clothing/mask/facehugger))
		if(isturf(get_turf(A)) && xeno_owner.Adjacent(A))
			if(!xeno_owner.issamexenohive(A))
				to_chat(xeno_owner, span_warning("That facehugger is tainted!"))
				xeno_owner.dropItemToGround(A)
				return fail_activate()
			if(xeno_owner.store_hugger(A))
				return succeed_activate()
			else
				return fail_activate()

	var/obj/item/clothing/mask/facehugger/F = xeno_owner.get_active_held_item()
	if(!istype(F) || F.stat == DEAD) //empty active hand
		//if no hugger in active hand, we take one from our storage
		if(!xeno_owner.huggers)
			to_chat(xeno_owner, span_warning("We don't have any facehuggers to use!"))
			return fail_activate()
		var/huggerpath = xeno_owner.selected_hugger_type
		if(HAS_TRAIT(owner, TRAIT_LATCHING_HUGGERS_ONLY))
			huggerpath = GLOB.hugger_to_latching[huggerpath] || huggerpath
		F = new huggerpath(get_turf(xeno_owner), xeno_owner.hivenumber, xeno_owner)
		xeno_owner.huggers--

		xeno_owner.put_in_active_hand(F)
		to_chat(xeno_owner, span_xenonotice("We grab one of the facehuggers in our storage. Now sheltering: [xeno_owner.huggers] / [xeno_owner.xeno_caste.huggers_max]."))

	if(!cooldown_timer)
		if(fire_immunity_transfer > 0)
			var/datum/status_effect/resin_jelly_coating/fire_immunity_effect = xeno_owner.has_status_effect(STATUS_EFFECT_RESIN_JELLY_COATING)
			if(fire_immunity_effect)
				fire_immunity_effect.duration = max(1, fire_immunity_effect.duration - fire_immunity_transfer)
				fire_immunity_effect.check_duration()
				F.set_fire_immunity(TRUE)
		F.impact_time = max(0.5 SECONDS, initial(F.impact_time) * activation_time_multiplier)
		F.activate_time = max(0.5 SECONDS, initial(F.activate_time) * activation_time_multiplier)
		F.proximity_time = max(0.5 SECONDS, initial(F.proximity_time) * activation_time_multiplier)
		F.leap_range = leapping_range
		xeno_owner.dropItemToGround(F)
		playsound(xeno_owner, 'sound/effects/throw.ogg', 30, TRUE)
		F.stat = CONSCIOUS //Hugger is conscious
		F.leaping = FALSE //Hugger is not leaping
		F.facehugger_register_source(xeno_owner) //Set us as the source
		F.throw_at(A, CARRIER_HUGGER_THROW_DISTANCE, CARRIER_HUGGER_THROW_SPEED)
		if(fake_hugger_gradiant_percentage > 0 && !istype(F, /obj/item/clothing/mask/facehugger/combat/harmless))
			var/obj/item/clothing/mask/facehugger/combat/harmless/fake = new(get_turf(xeno_owner), xeno_owner.get_xeno_hivenumber(), xeno_owner)
			fake.set_fire_immunity(F.fire_immune)
			fake.impact_time = F.impact_time
			fake.activate_time = F.activate_time
			fake.proximity_time = F.proximity_time
			fake.leap_range = F.leap_range
			fake.stat = F.stat
			fake.leaping = F.leaping
			fake.facehugger_register_source(xeno_owner)
			fake.throw_at(get_step(A, pick(CARDINAL_ALL_DIRS)), CARRIER_HUGGER_THROW_DISTANCE, CARRIER_HUGGER_THROW_SPEED)
			fake.set_filtercolor(color_matrix_gradient(color_to_matrix(fake.filtercolor), color_to_matrix(F.filtercolor), fake_hugger_gradiant_percentage))
			fake.lifecycle /= 3
		xeno_owner.visible_message(span_xenowarning("\The [xeno_owner] throws something towards \the [A]!"), \
		span_xenowarning("We throw a facehugger towards \the [A]!"))
		add_cooldown()
		return succeed_activate()

/mob/living/carbon/xenomorph/store_hugger(obj/item/clothing/mask/facehugger/F, message = TRUE, forced = FALSE) //todo: wrap this into ability
	if(istype(F, /obj/item/clothing/mask/facehugger/combat/harmless))
		to_chat(src, span_notice("This fakehugger is useless to absorb."))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_LATCHING_HUGGERS_ONLY) && !(istype(F, /obj/item/clothing/mask/facehugger/latching)))
		to_chat(src, span_notice("We are currently not capable of absorbing non-latching facehuggers."))
		return FALSE
	if(huggers < xeno_caste.huggers_max)
		if(F.stat == DEAD && !forced)
			to_chat(src, span_notice("This facehugger has already expired, we cannot salvage it."))
			return FALSE
		F.kill_hugger()
		huggers++
		if(message)
			playsound(src, 'sound/voice/alien/drool2.ogg', 50, 0, 1)
			to_chat(src, span_notice("We salvage this facehugger's biomass to produce another. Now sheltering: [huggers] / [xeno_caste.huggers_max]."))
		return TRUE
	else if(message)
		to_chat(src, span_warning("We can't carry any more facehuggers!"))
		return FALSE
