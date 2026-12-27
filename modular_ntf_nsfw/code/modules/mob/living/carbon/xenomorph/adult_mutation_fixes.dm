// Restore the adult latching-hugger mutation description and trait handling.
/datum/mutation_upgrade/veil/oviposition
	desc = "Egg Lay now creates eggs with your selected type of hugger inside and unlocks new alternative, latching huggers by right clicking the lay egg button. The plasma cost is set to 40% of its their original value and its cooldown is set to 50% of its original value. You lose the ability, Spawn Huggers."

/datum/mutation_upgrade/veil/oviposition/on_mutation_enabled()
	. = ..()
	ADD_TRAIT(xenomorph_owner, TRAIT_LATCHING_HUGGERS_ONLY, "[type]")

/datum/mutation_upgrade/veil/oviposition/on_mutation_disabled()
	. = ..()
	REMOVE_TRAIT(xenomorph_owner, TRAIT_LATCHING_HUGGERS_ONLY, "[type]")

// Restore the adult aphrotoxin description for the defiler reagent selector.
/datum/action/ability/xeno_action/select_reagent
	desc = "Selects which reagent to use for reagent slash and noxious gas. Neuro causes increasing pain and stamina damage. Hemodile slows targets down, multiplied by each other xeno-based toxin. Transvitox converts burns to toxin, and causes additional toxin damage when they take brute damage, both effects multiplied by other xeno-based toxins. Ozelomelyn purges all medicines from their system rapidly and causes minor toxin damage. Aphrotoxin boosts larva growth in hosts and makes them stumble around."

// Restore Aphrotoxin to the reagent-driven defiler mutations.
/datum/mutation_upgrade/shell/panic_gas/on_staggered(datum/source, amount, ignore_canstun)
	var/plasma_cost = xenomorph_owner.xeno_caste.plasma_max * multiplier
	if(!can_be_activated || (xenomorph_owner.plasma_stored < plasma_cost) || xenomorph_owner.stat != CONSCIOUS)
		return
	var/datum/effect_system/smoke_spread/emitted_gas
	switch(xenomorph_owner.selected_reagent)
		if(/datum/reagent/toxin/xeno_neurotoxin)
			emitted_gas = new /datum/effect_system/smoke_spread/xeno/neuro/light/extinguishing(xenomorph_owner)
		if(/datum/reagent/toxin/xeno_hemodile)
			emitted_gas = new /datum/effect_system/smoke_spread/xeno/hemodile/light(xenomorph_owner)
		if(/datum/reagent/toxin/xeno_transvitox)
			emitted_gas = new /datum/effect_system/smoke_spread/xeno/transvitox/light(xenomorph_owner)
		if(/datum/reagent/toxin/xeno_ozelomelyn)
			emitted_gas = new /datum/effect_system/smoke_spread/xeno/ozelomelyn/light(xenomorph_owner)
		if(/datum/reagent/toxin/xeno_aphrotoxin)
			emitted_gas = new /datum/effect_system/smoke_spread/xeno/aphrotoxin/light(xenomorph_owner)
	if(!emitted_gas)
		return
	emitted_gas.set_up(2, get_turf(xenomorph_owner))
	emitted_gas.start()
	xenomorph_owner.use_plasma(plasma_cost)
	can_be_activated = FALSE

/datum/mutation_upgrade/spur/envenomed/on_selected_reagent(datum/source, datum/reagent/old_reagent_typepath, datum/reagent/new_reagent_typepath)
	SIGNAL_HANDLER
	if(particle_holder)
		QDEL_NULL(particle_holder)
	switch(new_reagent_typepath)
		if(/datum/reagent/toxin/xeno_neurotoxin)
			particle_holder = new(xenomorph_owner, /particles/xeno_slash/neurotoxin)
		if(/datum/reagent/toxin/xeno_hemodile)
			particle_holder = new(xenomorph_owner, /particles/xeno_slash/hemodile)
		if(/datum/reagent/toxin/xeno_transvitox)
			particle_holder = new(xenomorph_owner, /particles/xeno_slash/transvitox)
		if(/datum/reagent/toxin/xeno_ozelomelyn)
			particle_holder = new(xenomorph_owner, /particles/xeno_slash/ozelomelyn)
		if(/datum/reagent/toxin/xeno_aphrotoxin)
			particle_holder = new(xenomorph_owner, /particles/xeno_slash/aphrotoxin)
	if(!particle_holder)
		return
	particle_holder.pixel_x = 16
	particle_holder.pixel_y = 12
