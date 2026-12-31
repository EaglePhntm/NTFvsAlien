/**
 * # Metal resin projector
 *
 * Sprays globs of liquid metal ("metal resin", nothing to do with the xenomorph kind) that set into
 * a barricade or a wall, up to MECH_RESIN_RANGE tiles away. It melts down metal and plasteel sheets,
 * fed in by hand: click the exosuit with them. Quick, but everything it makes costs more sheets than
 * building it by hand, and armour plating more still.
 *
 * Click its hardpoint button to pick what to build, the upgrade, or to empty the tank. With an upgrade
 * picked, solid barricades are built with it, and shooting a standing one fits it. A wall comes in two
 * coats: the first sets into a girder, the second plates it. Shooting an existing girder
 * plates that. Any hit on a glob before it has set breaks it up into the sheets it was made of.
 */

/// A thing the projector can make.
/datum/mech_resin_design
	/// Shown in the menu and on the HUD.
	var/name = "barricade"
	var/hud_name = "CADE"
	var/build_type = /obj/structure/barricade/solid
	/// Sheets it takes.
	var/metal = 0
	var/plasteel = 0
	/// Time for a coat to set.
	var/set_time = 1.5 SECONDS
	/// Time before the next shot.
	var/recharge = 2 SECONDS
	/// TRUE for walls, which come in two coats and fill the tile.
	var/is_wall = FALSE
	/// Its picture in the menu: the thing itself if null. Drawn at three quarters size, and moved up
	/// menu_y pixels to sit in the middle of its button.
	var/menu_icon
	var/menu_icon_state
	var/menu_y = 0

/datum/mech_resin_design/proc/get_menu_image()
	var/obj/thing = build_type
	var/image/picture = image(menu_icon || initial(thing.icon), icon_state = menu_icon_state || initial(thing.icon_state), dir = SOUTH)
	picture.transform = matrix() * 0.75
	picture.pixel_y = menu_y
	return picture

/// The menu picture for a CADE_TYPE_* upgrade, or for having none.
/proc/get_resin_upgrade_image(plating)
	var/image/picture
	switch(plating)
		if(CADE_TYPE_BOMB)
			picture = image('icons/obj/structures/barricades/upgrades.dmi', icon_state = "explosive_obj")
			picture.pixel_x = -1
			picture.pixel_y = 4
		if(CADE_TYPE_MELEE)
			picture = image('icons/obj/structures/barricades/upgrades.dmi', icon_state = "brute_obj")
			picture.pixel_y = 3
		if(CADE_TYPE_ACID)
			picture = image('icons/obj/structures/barricades/upgrades.dmi', icon_state = "burn_obj")
			picture.pixel_y = 2
		else
			picture = image('icons/obj/structures/barricades/misc.dmi', icon_state = "plus")
	return picture

/datum/mech_resin_design/metal_barricade
	name = "metal barricade"
	menu_y = 4
	metal = 6

/datum/mech_resin_design/folding_barricade
	name = "folding barricade"
	menu_y = 5
	hud_name = "FOLD"
	build_type = /obj/structure/barricade/folding/metal
	metal = 8
	set_time = 4 SECONDS

/datum/mech_resin_design/plasteel_barricade
	name = "plasteel barricade"
	menu_y = 3
	hud_name = "P-CADE"
	build_type = /obj/structure/barricade/solid/plasteel
	plasteel = 5
	set_time = 2.5 SECONDS
	recharge = 3 SECONDS

/datum/mech_resin_design/plasteel_folding_barricade
	name = "folding plasteel barricade"
	menu_y = 1
	hud_name = "P-FOLD"
	build_type = /obj/structure/barricade/folding
	plasteel = 7
	set_time = 5 SECONDS
	recharge = 3 SECONDS

/datum/mech_resin_design/wall
	name = "wall"
	menu_icon = 'icons/turf/walls/regular_wall.dmi'
	menu_icon_state = "metal-0"
	hud_name = "WALL"
	build_type = GIRDER_REINF_METAL
	metal = 8
	set_time = 4 SECONDS
	recharge = 6 SECONDS
	is_wall = TRUE

/// "6 metal", "4 metal and 5 plasteel".
/proc/get_resin_cost_text(metal, plasteel)
	var/list/costs = list()
	if(metal)
		costs += "[metal] metal"
	if(plasteel)
		costs += "[plasteel] plasteel"
	return english_list(costs)

/obj/item/mecha_parts/mecha_equipment/resin_builder
	name = "resin builder"
	desc = "An exosuit-sized crucible and sprayer. Melts metal and plasteel sheets into a quick-setting metallic liquid, and spits it into the shape of a barricade or wall. Fast, but wasteful."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_resin"
	mech_overlay_state = "mech_resin"
	range = MECHA_MELEE | MECHA_RANGED
	energy_drain = POWER_USAGE_HIGH
	max_integrity = 100
	equip_cooldown = 2 SECONDS
	required_software = MECH_SOFTWARE_UTILITY
	/// Sheets in the tank.
	var/metal = 0
	var/plasteel = 0
	/// What it's set to build.
	var/datum/mech_resin_design/design
	/// CADE_TYPE_* plating to add, or null.
	var/plating
	/// Every design, by name.
	var/static/list/designs

/obj/item/mecha_parts/mecha_equipment/resin_builder/loaded
	metal = MECH_RESIN_MAX_METAL
	plasteel = MECH_RESIN_MAX_PLASTEEL

/obj/item/mecha_parts/mecha_equipment/resin_builder/Initialize(mapload)
	. = ..()
	if(!designs)
		designs = list()
		for(var/design_type in subtypesof(/datum/mech_resin_design))
			var/datum/mech_resin_design/new_design = new design_type
			designs[new_design.name] = new_design
	design = designs["metal barricade"]

/obj/item/mecha_parts/mecha_equipment/resin_builder/Destroy()
	design = null
	return ..()

/obj/item/mecha_parts/mecha_equipment/resin_builder/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/resin_builder/examine(mob/user)
	. = ..()
	. += span_notice("The tank holds [metal] of [MECH_RESIN_MAX_METAL] metal and [plasteel] of [MECH_RESIN_MAX_PLASTEEL] plasteel sheets. Use sheets on it to melt them down.")
	. += span_notice("It's set to build a [design.name] ([get_resin_cost_text(get_metal_cost(), design.plasteel)])[get_plating() ? " with [plating]" : ""].")
	if(plating)
		. += span_notice("Fired at a standing barricade, it fits [plating] for [MECH_RESIN_PLATING_METAL] metal.")

/// The plating this design gets, or null if it can't be plated.
/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/get_plating()
	return ispath(design.build_type, /obj/structure/barricade/solid) ? plating : null

/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/get_metal_cost()
	return design.metal + (get_plating() ? MECH_RESIN_PLATING_METAL : 0)

/*
 * Feeding it.
 */

/// Melts down as many of `sheets` as fit. Returns FALSE if none do.
/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/load_sheets(obj/item/stack/sheet/sheets, mob/user)
	var/is_plasteel = istype(sheets, /obj/item/stack/sheet/plasteel)
	if(!is_plasteel && !istype(sheets, /obj/item/stack/sheet/metal))
		return FALSE
	var/room = is_plasteel ? MECH_RESIN_MAX_PLASTEEL - plasteel : MECH_RESIN_MAX_METAL - metal
	var/amount = min(room, sheets.get_amount())
	if(amount <= 0 || !sheets.use(amount))
		return FALSE
	if(is_plasteel)
		plasteel += amount
	else
		metal += amount
	playsound(chassis || src, 'sound/items/deconstruct.ogg', 40, TRUE)
	if(user)
		to_chat(user, span_notice("You feed [amount] sheet\s into [src]. It now holds [metal] metal and [plasteel] plasteel."))
	update_mech_hud()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/resin_builder/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/metal) || istype(I, /obj/item/stack/sheet/plasteel))
		if(!load_sheets(I, user))
			to_chat(user, span_warning("[src] has no room for more of that."))
		return TRUE
	return ..()

/// Sets what's in the tank back into sheets at `where`.
/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/empty_tank(turf/where)
	if(!where || (!metal && !plasteel))
		return FALSE
	drop_resin_sheets(/obj/item/stack/sheet/metal, metal, where)
	drop_resin_sheets(/obj/item/stack/sheet/plasteel, plasteel, where)
	metal = 0
	plasteel = 0
	update_mech_hud()
	return TRUE

/// Puts `amount` sheets down at `where`, in as many stacks as it takes.
/proc/drop_resin_sheets(sheet_type, amount, turf/where)
	while(amount > 0)
		var/obj/item/stack/sheet/sheets = new sheet_type(where)
		sheets.amount = min(amount, sheets.max_amount)
		sheets.update_appearance()
		amount -= sheets.amount

/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/update_mech_hud()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && !QDELING(mech))
		mech.update_hud()

/*
 * Building.
 */

/// Why it can't build on `target`, or null if it can.
/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/get_build_problem(turf/target, build_dir)
	if(!isopenturf(target))
		return "There's something solid there already."
	var/turf/open/ground = target
	var/area/build_area = get_area(target)
	if(!ground.allow_construction || (build_area.area_flags & NO_CONSTRUCTION))
		return "Metal resin won't hold there."
	if(locate(/obj/structure/resin_glob) in target)
		return "There's a glob setting there already."
	if(design.is_wall)
		var/obj/structure/girder/girder = locate() in target
		if(girder && (!girder.anchored || girder.girder_state != GIRDER_NORMAL))
			return "That girder isn't ready for plating."
		for(var/atom/movable/thing in target)
			if(thing != girder && thing.density)
				return "[thing] is in the way."
		return null
	for(var/obj/thing in target)
		if(thing.density && !(thing.atom_flags & ON_BORDER))
			return "[thing] is in the way."
	if(!valid_build_direction(target, build_dir, is_fulltile = FALSE))
		return "There's something along that side already."
	return null

/// Why it can't fit its plating to `barricade`, or null if it can. Same rules as doing it by hand.
/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/get_upgrade_problem(obj/structure/barricade/solid/barricade)
	if(barricade.barricade_upgrade_type)
		return "[barricade] is already upgraded with [barricade.barricade_upgrade_type]."
	if(barricade.obj_integrity < barricade.max_integrity)
		return "[barricade] has to be repaired before it can be upgraded."
	if(locate(/obj/structure/resin_glob) in barricade.loc)
		return "There's a glob setting there already."
	return null

/// TRUE if a glob can fly from the exosuit to `target`.
/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/has_clear_shot(turf/target)
	var/turf/here = get_turf(chassis)
	for(var/turf/step_turf as anything in get_line(here, target))
		if(step_turf == here || step_turf == target)
			continue
		if(step_turf.density)
			return FALSE
		for(var/obj/thing in step_turf)
			if(thing.density && !(thing.atom_flags & ON_BORDER) && !(thing.allow_pass_flags & (PASS_LOW_STRUCTURE|PASS_THROW)))
				return FALSE
	return TRUE

/obj/item/mecha_parts/mecha_equipment/resin_builder/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	var/turf/target_turf = get_turf(target)
	if(!target_turf || get_dist(chassis, target_turf) > MECH_RESIN_RANGE)
		to_chat(source, "[icon2html(src, source)][span_warning("Too far: the resin reaches [MECH_RESIN_RANGE] tiles.")]")
		return FALSE
	// With an upgrade picked, shooting a barricade upgrades it, whatever it's set to build.
	if(plating && istype(target, /obj/structure/barricade/solid))
		if(!fire_upgrade(source, target))
			return FALSE
		return ..()
	// Faces away from the exosuit.
	var/build_dir = get_cardinal_dir(chassis, target_turf) || chassis.dir
	var/problem = get_build_problem(target_turf, build_dir)
	if(!problem && !has_clear_shot(target_turf))
		problem = "There's no clear shot at that."
	if(problem)
		to_chat(source, "[icon2html(src, source)][span_warning("[problem]")]")
		return FALSE
	// Plating a girder that's already standing takes one coat, and half the metal.
	var/coats = design.is_wall && !(locate(/obj/structure/girder) in target_turf) ? 2 : 1
	var/metal_cost = get_metal_cost()
	if(design.is_wall && coats == 1)
		metal_cost = round(metal_cost / 2)
	if(metal < metal_cost || plasteel < design.plasteel)
		to_chat(source, "[icon2html(src, source)][span_warning("Not enough in the tank: a [design.name] takes [get_resin_cost_text(metal_cost, design.plasteel)].")]")
		return FALSE
	metal -= metal_cost
	plasteel -= design.plasteel
	equip_cooldown = design.recharge
	playsound(chassis, 'sound/effects/spray3.ogg', 60, TRUE)
	chassis.visible_message(span_notice("[chassis] spits a glob of liquid metal."))
	var/obj/effect/resin_shot/shot = new(get_turf(chassis))
	shot.fly_to(target_turf, new /obj/structure/resin_glob(null, design, get_plating(), build_dir, coats, source, null, metal_cost, design.plasteel))
	log_message("Fired a [design.name] at [AREACOORD(target_turf)].", LOG_MECHA)
	update_mech_hud()
	return ..()

/// Spits plating at a standing barricade. Returns TRUE if it did.
/obj/item/mecha_parts/mecha_equipment/resin_builder/proc/fire_upgrade(mob/source, obj/structure/barricade/solid/barricade)
	var/turf/target_turf = get_turf(barricade)
	var/problem = get_upgrade_problem(barricade)
	if(!problem && !has_clear_shot(target_turf))
		problem = "There's no clear shot at that."
	if(!problem && metal < MECH_RESIN_PLATING_METAL)
		problem = "Not enough in the tank: an upgrade takes [MECH_RESIN_PLATING_METAL] metal."
	if(problem)
		to_chat(source, "[icon2html(src, source)][span_warning("[problem]")]")
		return FALSE
	metal -= MECH_RESIN_PLATING_METAL
	equip_cooldown = initial(equip_cooldown)
	playsound(chassis, 'sound/effects/spray3.ogg', 60, TRUE)
	chassis.visible_message(span_notice("[chassis] spits a glob of liquid metal at [barricade]."))
	var/obj/effect/resin_shot/shot = new(get_turf(chassis))
	shot.fly_to(target_turf, new /obj/structure/resin_glob(null, design, plating, barricade.dir, 1, source, barricade, MECH_RESIN_PLATING_METAL))
	log_message("Fired [plating] at [barricade] at [AREACOORD(target_turf)].", LOG_MECHA)
	update_mech_hud()
	return TRUE

/// A glob in the air. Purely for show: whether it can get there is checked before it's fired.
/obj/effect/resin_shot
	name = "glob of liquid metal"
	icon = 'icons/effects/effects.dmi'
	icon_state = "metalfoam"
	layer = ABOVE_ALL_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	/// What it becomes on landing.
	var/obj/structure/resin_glob/cargo

/obj/effect/resin_shot/Destroy()
	QDEL_NULL(cargo)
	return ..()

/obj/effect/resin_shot/proc/fly_to(turf/target, obj/structure/resin_glob/glob)
	cargo = glob
	var/flight_time = max(get_dist(src, target), 1) * (0.1 SECONDS)
	transform = matrix() * 0.4
	animate(src, pixel_w = (target.x - x) * world.icon_size, pixel_z = (target.y - y) * world.icon_size, transform = matrix() * 0.7, time = flight_time)
	addtimer(CALLBACK(src, PROC_REF(land), target), flight_time)

/obj/effect/resin_shot/proc/land(turf/target)
	var/obj/structure/resin_glob/glob = cargo
	cargo = null
	if(glob)
		glob.forceMove(target)
		glob.start_setting()
	qdel(src)

/**
 * A glob of metal resin setting where it landed. It foams up and hardens into what it's meant to be,
 * unless it's broken up first.
 */
/obj/structure/resin_glob
	name = "setting metal resin"
	desc = "A foaming mass of liquid metal, hardening as you watch."
	icon = 'icons/effects/effects.dmi'
	icon_state = "metalfoam"
	density = FALSE
	anchored = TRUE
	layer = ABOVE_OBJ_LAYER
	max_integrity = 1
	resistance_flags = XENO_DAMAGEABLE
	var/datum/mech_resin_design/design
	var/plating
	var/build_dir = NORTH
	/// Coats still to set, this one included.
	var/coats = 1
	/// Who built it, for their round statistics.
	var/mob/living/builder
	/// Weakref to the standing barricade it's plating, if it isn't building something new.
	var/datum/weakref/upgrading
	var/set_time
	/// Sheets in it, dropped if it doesn't get to set.
	var/metal = 0
	var/plasteel = 0

/obj/structure/resin_glob/Initialize(mapload, datum/mech_resin_design/new_design, new_plating, new_dir, new_coats, mob/living/new_builder, obj/structure/barricade/solid/to_upgrade, new_metal = 0, new_plasteel = 0)
	. = ..()
	if(!new_design)
		return INITIALIZE_HINT_QDEL
	design = new_design
	plating = new_plating
	build_dir = new_dir
	coats = new_coats
	set_time = design.set_time
	metal = new_metal
	plasteel = new_plasteel
	if(to_upgrade)
		upgrading = WEAKREF(to_upgrade)
		set_time = MECH_RESIN_UPGRADE_TIME
	if(new_builder)
		builder = new_builder
		RegisterSignal(builder, COMSIG_QDELETING, PROC_REF(forget_builder))

/obj/structure/resin_glob/Destroy()
	design = null
	builder = null
	return ..()

// It doesn't block the way, but shots still hit it, and anything that does breaks it up.
/obj/structure/resin_glob/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	return proj.shot_from != src

/obj/structure/resin_glob/bullet_act(atom/movable/projectile/proj)
	. = ..()
	if(!QDELETED(src))
		take_damage(max_integrity, BRUTE)

// Most structures shrug off fire and weaker blasts. This doesn't.
/obj/structure/resin_glob/fire_act(burn_level)
	if(burn_level && !QDELETED(src))
		deconstruct(FALSE)

/obj/structure/resin_glob/ex_act(severity)
	if(!QDELETED(src))
		deconstruct(FALSE)

/obj/structure/resin_glob/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	drop_contents()
	return ..()

/obj/structure/resin_glob/proc/drop_contents()
	if(!isturf(loc))
		return
	drop_resin_sheets(/obj/item/stack/sheet/metal, metal, loc)
	drop_resin_sheets(/obj/item/stack/sheet/plasteel, plasteel, loc)
	metal = 0
	plasteel = 0

/// Falls apart by itself, with nowhere to set.
/obj/structure/resin_glob/proc/crumble()
	drop_contents()
	qdel(src)

/obj/structure/resin_glob/proc/forget_builder()
	SIGNAL_HANDLER
	builder = null

/obj/structure/resin_glob/examine(mob/user)
	. = ..()
	. += span_notice("It's [upgrading ? "plating a barricade with [plating]" : "taking the shape of a [design.name]"]. Any hit will break it up before it sets.")

/// Foams up from a splat, for as long as the coat takes to set.
/obj/structure/resin_glob/proc/start_setting()
	playsound(src, 'sound/effects/bubbles2.ogg', 40, TRUE)
	transform = matrix() * 0.5
	alpha = 160
	animate(src, transform = matrix() * 1.1, alpha = 255, time = set_time * 0.6, easing = SINE_EASING|EASE_OUT)
	animate(transform = matrix(), color = "#8f979e", time = set_time * 0.4)
	addtimer(CALLBACK(src, PROC_REF(set_solid)), set_time)

/obj/structure/resin_glob/proc/set_solid()
	var/turf/open/here = loc
	if(!istype(here))
		crumble()
		return
	if(upgrading)
		var/obj/structure/barricade/solid/plated = upgrading.resolve()
		if(plated?.loc == here && plated.apply_plating(plating))
			glow(plated)
			qdel(src)
			return
		visible_message(span_warning("[src] has nothing to stick to, and crumbles away."))
		crumble()
		return
	if(design.is_wall)
		set_wall_coat(here)
		return
	// Something was put there while it was setting.
	if(!valid_build_direction(here, build_dir, is_fulltile = FALSE))
		visible_message(span_warning("[src] has nowhere to set, and crumbles away."))
		crumble()
		return
	var/obj/structure/barricade/barricade = new design.build_type(here, builder)
	barricade.setDir(build_dir)
	if(plating && istype(barricade, /obj/structure/barricade/solid))
		var/obj/structure/barricade/solid/solid_barricade = barricade
		solid_barricade.apply_plating(plating)
	barricade.update_appearance()
	harden(barricade)
	qdel(src)

/obj/structure/resin_glob/proc/set_wall_coat(turf/open/here)
	var/obj/structure/girder/girder = locate() in here
	for(var/atom/movable/thing in here)
		if(thing.density && thing != girder)
			visible_message(span_warning("[src] can't close around [thing], and crumbles away."))
			crumble()
			return
	if(!girder)
		girder = new(here)
		harden(girder)
		coats--
		metal -= round(metal / 2)
		if(coats > 0)
			start_setting()
			return
		qdel(src)
		return
	if(girder.anchored && girder.girder_state == GIRDER_NORMAL)
		girder.reinforcement = design.build_type
		builder?.record_structures_built()
		playsound(here, 'sound/items/welder.ogg', 40, TRUE)
		qdel(src)
		girder.build_wall()
		return
	crumble()

/// A fresh casting: bright and hot, cooling to its own colour.
/obj/structure/resin_glob/proc/harden(obj/structure/made)
	builder?.record_structures_built()
	glow(made)

/obj/structure/resin_glob/proc/glow(obj/structure/made)
	playsound(made, 'sound/items/welder.ogg', 30, TRUE)
	var/own_colour = made.color
	made.color = "#ffd9a8"
	animate(made, color = own_colour || "#ffffff", time = 1 SECONDS, flags = ANIMATION_PARALLEL)

/// Fits armour plating without the sheets or the work. Same ratings as attempt_barricade_upgrade().
/obj/structure/barricade/solid/proc/apply_plating(plating)
	if(barricade_upgrade_type)
		return FALSE
	switch(plating)
		if(CADE_TYPE_BOMB)
			soft_armor = soft_armor.modifyRating(BOMB = 80)
		if(CADE_TYPE_MELEE)
			soft_armor = soft_armor.modifyRating(MELEE = 30, BULLET = 50, LASER = 50, ENERGY = 50)
		if(CADE_TYPE_ACID)
			soft_armor = soft_armor.modifyRating(ACID = 35)
			resistance_flags |= UNACIDABLE
		else
			return FALSE
	barricade_upgrade_type = plating
	update_appearance(UPDATE_ICON)
	return TRUE

/*
 * HUD.
 */

/obj/item/mecha_parts/mecha_equipment/resin_builder/get_hud_status_value()
	return (metal + plasteel) / (MECH_RESIN_MAX_METAL + MECH_RESIN_MAX_PLASTEEL)

/obj/item/mecha_parts/mecha_equipment/resin_builder/get_hud_state_text()
	return get_plating() ? "[design.hud_name]+" : design.hud_name

/obj/item/mecha_parts/mecha_equipment/resin_builder/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/resin_builder/get_hud_control_label()
	return "build"

/obj/item/mecha_parts/mecha_equipment/resin_builder/hud_toggle(mob/user)
	var/list/choices = list()
	var/list/icons = list()
	for(var/design_name in designs)
		var/datum/mech_resin_design/option = designs[design_name]
		choices[design_name] = design_name
		icons[design_name] = option.get_menu_image()
	var/upgrade_label = "upgrade: [plating || "none"]"
	choices[upgrade_label] = "plating"
	icons[upgrade_label] = get_resin_upgrade_image(plating)
	if(metal || plasteel)
		choices["empty tank"] = "empty"
		icons["empty tank"] = image('icons/mob/radial.dmi', icon_state = "radial_eject")
	var/picked = modular_mech_pick(user, chassis, choices, icons, 42)
	if(!picked || !chassis || !(user in chassis.occupants))
		return
	switch(picked)
		if("plating")
			choices = list("no upgrade" = "none", "blast ([CADE_TYPE_BOMB])" = CADE_TYPE_BOMB, "bullets and claws ([CADE_TYPE_MELEE])" = CADE_TYPE_MELEE, "acid ([CADE_TYPE_ACID])" = CADE_TYPE_ACID)
			icons = list()
			for(var/label in choices)
				icons[label] = get_resin_upgrade_image(choices[label])
			icons["no upgrade"] = image('icons/mob/radial.dmi', icon_state = "cable_invalid")
			picked = modular_mech_pick(user, chassis, choices, icons)
			if(!picked || !chassis || !(user in chassis.occupants))
				return
			plating = picked == "none" ? null : picked
			update_mech_hud()
			to_chat(user, "[icon2html(src, user)][span_notice(plating ? "Upgrade set to [plating]. Solid barricades are built with it, and firing at a standing one fits it for [MECH_RESIN_PLATING_METAL] metal." : "Upgrades off.")]")
			return
		if("empty")
			if(empty_tank(get_turf(chassis)))
				chassis.visible_message(span_notice("[chassis]'s [name] casts its tank back into sheets."))
			return
		else
			design = designs[picked]
	to_chat(user, "[icon2html(src, user)][span_notice("Set to [design.name][get_plating() ? " with [plating]" : ""]: [get_resin_cost_text(get_metal_cost(), design.plasteel)]. The tank holds [metal] metal and [plasteel] plasteel.")]")
	update_mech_hud()

/// Feeds sheets to a mounted projector with room for them. Returns TRUE if any went in.
/obj/vehicle/sealed/mecha/modular/proc/load_resin_builder(obj/item/stack/sheet/sheets, mob/user)
	for(var/obj/item/mecha_parts/mecha_equipment/resin_builder/builder in flat_equipment)
		if(builder.load_sheets(sheets, user))
			return TRUE
	return FALSE
