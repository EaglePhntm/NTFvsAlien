/**
 * Exosuit chassis (body), the chest. Sets cockpit type and shoulder/back hardpoints, and holds
 * the power cell. Its frame (mech_health) is the exosuit's integrity: only hits on the
 * chest wear it down, and when it breaks the exosuit falls apart into a wreck.
 */
/obj/item/mech_part/chassis
	part_armor = list(MELEE = 30, BULLET = 20, LASER = 15, ENERGY = 10, BOMB = 20)
	name = "exosuit chassis"
	icon_state = "loader_body"
	gender = NEUTER
	has_hardpoints = list(HARDPOINT_BACK, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	/// Frame health. Separate from the part's own damage (max_damage): wrecking the chassis part
	/// stops it working, breaking the frame wrecks the whole exosuit.
	var/mech_health = 400
	/// Frame health left when off an exosuit, or null for undamaged. 0 means broken apart: a
	/// chassis salvaged from a wreck can't be set up again.
	var/frame_integrity
	/// Percent chance a shot at the cockpit is blocked by the chassis. Below 100 the cockpit is open.
	var/pilot_coverage = 100
	/// How hard the cockpit is to punch through, as on NTF's own mechs (COCKPIT_*): a hit's
	/// penetration has to beat this much of the chassis's armour before any of it reaches a pilot.
	var/cockpit_armor = COCKPIT_TOUGHENED
	/// Percent chance a shot that gets into the cockpit (past its cover, or through a wrecked chassis)
	/// hits a pilot. The rest miss them and hit the exosuit as usual.
	var/pilot_exposure = 50
	/// Hits on the chest from behind go through this much of the chassis's armour: the frame and
	/// machinery are out in the open back there.
	var/rear_armor_multiplier = 0.75
	/// A shot from behind that reaches a pilot goes through the frame first: this share of its
	/// damage hits the exosuit and the rest the pilot.
	var/rear_frame_share = 0.5
	/// Pilots can be seen through the cockpit.
	var/transparent_cabin = FALSE
	/// Pilots are cut to the chassis's own sprite (its cockpit tub) instead of a "_pilot_mask" state:
	/// for sprites without one, whose cockpit the canopy covers when shut (the light chassis).
	var/pilot_masked_by_body = FALSE
	/// How much of the pilot shows through the visor glass of the shut canopy, 0-255, or 0 for none
	/// (for canopies whose glass is solid in the sprite: the light chassis's).
	var/visor_alpha = 0
	/// The sensors aren't drawn: the chassis's own sprite has them built in (the pod).
	var/hides_head = FALSE
	/// The sensors look out of a viewport on the front (the cubical), so only their "_overlay" sprite is drawn, over that.
	var/sensor_viewport = FALSE
	/// Pilots are drawn on the exosuit when they can be seen. Only for chassis whose sprites have
	/// a "[icon_state]_pilot_mask" state to cut the pilot to the cockpit; other sprites don't fit a pilot.
	var/show_pilot = FALSE
	/// The pilot's head and shoulders stick out of a hatch in the roof while it's open. An assoc list
	/// of "[dir]" = list(left, right): the opening's columns in the open sprite, which the pilot is
	/// cut to below the roof line. Facing away there's no entry: the raised hatch covers them instead.
	var/list/roof_hatch
	/// What to call the cockpit door in messages.
	var/hatch_descriptor = "cockpit"
	/// Which side the cockpit opens on (MECH_FLIP_*), or null for a cockpit open all round.
	/// Pilots of an exosuit toppled onto this side have a hard time getting out.
	/// MECH_HATCH_TOP can't be pinned, but lets water in whichever side the exosuit is lying on.
	var/cockpit_side = MECH_FLIP_FRONT
	/// How wide and top-heavy the chassis is, 1-3. A chassis wider than its legs' footprint is unstable.
	var/width = 2
	/// Pixel offsets for each seat. A list of seats, each an assoc list of "[dir]" = list(x, y) (dir as a number string).
	/// These are the seats that can be seen into; passenger_seats adds more.
	var/list/pilot_positions
	/// Seats further inside, on top of pilot_positions. Whoever sits there is never drawn.
	var/passenger_seats = 0
	/// Time to climb into the cockpit.
	var/climb_time = 2.5 SECONDS
	var/damage_sound = 'sound/effects/bang.ogg'
	/// Takes arm parts. Chassis with manipulators built in (the crawler) don't.
	var/allows_arms = TRUE
	/// Takes sensors.
	var/allows_sensors = TRUE
	/// Has a hatch to open and shut. Without one the cockpit is always open.
	var/has_hatch = TRUE
	/// Built-in manipulators: an arms part fitted along with the chassis that can't be taken off.
	var/integrated_arms_type
	/// Software the chassis runs itself (for chassis that take no sensors).
	var/list/integrated_software
	/// Multipliers on pilot_coverage for shots from the front, the sides and behind, or null for
	/// the same cover all round. Clamped to 0-100 after multiplying.
	var/list/coverage_multipliers
	var/obj/item/cell/cell
	/// Optional control module, for software on exosuits without sensors (or extra boards with them).
	var/obj/item/mech_software_module/software

/obj/item/mech_part/chassis/Initialize(mapload)
	. = ..()
	if(isnull(pilot_positions))
		pilot_positions = list(
			list("1" = list(8, 0), "2" = list(8, 0), "4" = list(8, 0), "8" = list(8, 0)),
		)

/obj/item/mech_part/chassis/Destroy()
	QDEL_NULL(cell)
	QDEL_NULL(software)
	return ..()

/obj/item/mech_part/chassis/prebuild()
	cell = new /obj/item/cell/high(src)

/obj/item/mech_part/chassis/update_components()
	cell = locate() in src
	software = locate() in src

/obj/item/mech_part/chassis/get_missing_parts()
	. = list()
	if(!cell)
		. += "a power cell"

/obj/item/mech_part/chassis/try_install_subpart(obj/item/thing, mob/user)
	var/existing
	if(istype(thing, /obj/item/cell))
		existing = cell
	else if(istype(thing, /obj/item/mech_software_module))
		existing = software
	else
		return FALSE
	if(existing)
		to_chat(user, span_warning("[src] already has [existing] installed."))
		return TRUE
	install_subpart(thing, user)
	return TRUE

/// Wrenching a finished chassis down on the floor sets it up as a bare exosuit.
/obj/item/mech_part/chassis/wrench_act(mob/living/user, obj/item/tool)
	if(!isturf(loc))
		return ..()
	. = TRUE
	if(frame_integrity == 0)
		to_chat(user, span_warning("[src]'s frame is broken apart. It can't be set up again."))
		return
	var/list/missing = get_missing_parts()
	if(length(missing))
		to_chat(user, span_warning("Note: [src] has no [english_list(missing)]."))
	var/turf/here = loc
	if(!can_deploy_at(here))
		to_chat(user, span_warning("There's no room to set [src] up here."))
		return
	user.visible_message(span_notice("[user] starts bolting [src] upright."), span_notice("You start bolting [src] upright."))
	if(!tool.use_tool(src, user, 3 SECONDS, volume = 50) || loc != here)
		return
	var/obj/vehicle/sealed/mecha/modular/mech = deploy_chassis(here, user.dir)
	user.visible_message(span_notice("[user] sets up [mech]."), span_notice("You set up the [mech]'s chassis, opening the bolts for adding components."))

/obj/item/mech_part/chassis/proc/can_deploy_at(turf/where)
	if(!where || where.density || (locate(/obj/vehicle) in where))
		return FALSE
	for(var/obj/thing in where)
		if(thing.density)
			return FALSE
	return TRUE

/// Turns this chassis into a bare exosuit at `where`, maintenance panel open. Returns the exosuit.
/obj/item/mech_part/chassis/proc/deploy_chassis(turf/where, facing = SOUTH)
	var/obj/vehicle/sealed/mecha/modular/mech = new(where)
	mech.install_part(src)
	mech.construction_state = MECHA_OPEN_HATCH
	mech.setDir(facing)
	mech.refresh_parts()
	return mech

/// TRUE if the cockpit is sealed (has life support and blocks most shots).
/obj/item/mech_part/chassis/proc/is_enclosed()
	return pilot_coverage >= 100 && has_hatch

/**
 * Percent chance a shot coming from `attack_dir` is stopped before it reaches the pilot, for an
 * exosuit facing `facing`.
 */
/obj/item/mech_part/chassis/proc/get_pilot_coverage(attack_dir, facing)
	if(!length(coverage_multipliers) || !attack_dir)
		return pilot_coverage
	return clamp(pilot_coverage * coverage_multipliers[get_hit_side(attack_dir, facing)], 0, 100)

/// Which side a hit coming from `attack_dir` lands on, for an exosuit facing `facing`: MECH_HIT_*.
/// Diagonals count as the front or the back. No direction counts as the front.
/obj/item/mech_part/chassis/proc/get_hit_side(attack_dir, facing)
	if(!attack_dir || !facing)
		return MECH_HIT_FRONT
	var/relative = (dir2angle(attack_dir) - dir2angle(facing) + 360) % 360
	if(relative == 0 || relative == 45 || relative == 315)
		return MECH_HIT_FRONT
	if(relative == 90 || relative == 270)
		return MECH_HIT_SIDE
	return MECH_HIT_REAR

/obj/item/mech_part/chassis/examine(mob/user)
	. = ..()
	if(frame_integrity == 0)
		. += span_warning("Its frame is broken apart: it can't be set up as an exosuit again.")
	else if(!isnull(frame_integrity) && !owner)
		. += span_notice("Its frame is [round(100 * frame_integrity / mech_health)]% intact.")

/obj/item/mech_part/chassis/get_diagnostics()
	. = ..()
	. += cell ? " - Power cell: [cell.name] ([round(cell.percent())]%)" : " - Power cell missing"
	if(software)
		for(var/program in software.installed_software)
			. += " - Software: [program]"
		if(!length(software.installed_software))
			. += " - Control module: no software installed"

/// Software from the chassis's own control module, if it has one and isn't wrecked.
/obj/item/mech_part/chassis/proc/get_software()
	if(!software || is_wrecked())
		return list()
	return software.installed_software

/obj/item/mech_part/chassis/powerloader
	cockpit_armor = COCKPIT_LIGHT
	part_armor = list(MELEE = 50, BULLET = 25, LASER = 50, ENERGY = 10, BOMB = 25)
	name = "open exosuit chassis"
	exosuit_desc_string = "an industrial rollcage"
	desc = "An industrial roll cage. Technically up to safety code. Technically."
	hatch_descriptor = "roll cage"
	show_pilot = TRUE
	pilot_coverage = 40
	max_damage = 100
	power_use = POWER_USAGE_MED
	climb_time = 0.5 SECONDS
	width = 2
	cockpit_side = null
	pilot_positions = list(
		list("1" = list(8, 8), "2" = list(8, 8), "4" = list(8, 8), "8" = list(8, 8)),
		list("1" = list(8, 16), "2" = list(8, 16), "4" = list(0, 16), "8" = list(16, 16)),
	)

/obj/item/mech_part/chassis/light
	cockpit_armor = COCKPIT_LIGHT
	part_armor = list(MELEE = 25, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 0)
	name = "light exosuit chassis"
	exosuit_desc_string = "an open and light chassis"
	desc = "Ultralight materials and clear aluminium laminates make for a bright, roomy cockpit."
	icon_state = "light_body"
	hatch_descriptor = "canopy"
	transparent_cabin = TRUE
	show_pilot = TRUE
	pilot_masked_by_body = TRUE
	visor_alpha = 140
	max_damage = 100
	power_use = POWER_USAGE_LOW
	has_hardpoints = list(HARDPOINT_BACK, HARDPOINT_LEFT_SHOULDER)
	damage_sound = 'sound/effects/Glasshit.ogg'
	climb_time = 1 SECONDS
	width = 1
	pilot_positions = list(
		list("1" = list(8, 0), "2" = list(8, 0), "4" = list(10, -2), "8" = list(6, -2)),
	)


/obj/item/mech_part/chassis/pod
	cockpit_armor = COCKPIT_REINFORCED
	part_armor = list(MELEE = 50, BULLET = 20, LASER = 25, ENERGY = 10, BOMB = 5)
	name = "spherical exosuit chassis"
	exosuit_desc_string = "a spherical chassis"
	desc = "A cheap, round cockpit pod. Nobody is sure why these keep turning up at every government facility."
	icon_state = "pod_body"
	hatch_descriptor = "hatch"
	transparent_cabin = TRUE
	show_pilot = TRUE
	hides_head = TRUE
	max_damage = 150
	power_use = POWER_USAGE_LOW
	has_hardpoints = list(HARDPOINT_BACK)
	passenger_seats = 2
	width = 1
	pilot_positions = list(
		list("1" = list(8, 3), "2" = list(8, 2), "4" = list(4, 3), "8" = list(12, 3)),
	)


/obj/item/mech_part/chassis/heavy
	cockpit_armor = COCKPIT_HEAVY
	part_armor = list(MELEE = 80, BULLET = 70, LASER = 50, ENERGY = 20, BOMB = 50)
	name = "reinforced exosuit chassis"
	exosuit_desc_string = "a heavily armoured chassis"
	desc = "A veritable juggernaut that protects its pilot in the most hostile of environments. It handles like a battlecruiser."
	icon_state = "heavy_body"
	hatch_descriptor = "hatch"
	max_damage = 300
	mech_health = 600
	power_use = POWER_USAGE_MED
	climb_time = 2 SECONDS
	has_hardpoints = list(HARDPOINT_BACK)
	passenger_seats = 1
	width = 3
	pilot_positions = list(
		list("1" = list(8, 8), "2" = list(9, 2), "4" = list(4, 8), "8" = list(12, 8)),
	)


/obj/item/mech_part/chassis/combat
	cockpit_armor = COCKPIT_ARMORED
	part_armor = list(MELEE = 75, BULLET = 50, LASER = 50, ENERGY = 15, BOMB = 25)
	name = "sealed exosuit chassis"
	exosuit_desc_string = "an armoured chassis"
	desc = "A sealed, armoured cockpit for front-line exosuits."
	icon_state = "combat_body"
	hatch_descriptor = "canopy"
	max_damage = 200
	mech_health = 500
	power_use = POWER_USAGE_MED
	climb_time = 1.5 SECONDS
	passenger_seats = 1
	width = 2
	pilot_positions = list(
		list("1" = list(8, 8), "2" = list(8, 8), "4" = list(4, 8), "8" = list(12, 8)),
	)


/*
 * Chassis with sprites from mech_parts_extra.dmi. Unpainted sprites without paint masks of their
 * own get one made from their bare metal (see get_modular_mech_mask()).
 */

/**
 * Crawler: CEV-Eris's "walker" chassis. A low, heavily armoured frame with its own pair of claws
 * built in, so it takes no arm parts, and no sensors either: the pilot sits out in the open and
 * looks around for themselves, fully covered from the front, a little from the sides and not at all
 * from behind. Its software comes from a control module fitted in the chassis itself.
 */
/obj/item/mech_part/chassis/crawler
	part_armor = list(MELEE = 90, BULLET = 75, LASER = 75, ENERGY = 15, BOMB = 50)
	name = "crawler chassis"
	desc = "A low-slung, heavily armoured walker frame with a pair of claws built in. Very sturdy, but the pilot sits in the open and is only really covered from the front."
	icon = 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'
	icon_state = "crawler_body"
	on_mech_icon = 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'
	exosuit_desc_string = "a low, armoured crawler chassis"
	hatch_descriptor = "seat"
	has_hatch = FALSE
	allows_arms = FALSE
	allows_sensors = FALSE
	show_pilot = TRUE
	integrated_arms_type = /obj/item/mech_part/arms/integrated/crawler
	has_hardpoints = list()
	pilot_coverage = 30
	// Front 120, clamped to full cover; sides 45; behind nothing.
	coverage_multipliers = list(4, 1.5, 0)
	cockpit_side = null
	max_damage = 400
	mech_health = 900
	power_use = POWER_USAGE_MED
	climb_time = 1 SECONDS
	width = 1 // Low to the ground: hard to tip.
	pilot_positions = list(
		// The pilot stands on the deck behind the handlebars, like on a quad bike: seen from behind,
		// in front of them.
		list("1" = list(8, 20), "2" = list(8, 20), "4" = list(0, 16), "8" = list(16, 16)),
	)

/obj/item/mech_part/chassis/crawler/prebuild()
	. = ..()
	// No sensors to hold software: the control module rides in the chassis.
	software = new(src)
	software.install_board(new /obj/item/mech_software_board/weapons(software))
	software.install_board(new /obj/item/mech_software_board/utility(software))

/**
 * Cubical: a boxy, sealed strongbox of a cockpit (not in CEV-Eris; sprite only). Thick walls all
 * round and a single cramped hatch: slow to get into, hard to crack.
 */
/obj/item/mech_part/chassis/cubical
	cockpit_armor = COCKPIT_ARMORED
	part_armor = list(MELEE = 85, BULLET = 70, LASER = 60, ENERGY = 15, BOMB = 40)
	name = "cubical exosuit chassis"
	desc = "A boxy, sealed cockpit built like a strongbox: thick walls on every side and one cramped hatch. Slow to climb into, hard to crack."
	icon = 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'
	icon_state = "cubical_body"
	show_pilot = TRUE
	roof_hatch = list("2" = list(20, 29), "4" = list(26, 33), "8" = list(16, 23))
	pilot_positions = list(
		list("1" = list(8, 15), "2" = list(8, 11), "4" = list(12, 12), "8" = list(4, 12)),
	)
	on_mech_icon = 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'
	exosuit_desc_string = "a boxy, sealed chassis"
	hatch_descriptor = "hatch"
	cockpit_side = MECH_HATCH_TOP
	sensor_viewport = TRUE
	max_damage = 250
	mech_health = 750 // gotta aim for the limbs
	power_use = POWER_USAGE_MED
	climb_time = 2 SECONDS
	passenger_seats = 2
	width = 2

