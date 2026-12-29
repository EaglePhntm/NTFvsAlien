/**
 * # Exosuit shovel
 *
 * A bucket the size of a wheelbarrow. Its hardpoint button picks what it does:
 * - Scoop: takes MECH_SHOVEL_LOAD dirt or snow in one go, enough to fill 25 sandbags (five barricades'
 *   worth), then tips it out on the next click: onto the ground, into a trench, or into empty sandbags.
 *   Snow only comes as deep as it lies, so a scoop of it also skims the tiles around the one clicked.
 * - Trench: digs a trench tile, much faster than by hand.
 * - Ramp: cuts a trench tile down into a ramp.
 * Anyone can fill empty sandbags out of a loaded shovel by using them on the exosuit.
 */
#define SHOVEL_SCOOP "scoop"
#define SHOVEL_TRENCH "trench"
#define SHOVEL_RAMP "ramp"

/obj/item/mecha_parts/mecha_equipment/mech_shovel
	name = "exosuit shovel"
	desc = "An entrenching bucket for exosuit hands. Takes up enough dirt for twenty-five sandbags at once, and digs trenches quickly."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment_extra.dmi'
	icon_state = "mech_shovel"
	mech_overlay_icon = 'ntf_modular/icons/mecha/modular/mech_equipment_overlays_extra.dmi'
	mech_overlay_state = "mech_shovel"
	range = MECHA_MELEE
	equip_cooldown = 1 SECONDS
	energy_drain = POWER_USAGE_LOW
	required_software = MECH_SOFTWARE_UTILITY
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	/// SHOVEL_SCOOP, SHOVEL_TRENCH or SHOVEL_RAMP.
	var/mode = SHOVEL_SCOOP
	/// What's in the bucket.
	var/dirt_amt = 0
	var/dirt_type = DIRT_TYPE_GROUND
	var/scoop_time = 1 SECONDS
	var/trench_time = 2 SECONDS

/obj/item/mecha_parts/mecha_equipment/mech_shovel/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mech_shovel/Destroy()
	drop_dirt(get_turf(chassis) || get_turf(src), dirt_amt, dirt_type)
	dirt_amt = 0
	return ..()

/obj/item/mecha_parts/mecha_equipment/mech_shovel/examine(mob/user)
	. = ..()
	if(dirt_amt)
		. += span_notice("Its bucket holds [dirt_amt] of [MECH_SHOVEL_LOAD] layers of [get_load_name()]. Use empty sandbags on it to fill them.")

/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/get_load_name()
	return dirt_type == DIRT_TYPE_SNOW ? "snow" : "dirt"

/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/set_load(amount, new_type)
	dirt_amt = amount
	if(amount && new_type)
		dirt_type = new_type
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && !QDELING(mech))
		mech.update_hud()

/obj/item/mecha_parts/mecha_equipment/mech_shovel/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	var/worked = FALSE
	switch(mode)
		if(SHOVEL_SCOOP)
			worked = dirt_amt ? tip_out(target, source) : scoop(target, source)
		if(SHOVEL_TRENCH)
			worked = dig(get_turf(target), source)
		if(SHOVEL_RAMP)
			worked = cut_ramp(get_turf(target), source)
	return worked && ..()

/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/refuse(mob/user, why)
	to_chat(user, "[icon2html(src, user)][span_warning(why)]")
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/dig_sound()
	playsound(chassis, 'sound/effects/thud.ogg', 60, TRUE)

/// Fills the bucket from a pile or the ground.
/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/scoop(atom/target, mob/user)
	var/turf/target_turf = get_turf(target)
	var/turf/open/floor/plating/ground/trench/trench = target_turf
	var/obj/item/stack/pile = (locate(/obj/item/stack/dirt) in target_turf) || (locate(/obj/item/stack/snow) in target_turf)
	var/ground = target_turf.get_dirt_type()
	if(!pile && !ground && !(istype(trench) && trench.fill))
		return refuse(user, "There's nothing to dig up there.")
	if(!pile && ground == DIRT_TYPE_SNOW && !get_snow_around(target_turf))
		return refuse(user, "There's no snow left there.")
	dig_sound()
	if(!do_after_mecha(target_turf, user, scoop_time) || dirt_amt)
		return FALSE
	if(!QDELETED(pile) && pile.loc == target_turf)
		var/obj/item/stack/dirt/dirt_pile = pile
		var/pile_type = istype(dirt_pile) ? dirt_pile.dirt_type : DIRT_TYPE_SNOW
		var/taken = min(pile.get_amount(), MECH_SHOVEL_LOAD)
		pile.use(taken)
		set_load(taken, pile_type)
	else if(istype(trench) && trench.fill)
		set_load(trench.fill, trench.dirt_type)
		trench.fill = 0
		trench.update_appearance(UPDATE_OVERLAYS)
	else if(ground == DIRT_TYPE_SNOW)
		set_load(take_snow(target_turf), DIRT_TYPE_SNOW)
	else
		set_load(MECH_SHOVEL_LOAD, ground)
	chassis.visible_message(span_notice("[chassis] scoops up a bucketful of [get_load_name()]."))
	if(dirt_amt < MECH_SHOVEL_LOAD)
		to_chat(user, "[icon2html(src, user)][span_notice("There was only enough for [dirt_amt] sandbag\s.")]")
	return TRUE

/// Snow tiles a scoop at `target` reaches: the tile itself, then the ones round it next to the exosuit.
/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/get_snow_tiles(turf/target)
	. = list()
	for(var/turf/open/floor/plating/ground/snow/snow in list(target) + (RANGE_TURFS(1, target) - target))
		if(snow.slayer && (snow == target || chassis.Adjacent(snow)))
			. += snow

/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/get_snow_around(turf/target)
	. = 0
	for(var/turf/open/floor/plating/ground/snow/snow as anything in get_snow_tiles(target))
		. += snow.slayer * 5

/// Skims up to a bucketful of snow, a layer at a time. Returns how much came up.
/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/take_snow(turf/target)
	. = 0
	for(var/turf/open/floor/plating/ground/snow/snow as anything in get_snow_tiles(target))
		var/layers = min(snow.slayer, round((MECH_SHOVEL_LOAD - .) / 5))
		if(layers <= 0)
			break
		snow.slayer -= layers
		. += layers * 5
		snow.update_appearance()
		snow.update_sides()

/// Empties the bucket: into empty sandbags, a trench, or onto the ground.
/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/tip_out(atom/target, mob/user)
	var/turf/target_turf = get_turf(target)
	if(!isopenturf(target_turf))
		return refuse(user, "There's nowhere to tip it out there.")
	var/obj/item/stack/sandbags_empty/bags = istype(target, /obj/item/stack/sandbags_empty) ? target : locate(/obj/item/stack/sandbags_empty) in target_turf
	if(bags)
		var/filled = bags.fill_bags(dirt_amt, null, target_turf)
		set_load(dirt_amt - filled)
		chassis.visible_message(span_notice("[chassis] fills [filled] sandbag\s."))
		return TRUE
	var/turf/open/floor/plating/ground/trench/trench = target_turf
	if(istype(trench) && dirt_type != DIRT_TYPE_SNOW)
		var/used = trench.fill_in(dirt_amt, user)
		if(!used)
			return FALSE
		set_load(dirt_amt - used)
		return TRUE
	playsound(chassis, SFX_RUSTLE, 50, TRUE)
	drop_dirt(target_turf, dirt_amt, dirt_type)
	chassis.visible_message(span_notice("[chassis] tips out a heap of [get_load_name()]."))
	set_load(0)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/dig(turf/open/target, mob/user)
	var/problem = istype(target, /turf/open/floor/plating/ground/trench) ? "That's already a trench." : target.get_trench_problem()
	if(problem)
		return refuse(user, problem)
	chassis.visible_message(span_notice("[chassis] starts digging a trench."))
	dig_sound()
	if(!do_after_mecha(target, user, trench_time) || !istype(target) || target.get_trench_problem())
		return FALSE
	dig_sound()
	return !!target.dig_trench(get_spoil_turf(target, chassis))

/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/cut_ramp(turf/target, mob/user)
	var/turf/open/floor/plating/ground/trench/trench = target
	if(!istype(trench))
		return refuse(user, "Dig a trench there first.")
	if(trench.is_ramp)
		return refuse(user, "That's already a ramp.")
	dig_sound()
	if(!do_after_mecha(target, user, trench_time) || !istype(trench))
		return FALSE
	return trench.make_ramp()

/// Fills someone's sandbags out of the bucket.
/obj/item/mecha_parts/mecha_equipment/mech_shovel/proc/fill_sandbags(obj/item/stack/sandbags_empty/bags, mob/user)
	if(!dirt_amt)
		return FALSE
	var/filled = bags.fill_bags(dirt_amt, user)
	set_load(dirt_amt - filled)
	to_chat(user, span_notice("You fill [filled] sandbag\s from [src]."))
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_shovel/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sandbags_empty) && fill_sandbags(I, user))
		return TRUE
	return ..()

/obj/vehicle/sealed/mecha/modular/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/stack/sandbags_empty))
		for(var/obj/item/mecha_parts/mecha_equipment/mech_shovel/shovel in flat_equipment)
			if(shovel.fill_sandbags(W, user))
				return
	return ..()

/obj/item/mecha_parts/mecha_equipment/mech_shovel/get_hud_status_value()
	return dirt_amt ? dirt_amt / MECH_SHOVEL_LOAD : null

/obj/item/mecha_parts/mecha_equipment/mech_shovel/get_hud_state_text()
	return uppertext(mode)

/obj/item/mecha_parts/mecha_equipment/mech_shovel/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_shovel/get_hud_control_label()
	return "mode"

/obj/item/mecha_parts/mecha_equipment/mech_shovel/hud_toggle(mob/user)
	var/picked = modular_mech_pick(user, chassis, list("scoop" = SHOVEL_SCOOP, "trench" = SHOVEL_TRENCH, "ramp" = SHOVEL_RAMP))
	if(!picked || !chassis || !(user in chassis.occupants))
		return
	mode = picked
	chassis.balloon_alert(user, "shovel: [mode]")
	set_load(dirt_amt)

#undef SHOVEL_SCOOP
#undef SHOVEL_TRENCH
#undef SHOVEL_RAMP
