// Adult xeno ability/gas integration restored from the original base implementation.

/datum/action/ability/xeno_action/emit_neurogas/dispense_gas(time_left = 3, datum/effect_system/smoke_spread/emitted_gas)
	if(time_left <= 0)
		return
	if(!emitted_gas)
		switch(xeno_owner.selected_reagent)
			if(/datum/reagent/toxin/xeno_neurotoxin)
				if(opaque)
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/neuro/medium(xeno_owner)
				else
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/neuro/light/extinguishing(xeno_owner)
			if(/datum/reagent/toxin/xeno_hemodile)
				if(opaque)
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/hemodile(xeno_owner)
				else
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/hemodile/light(xeno_owner)
			if(/datum/reagent/toxin/xeno_transvitox)
				if(opaque)
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/transvitox(xeno_owner)
				else
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/transvitox/light(xeno_owner)
			if(/datum/reagent/toxin/xeno_ozelomelyn)
				if(opaque)
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/ozelomelyn(xeno_owner)
				else
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/ozelomelyn/light(xeno_owner)
			if(/datum/reagent/toxin/xeno_aphrotoxin)
				if(opaque)
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/aphrotoxin/opaque(xeno_owner)
				else
					emitted_gas = new /datum/effect_system/smoke_spread/xeno/aphrotoxin/light(xeno_owner)

	if(xeno_owner.IsStaggered()) //If we got staggered, return
		to_chat(xeno_owner, span_xenowarning("We try to emit toxins but are staggered!"))
		toggle_particles(FALSE)
		return
	if(xeno_owner.IsStun() || xeno_owner.IsParalyzed())
		to_chat(xeno_owner, span_xenowarning("We try to emit toxins but are disabled!"))
		toggle_particles(FALSE)
		return
	var/turf/T = get_turf(xeno_owner)
	playsound(T, 'sound/effects/smoke.ogg', 25, FALSE, MEDIUM_SOUND_RANGE)
	if(time_left > 1)
		emitted_gas.set_up(radius, T)
	else //last emission is larger
		emitted_gas.set_up(CEILING(radius*1.3,1), T)
	emitted_gas.start()
	T.visible_message(span_danger("Noxious smoke billows from the hulking xenomorph!"))
	toggle_particles(FALSE)
	addtimer(CALLBACK(src, PROC_REF(dispense_gas), time_left - 1, emitted_gas), DEFILER_GAS_DELAY)

// Toggles particles on or off, depending on the defined var.

/datum/action/ability/xeno_action/emit_neurogas/toggle_particles(activate)
	if(!activate)
		QDEL_NULL(particle_holder)
		return

	switch(xeno_owner.selected_reagent)
		if(/datum/reagent/toxin/xeno_neurotoxin)
			particle_holder = new(owner, /particles/xeno_smoke/neurotoxin)
		if(/datum/reagent/toxin/xeno_hemodile)
			particle_holder = new(owner, /particles/xeno_smoke/hemodile)
		if(/datum/reagent/toxin/xeno_transvitox)
			particle_holder = new(owner, /particles/xeno_smoke/transvitox)
		if(/datum/reagent/toxin/xeno_ozelomelyn)
			particle_holder = new(owner, /particles/xeno_smoke/ozelomelyn)
		if(/datum/reagent/toxin/xeno_aphrotoxin)
			particle_holder = new(owner, /particles/xeno_smoke/aphrotoxin)
	particle_holder.pixel_x = 16
	particle_holder.pixel_y = 16

// ***************************************
// *********** Inject Egg Neurogas
// ***************************************

/datum/action/ability/activable/xeno/inject_egg_neurogas/use_ability(atom/A)
	if(!owner.Adjacent(A))
		A.balloon_alert(owner, "out of reach!")
		return fail_activate()

	if(istype(A, /obj/alien/egg/gas))
		A.balloon_alert(xeno_owner, "egg already injected!")
		return fail_activate()

	if(!istype(A, /obj/alien/egg/hugger))
		return fail_activate()

	var/obj/alien/egg/alien_egg = A
	if(alien_egg.maturity_stage != alien_egg.stage_ready_to_burst)
		alien_egg.balloon_alert(xeno_owner, "egg not mature!")
		return fail_activate()

	alien_egg.balloon_alert_to_viewers("injecting...")
	xeno_owner.visible_message(span_danger("[xeno_owner] starts injecting the egg with neurogas, killing the little one inside!"), \
		span_xenodanger("We extend our stinger into the egg, filling it with gas, killing the little one inside!"))
	if(!do_after(xeno_owner, 2 SECONDS, NONE, alien_egg, BUSY_ICON_HOSTILE))
		alien_egg.balloon_alert_to_viewers("canceled injection")
		xeno_owner.visible_message(span_danger("The stinger retracts from [xeno_owner], leaving the egg and little one alive."), \
			span_xenodanger("Our stinger retracts, leaving the egg and little one alive."))
		return fail_activate()

	if(alien_egg.maturity_stage != alien_egg.stage_ready_to_burst)
		alien_egg.balloon_alert(xeno_owner, "egg not mature!")
		return fail_activate()

	alien_egg.balloon_alert_to_viewers("injected")
	succeed_activate()
	add_cooldown()

	var/obj/alien/egg/gas/newegg = new(A.loc, xeno_owner.get_xeno_hivenumber())
	switch(xeno_owner.selected_reagent)
		if(/datum/reagent/toxin/xeno_neurotoxin)
			newegg.gas_type = /datum/effect_system/smoke_spread/xeno/neuro/medium
		if(/datum/reagent/toxin/xeno_ozelomelyn)
			newegg.gas_type = /datum/effect_system/smoke_spread/xeno/ozelomelyn
		if(/datum/reagent/toxin/xeno_hemodile)
			newegg.gas_type = /datum/effect_system/smoke_spread/xeno/hemodile
		if(/datum/reagent/toxin/xeno_transvitox)
			newegg.gas_type = /datum/effect_system/smoke_spread/xeno/transvitox
		if(/datum/reagent/toxin/xeno_aphrotoxin)
			newegg.gas_type = /datum/effect_system/smoke_spread/xeno/aphrotoxin
	qdel(alien_egg)

	owner.record_war_crime()
	GLOB.round_statistics.defiler_inject_egg_neurogas++
	SSblackbox.record_feedback("tally", "round_statistics", 1, "defiler_inject_egg_neurogas")

// ***************************************
// *********** Reagent selection
// ***************************************

/datum/action/ability/xeno_action/select_reagent/select_reagent_radial()
	//List of toxin images
	// This is cursed, don't copy this code its the WRONG way to do this.
	// TODO: generate this from GLOB.defiler_toxin_type_list
	var/static/list/defiler_toxin_images_list = list(
		DEFILER_NEUROTOXIN = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_NEUROTOXIN),
		DEFILER_HEMODILE = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_HEMODILE),
		DEFILER_TRANSVITOX = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_TRANSVITOX),
		DEFILER_OZELOMELYN = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_OZELOMELYN),
		DEFILER_APHROTOXIN = image('ntf_modular/icons/Xeno/actions.dmi', icon_state = DEFILER_APHROTOXIN),
		)
	var/toxin_choice = show_radial_menu(owner, owner, defiler_toxin_images_list, radius = 48)
	if(!toxin_choice)
		return
	for(var/toxin in GLOB.defiler_toxin_type_list)
		var/datum/reagent/R = GLOB.chemical_reagents_list[toxin]
		if(R.name == toxin_choice)
			xeno_owner.set_selected_reagent(R.type)
			break
	xeno_owner.balloon_alert(xeno_owner, "[toxin_choice]")
	update_button_icon()
	return succeed_activate()

// ***************************************
// *********** Reagent slash
// ***************************************

/datum/action/ability/xeno_action/reagent_slash/toggle_particles(activate)
	if(!activate)
		QDEL_NULL(particle_holder)
		return

	switch(xeno_owner.selected_reagent)
		if(/datum/reagent/toxin/xeno_neurotoxin)
			particle_holder = new(owner, /particles/xeno_slash/neurotoxin)
		if(/datum/reagent/toxin/xeno_hemodile)
			particle_holder = new(owner, /particles/xeno_slash/hemodile)
		if(/datum/reagent/toxin/xeno_transvitox)
			particle_holder = new(owner, /particles/xeno_slash/transvitox)
		if(/datum/reagent/toxin/xeno_ozelomelyn)
			particle_holder = new(owner, /particles/xeno_slash/ozelomelyn)
		if(/datum/reagent/toxin/xeno_aphrotoxin)
			particle_holder = new(owner, /particles/xeno_slash/aphrotoxin)
	particle_holder.pixel_x = 16
	particle_holder.pixel_y = 12

// ***************************************
// *********** Tentacle
// ***************************************

