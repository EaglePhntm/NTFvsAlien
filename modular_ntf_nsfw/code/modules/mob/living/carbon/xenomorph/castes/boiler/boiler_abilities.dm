// Adult xeno ability/gas integration restored from the original base implementation.

/datum/action/ability/xeno_action/toggle_bomb/reset_selectable_glob_typepath_list()
	selectable_glob_typepaths.Cut()
	if(!fast_gas)
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/corrosive
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/aphro
	else
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/fast
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/corrosive/fast
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/aphro/fast
	if(unique_gas)
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/ozelomelyn
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/hemodile
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/sanguinal
	if(xeno_owner.upgrade == XENO_UPGRADE_PRIMO)
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/lance
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/corrosive/lance
		selectable_glob_typepaths += /datum/ammo/xeno/boiler_gas/aphro/lance
	var/found_pos = selectable_glob_typepaths.Find(xeno_owner.ammo?.type)
	if(!found_pos)
		xeno_owner.ammo = GLOB.ammo_list[selectable_glob_typepaths[1]]
	else
		xeno_owner.ammo = GLOB.ammo_list[selectable_glob_typepaths[(found_pos % length(selectable_glob_typepaths)) + 1]]
	update_button_icon()

// ***************************************
// *********** Gas cloud bomb maker
// ***************************************

/datum/action/ability/xeno_action/create_boiler_bomb/give_action(mob/living/L)
	. = ..()
	var/mutable_appearance/neuroglob_maptext = mutable_appearance(icon = null, icon_state = null, layer = ACTION_LAYER_MAPTEXT)
	visual_references[VREF_MUTABLE_NEUROGLOB_COUNTER] = neuroglob_maptext
	neuroglob_maptext.pixel_x = 25
	neuroglob_maptext.pixel_y = -4
	neuroglob_maptext.maptext = MAPTEXT("<font color=yellow>[xeno_owner.neurotoxin_ammo]")

	var/mutable_appearance/corrosiveglob_maptext = mutable_appearance(icon = null, icon_state = null, layer = ACTION_LAYER_MAPTEXT)
	visual_references[VREF_MUTABLE_CORROSIVEGLOB_COUNTER] = corrosiveglob_maptext
	corrosiveglob_maptext.pixel_x = 25
	corrosiveglob_maptext.pixel_y = 8
	corrosiveglob_maptext.maptext = MAPTEXT("<font color=green>[xeno_owner.corrosive_ammo]")

	var/mutable_appearance/aphroglob_maptext = mutable_appearance(icon = null, icon_state = null, layer = ACTION_LAYER_MAPTEXT)
	visual_references[VREF_MUTABLE_APHROGLOB_COUNTER] = aphroglob_maptext
	aphroglob_maptext.pixel_x = 25
	aphroglob_maptext.pixel_y = 20
	aphroglob_maptext.maptext = MAPTEXT("<font color=magenta>[xeno_owner.aphro_ammo]")

/datum/action/ability/xeno_action/create_boiler_bomb/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return FALSE
	if(xeno_owner.xeno_flags & XENO_ZOOMED)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "can't while zoomed in!")
		return FALSE
	if(!xeno_owner.ammo)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "globule not selected!")
		return FALSE
	var/current_ammo = xeno_owner.corrosive_ammo + xeno_owner.neurotoxin_ammo + xeno_owner.aphro_ammo
	if(current_ammo >= xeno_owner.xeno_caste.max_ammo)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "globule storage full!")
		return FALSE

/datum/action/ability/xeno_action/create_boiler_bomb/action_activate()
	var/unique_glob = TRUE
	switch(xeno_owner.ammo.type)
		if(/datum/ammo/xeno/boiler_gas/corrosive, /datum/ammo/xeno/boiler_gas/corrosive/lance, /datum/ammo/xeno/boiler_gas/corrosive/fast)
			unique_glob = FALSE
			xeno_owner.corrosive_ammo++
			xeno_owner.balloon_alert(xeno_owner, "corrosive globule prepared")
		if(/datum/ammo/xeno/boiler_gas, /datum/ammo/xeno/boiler_gas/lance, /datum/ammo/xeno/boiler_gas/fast)
			unique_glob = FALSE
			xeno_owner.neurotoxin_ammo++
			xeno_owner.balloon_alert(xeno_owner, "neurotoxin globule prepared")
		if(/datum/ammo/xeno/boiler_gas/aphro, /datum/ammo/xeno/boiler_gas/aphro/lance, /datum/ammo/xeno/boiler_gas/aphro/fast)
			unique_glob = FALSE
			xeno_owner.aphro_ammo++
			xeno_owner.balloon_alert(xeno_owner, "aphrotoxin globule prepared")
	if(unique_glob)
		if(xeno_owner.corrosive_ammo > xeno_owner.neurotoxin_ammo)
			xeno_owner.neurotoxin_ammo++
			xeno_owner.balloon_alert(xeno_owner, "neurotoxin globule prepared")
		else
			xeno_owner.corrosive_ammo++
			xeno_owner.balloon_alert(xeno_owner, "corrosive globule prepared")
	xeno_owner.update_ammo_glow()
	update_button_icon()
	succeed_activate()

/datum/action/ability/xeno_action/create_boiler_bomb/update_button_icon()
	desc = "[initial(desc)] Reduces bombard cooldown by [BOILER_BOMBARD_COOLDOWN_REDUCTION / 10] seconds for each stored. Begins to emit light when surpassing [xeno_owner.glob_luminosity_threshold] globs stored."

	button.cut_overlay(visual_references[VREF_MUTABLE_CORROSIVEGLOB_COUNTER])
	var/mutable_appearance/corrosiveglobnumber = visual_references[VREF_MUTABLE_CORROSIVEGLOB_COUNTER]
	corrosiveglobnumber.maptext = MAPTEXT("<font color=green>[xeno_owner.corrosive_ammo]")
	button.add_overlay(visual_references[VREF_MUTABLE_CORROSIVEGLOB_COUNTER])

	button.cut_overlay(visual_references[VREF_MUTABLE_NEUROGLOB_COUNTER])
	var/mutable_appearance/neuroglobnumber = visual_references[VREF_MUTABLE_NEUROGLOB_COUNTER]
	neuroglobnumber.maptext = MAPTEXT("<font color=yellow>[xeno_owner.neurotoxin_ammo]")
	button.add_overlay(visual_references[VREF_MUTABLE_NEUROGLOB_COUNTER])

	button.cut_overlay(visual_references[VREF_MUTABLE_APHROGLOB_COUNTER])
	var/mutable_appearance/aphroglobnumber = visual_references[VREF_MUTABLE_APHROGLOB_COUNTER]
	aphroglobnumber.maptext = MAPTEXT("<font color=magenta>[xeno_owner.aphro_ammo]")
	button.add_overlay(visual_references[VREF_MUTABLE_APHROGLOB_COUNTER])
	return ..()

// ***************************************
// *********** Gas cloud bombs
// ***************************************

/datum/action/ability/activable/xeno/bombard/get_cooldown()
	var/cooldown = cooldown_duration - ((xeno_owner.neurotoxin_ammo + xeno_owner.corrosive_ammo + xeno_owner.aphro_ammo) * BOILER_BOMBARD_COOLDOWN_REDUCTION)
	if(istype(xeno_owner.ammo, /datum/ammo/xeno/boiler_gas/fast) || istype(xeno_owner.ammo, /datum/ammo/xeno/boiler_gas/corrosive/fast) || istype(xeno_owner.ammo, /datum/ammo/xeno/boiler_gas/aphro/fast))
		cooldown *= fast_cooldown_multiplier
	return cooldown

/datum/action/ability/activable/xeno/bombard/on_selection()
	var/current_ammo = xeno_owner.corrosive_ammo + xeno_owner.neurotoxin_ammo + xeno_owner.aphro_ammo
	if(current_ammo <= 0)
		to_chat(xeno_owner, span_notice("We have nothing prepared to fire."))
		return FALSE

	xeno_owner.visible_message(span_notice("\The [xeno_owner] begins digging their claws into the ground."), \
	span_notice("We begin digging ourselves into place."), null, 5)
	if(!do_after(xeno_owner, prepare_length, FALSE, null, BUSY_ICON_HOSTILE))
		on_deselection()
		xeno_owner.selected_ability = null
		xeno_owner.update_action_button_icons()
		xeno_owner.reset_bombard_pointer()
		return FALSE

	xeno_owner.visible_message(span_notice("\The [xeno_owner] digs itself into the ground!"), \
		span_notice("We dig ourselves into place! If we move, we must wait again to fire."), null, 5)
	xeno_owner.set_bombard_pointer()
	RegisterSignal(owner, COMSIG_MOB_ATTACK_RANGED, TYPE_PROC_REF(/datum/action/ability/activable/xeno/bombard, on_ranged_attack))

/datum/action/ability/activable/xeno/bombard/can_use_ability(atom/A, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return FALSE
	if(!xeno_owner.ammo)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "globule not selected!")
		return FALSE
	var/unique_glob = TRUE
	switch(xeno_owner.ammo.type)
		if(/datum/ammo/xeno/boiler_gas/corrosive, /datum/ammo/xeno/boiler_gas/corrosive/lance, /datum/ammo/xeno/boiler_gas/corrosive/fast)
			unique_glob = FALSE
			if(xeno_owner.corrosive_ammo <= 0)
				if(!silent)
					xeno_owner.balloon_alert(xeno_owner, "no corrosive globules!")
				return FALSE
		if(/datum/ammo/xeno/boiler_gas, /datum/ammo/xeno/boiler_gas/lance, /datum/ammo/xeno/boiler_gas/fast)
			unique_glob = FALSE
			if(xeno_owner.neurotoxin_ammo <= 0)
				if(!silent)
					xeno_owner.balloon_alert(xeno_owner, "no neurotoxin globules!")
				return FALSE
		if(/datum/ammo/xeno/boiler_gas/aphro, /datum/ammo/xeno/boiler_gas/aphro/lance, /datum/ammo/xeno/boiler_gas/aphro/fast)
			unique_glob = FALSE
			if(xeno_owner.aphro_ammo <= 0)
				if(!silent)
					xeno_owner.balloon_alert(xeno_owner, "no aphrotoxin globules!")
				return FALSE
	var/total_globs = xeno_owner.corrosive_ammo + xeno_owner.neurotoxin_ammo + xeno_owner.aphro_ammo
	if(unique_glob && special_glob_required > total_globs)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "not enough globules!")
		return FALSE

	var/turf/T = get_turf(A)
	var/turf/S = get_turf(owner)
	if(!isturf(T) || !(T.z in SSmapping.get_connected_levels(S.z)))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "invalid target!")
		return FALSE

/datum/action/ability/activable/xeno/bombard/use_ability(atom/A)
	var/turf/target = get_turf(A)

	if(!istype(target))
		return

	to_chat(xeno_owner, span_xenonotice("We begin building up pressure."))

	if(!do_after(xeno_owner, fire_length, IGNORE_HELD_ITEM, target, BUSY_ICON_DANGER))
		to_chat(xeno_owner, span_warning("We decide not to launch."))
		return fail_activate()

	if(!can_use_ability(target, FALSE, ABILITY_IGNORE_PLASMA))
		return fail_activate()

	xeno_owner.visible_message(span_xenowarning("\The [xeno_owner] launches a huge glob of gas hurling into the distance!"), \
	span_xenowarning("We launch a huge glob of gas hurling into the distance!"), null, 5)

	var/atom/movable/projectile/P = new /atom/movable/projectile(xeno_owner.loc)
	P.generate_bullet(xeno_owner.ammo)
	P.proj_max_range += bonus_max_range
	P.fire_at(target, xeno_owner, xeno_owner, xeno_owner.ammo.max_range + bonus_max_range, xeno_owner.ammo.shell_speed)
	playsound(xeno_owner, 'sound/effects/blobattack.ogg', 25, 1, MEDIUM_SOUND_RANGE)

	var/unique_glob = TRUE
	switch(xeno_owner.ammo.type)
		if(/datum/ammo/xeno/boiler_gas/corrosive, /datum/ammo/xeno/boiler_gas/corrosive/lance, /datum/ammo/xeno/boiler_gas/corrosive/fast)
			unique_glob = FALSE
			GLOB.round_statistics.boiler_acid_smokes++
			SSblackbox.record_feedback("tally", "round_statistics", 1, "boiler_acid_smokes")
			xeno_owner.corrosive_ammo--
		if(/datum/ammo/xeno/boiler_gas, /datum/ammo/xeno/boiler_gas/lance, /datum/ammo/xeno/boiler_gas/fast)
			unique_glob = FALSE
			GLOB.round_statistics.boiler_neuro_smokes++
			SSblackbox.record_feedback("tally", "round_statistics", 1, "boiler_neuro_smokes")
			xeno_owner.neurotoxin_ammo--
		if(/datum/ammo/xeno/boiler_gas/aphro, /datum/ammo/xeno/boiler_gas/aphro/lance, /datum/ammo/xeno/boiler_gas/aphro/fast)
			unique_glob = FALSE
			GLOB.round_statistics.boiler_aphro_smokes++
			SSblackbox.record_feedback("tally", "round_statistics", 1, "boiler_aphro_smokes")
			xeno_owner.aphro_ammo--
	if(unique_glob)
		var/remaining_globs_to_remove = special_glob_required
		while(remaining_globs_to_remove > 0)
			remaining_globs_to_remove--
			if(xeno_owner.neurotoxin_ammo > xeno_owner.corrosive_ammo)
				if(xeno_owner.aphro_ammo > xeno_owner.neurotoxin_ammo)
					xeno_owner.aphro_ammo--
					continue
				xeno_owner.neurotoxin_ammo--
				continue
			if(xeno_owner.aphro_ammo > xeno_owner.corrosive_ammo)
				xeno_owner.aphro_ammo--
				continue
			xeno_owner.corrosive_ammo--
	owner.record_war_crime()

	xeno_owner.update_ammo_glow()
	update_button_icon()
	add_cooldown()

/datum/action/ability/activable/xeno/acid_shroud/use_ability(atom/A)
	var/datum/effect_system/smoke_spread/emitted_gas //The gas that will emit when the ability activates, can be either acid or neuro.

	if(istype(xeno_owner.ammo, /datum/ammo/xeno/boiler_gas/corrosive))
		emitted_gas = new /datum/effect_system/smoke_spread/xeno/acid/opaque(xeno_owner)
	else if(istype(xeno_owner.ammo, /datum/ammo/xeno/boiler_gas/aphro))
		emitted_gas = new /datum/effect_system/smoke_spread/xeno/aphrotoxin/opaque(xeno_owner)
	else
		emitted_gas = new /datum/effect_system/smoke_spread/xeno/neuro(xeno_owner)

	emitted_gas.set_up(2, get_turf(xeno_owner))
	emitted_gas.start()
	succeed_activate()
	add_cooldown()
	var/datum/action/ability/activable/xeno/bombard/bombard_action = xeno_owner.actions_by_path[/datum/action/ability/activable/xeno/bombard]
	if(bombard_action)
		if(bombard_action.cooldown_timer) //You need to clear a cooldown to add another, so that is done here.
			deltimer(bombard_action.cooldown_timer)
			bombard_action.cooldown_timer = null
			bombard_action.countdown.stop()
		bombard_action.add_cooldown(bombard_action.get_cooldown() + 8.5 SECONDS) // The cooldown of Bombard that is added when this ability is used.

// ***************************************
// *********** Steam Rush
// ***************************************

/datum/mutation_upgrade/shell/staggered_panic/on_staggered(datum/source, amount, ignore_canstun)
	if(!can_be_activated || xenomorph_owner.stat != CONSCIOUS)
		return
	if(globs > (xenomorph_owner.corrosive_ammo + xenomorph_owner.neurotoxin_ammo + xenomorph_owner.aphro_ammo))
		return
	var/turf/current_turf = get_turf(xenomorph_owner)
	for(var/turf/acid_tile AS in RANGE_TURFS(acid_radius, current_turf))
		if(!line_of_sight(current_turf, acid_tile))
			continue
		xenomorph_spray(acid_tile, 6 SECONDS, 16, xenomorph_owner, TRUE, TRUE)
	can_be_activated = FALSE
	xenomorph_owner.emote("hiss")

/datum/mutation_upgrade/veil/acid_trail/on_movement(datum/source, atom/old_loc, movement_dir, forced, list/old_locs)
	if(xenomorph_owner.stat != CONSCIOUS)
		return
	if(globs_threshold > (xenomorph_owner.corrosive_ammo + xenomorph_owner.neurotoxin_ammo + xenomorph_owner.aphro_ammo))
		return
	xenomorph_spray(get_turf(xenomorph_owner), 2 SECONDS, 16)

