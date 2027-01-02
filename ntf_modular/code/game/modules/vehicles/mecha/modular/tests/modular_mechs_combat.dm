// Ported from Daedalus. Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/*
 * Modular exosuit tests for toppling, aiming, armed hands, hatch clicks, ballistics and the
 * premades that carry them. See modular_mechs.dm for the rest.
 */

/// Stability, which side it falls on, what a toppled exosuit can't do, and pulling it back up.
/datum/unit_test/modular_mech_toppling

/datum/unit_test/modular_mech_toppling/Run()
	// Stability: tracks under a matching chassis beat light legs; a wide chassis on narrow legs is worst.
	var/obj/vehicle/sealed/mecha/modular/premade/scout/scout = allocate(/obj/vehicle/sealed/mecha/modular/premade/scout)
	var/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons/tank = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons)
	TEST_ASSERT(scout.get_stability() < tank.get_stability(), "Light legs ([scout.get_stability()]) are as stable as tracks ([tank.get_stability()])")
	var/obj/item/mech_part/legs/light/light_legs = scout.left_leg
	TEST_ASSERT_EQUAL(scout.get_stability(), light_legs.stability, "Matching widths should leave leg stability as it is")
	var/obj/item/mech_part/chassis/body = tank.body
	body.width = 3
	light_legs.footprint = 1
	tank.left_leg.footprint = 1
	tank.left_leg.stability = 20
	TEST_ASSERT_EQUAL(tank.get_stability(), 0, "A wide chassis on narrow legs should have no stability left")
	qdel(tank)

	// Working arms catch it: never on a side. Back equipment props it up.
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = new(run_loc_floor_bottom_left)
	for(var/i in 1 to 60)
		var/side = mech.pick_fall_side()
		TEST_ASSERT(side != MECH_FLIP_LEFT && side != MECH_FLIP_RIGHT, "Exosuit with working arms fell on its [side]")
	var/saw_side = FALSE
	scout.remove_part(scout.left_arm, run_loc_floor_bottom_left)
	for(var/i in 1 to 200)
		var/side = scout.pick_fall_side()
		if(side == MECH_FLIP_LEFT || side == MECH_FLIP_RIGHT)
			saw_side = TRUE
			break
	TEST_ASSERT(saw_side, "An exosuit with no arms never fell on a side")

	// Terrain.
	var/turf/open/floor/floor = run_loc_floor_bottom_left
	TEST_ASSERT_EQUAL(get_terrain_topple_chance(floor), 0, "A dry, intact floor can topple an exosuit")
	var/obj/structure/stairs/stairs = allocate(/obj/structure/stairs, floor)
	TEST_ASSERT(get_terrain_topple_chance(floor) > 0, "Stairs aren't treacherous for exosuits")
	qdel(stairs)

	// Topple with the pilot locked in: they stay put.
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.setDir(NORTH)
	mech.set_hatch(TRUE)
	mech.set_hatch_lock(TRUE)
	var/turf/start = mech.loc
	TEST_ASSERT(mech.fall_over(MECH_FLIP_BACK, "test"), "fall_over() failed")
	TEST_ASSERT_EQUAL(mech.flipped, MECH_FLIP_BACK, "Exosuit isn't lying on its back")
	TEST_ASSERT_EQUAL(mech.flip_dir, SOUTH, "North-facing exosuit falling backwards should fall south")
	// Shown side-on and turned onto its back, not squashed.
	TEST_ASSERT_EQUAL(mech.dir, EAST, "An exosuit fallen backwards isn't shown side-on")
	TEST_ASSERT_EQUAL(mech.facing_before_flip, NORTH, "The exosuit forgot which way it faced")
	TEST_ASSERT(pilot in mech.occupants, "Pilot fell out of a locked cockpit")
	TEST_ASSERT(!mech.fall_over(MECH_FLIP_FRONT, "test"), "A toppled exosuit toppled again")

	// Can't move or turn; only weapons work; nobody climbs in.
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.vehicle_move(null, NORTH)
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.vehicle_move(null, EAST)
	TEST_ASSERT_EQUAL(mech.loc, start, "Toppled exosuit moved")
	TEST_ASSERT_EQUAL(mech.dir, EAST, "Toppled exosuit turned")
	var/obj/item/mecha_parts/mecha_equipment/rifle = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	var/obj/item/mecha_parts/mecha_equipment/spotlight = mech.hardpoints[HARDPOINT_HEAD]
	TEST_ASSERT(mech.can_use_equipment(null, rifle), "Toppled exosuit can't use its weapons")
	TEST_ASSERT(!mech.can_use_equipment(null, spotlight), "Toppled exosuit can use non-weapon equipment")
	TEST_ASSERT(!mech.can_use_hands(null), "Toppled exosuit can punch")
	var/mob/living/carbon/human/climber = allocate_pilot()
	TEST_ASSERT(!mech.mob_try_enter(climber), "Climbed into a toppled exosuit")
	TEST_ASSERT(mech.get_crowbar_right_time() > 3 SECONDS, "A crowbar rights an exosuit as fast as a clamp")

	// Another exosuit's clamp pulls it up.
	var/obj/vehicle/sealed/mecha/modular/premade/recovery/recovery = new(get_step(mech, EAST))
	var/mob/living/carbon/human/driver = allocate_pilot()
	driver.forceMove(recovery)
	recovery.add_occupant(driver)
	recovery.power = MECH_POWER_ON
	recovery.setDir(WEST)
	var/obj/item/mecha_parts/mecha_equipment/modular_clamp/clamp = recovery.hardpoints[HARDPOINT_LEFT_HAND]
	clamp.action(driver, mech, list())
	TEST_ASSERT(!mech.flipped, "The recovery exosuit's clamp didn't right the toppled exosuit")
	TEST_ASSERT_EQUAL(mech.dir, NORTH, "Set upright, the exosuit doesn't face the way it did before it fell")
	TEST_ASSERT(mech.transform ~= matrix(), "Righted exosuit is still drawn lying down")
	TEST_ASSERT(isnull(clamp.carrying), "The clamp picked up the exosuit instead of righting it")

	// Crushing never hits the head.
	var/mob/living/carbon/human/victim = allocate_pilot()
	for(var/i in 1 to 4)
		mech.crush_pilot(victim)
	var/datum/limb/head = victim.get_limb(BODY_ZONE_HEAD)
	TEST_ASSERT_EQUAL(head.brute_dam, 0, "Being landed on hurt the head")
	TEST_ASSERT(victim.getBruteLoss() > 0, "Being landed on did no damage")

	recovery.remove_occupant(driver)
	mech.remove_occupant(pilot)
	qdel(recovery)
	qdel(mech)

/// Shoulder weapons: never fired by clicks, fired by FIRE along an aim that's set from the menu.
/datum/unit_test/modular_mech_shoulder_aim

/datum/unit_test/modular_mech_shoulder_aim/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.setDir(NORTH)
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/pdw/pdw = mech.hardpoints[HARDPOINT_RIGHT_SHOULDER]
	TEST_ASSERT(istype(pdw), "Security exosuit has no PDW on its right shoulder")

	// Aim straight ahead by default, then turned to the right.
	var/turf/ahead = mech.get_aim_target(HARDPOINT_RIGHT_SHOULDER)
	TEST_ASSERT(ahead.x == mech.x && ahead.y > mech.y, "Default aim isn't straight ahead")
	TEST_ASSERT(mech.set_aim(HARDPOINT_RIGHT_SHOULDER, 30, pilot), "Couldn't set the aim")
	var/turf/right = mech.get_aim_target(HARDPOINT_RIGHT_SHOULDER)
	TEST_ASSERT(right.x > mech.x && right.y > mech.y, "Aim 30° right doesn't point north-east")
	mech.set_aim(HARDPOINT_RIGHT_SHOULDER, 500, pilot)
	TEST_ASSERT_EQUAL(mech.get_aim_offset(HARDPOINT_RIGHT_SHOULDER), MECH_SHOULDER_AIM_MAX, "Aim went past the limit")
	mech.set_aim(HARDPOINT_RIGHT_SHOULDER, 0, pilot)

	// Step size.
	TEST_ASSERT_EQUAL(mech.aim_step, MECH_SHOULDER_AIM_DEFAULT_STEP, "Wrong default step")
	mech.change_aim_step(-1, pilot)
	mech.change_aim_step(-1, pilot)
	mech.change_aim_step(-1, pilot)
	TEST_ASSERT_EQUAL(mech.aim_step, 1, "Finer didn't bottom out at 1°")
	for(var/i in 1 to 10)
		mech.change_aim_step(1, pilot)
	TEST_ASSERT_EQUAL(mech.aim_step, 20, "Coarser didn't top out at 20°")

	// Clicks never pick shoulder weapons; FIRE does.
	mech.select_hardpoint(HARDPOINT_RIGHT_SHOULDER)
	TEST_ASSERT_EQUAL(mech.get_selected_equipment(), pdw, "Shoulder didn't select")
	TEST_ASSERT_NULL(mech.get_click_equipment(pilot, list()), "A click picked the shoulder weapon")
	var/rounds = pdw.projectiles
	modular_mech_test_click(pilot, locate(mech.x, mech.y + 3, mech.z))
	sleep(1)
	modular_mech_test_release(pilot)
	TEST_ASSERT_EQUAL(pdw.projectiles, rounds, "Clicking in the world fired a shoulder weapon")
	// The FIRE button: pressed, the automatic PDW fires until the button comes up.
	mech.build_hud() // No client, so the pilot wasn't shown one.
	var/atom/movable/screen/modular_mech/fire/fire_button = locate() in mech.hud_elements
	modular_mech_test_click(pilot, fire_button)
	sleep(5)
	modular_mech_test_release(pilot)
	TEST_ASSERT(pdw.projectiles < rounds, "FIRE didn't fire the selected shoulder weapon")
	var/after_release = pdw.projectiles
	sleep(5)
	TEST_ASSERT_EQUAL(pdw.projectiles, after_release, "The shoulder PDW kept firing after FIRE came up")
	// Traversed all the way, past NTF's normal 60 degree firing cone, it still fires.
	TEST_ASSERT(mech.set_aim(HARDPOINT_RIGHT_SHOULDER, MECH_SHOULDER_AIM_MAX, pilot), "Couldn't traverse to the limit")
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(pdw.cooldown_key))
	modular_mech_test_click(pilot, fire_button)
	sleep(5)
	modular_mech_test_release(pilot)
	TEST_ASSERT(pdw.projectiles < after_release, "A shoulder weapon traversed [MECH_SHOULDER_AIM_MAX] degrees wouldn't fire")

	// Swapping the weapon resets its aim.
	mech.set_aim(HARDPOINT_RIGHT_SHOULDER, 40, pilot)
	pdw.detach(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(mech.get_aim_offset(HARDPOINT_RIGHT_SHOULDER), 0, "Aim stayed after the weapon came off")

	mech.remove_occupant(pilot)
	qdel(mech)

/// Hands are safe until armed; each armed hand answers its own mouse button.
/datum/unit_test/modular_mech_armed_hands

/datum/unit_test/modular_mech_armed_hands/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.setDir(NORTH)
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle/rifle = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	var/obj/item/mecha_parts/mecha_equipment/shield = mech.hardpoints[HARDPOINT_LEFT_HAND]
	mech.build_hud() // No client, so the pilot wasn't shown one.

	TEST_ASSERT_NULL(mech.get_click_equipment(pilot, list()), "Safe left hand answered a left click")
	TEST_ASSERT_NULL(mech.get_click_equipment(pilot, list(RIGHT_CLICK = "1")), "Safe right hand answered a right click")

	// Arm the right hand from its HUD box: outline and label, and right clicks fire.
	var/atom/movable/screen/modular_mech/hardpoint/right_box = mech.hud_hardpoint_buttons[HARDPOINT_RIGHT_HAND]
	right_box.on_click(pilot, list())
	TEST_ASSERT(mech.armed_hands[HARDPOINT_RIGHT_HAND], "Clicking the right hand's box didn't arm it")
	TEST_ASSERT(length(right_box.underlays), "Armed hand has no outline")
	TEST_ASSERT(findtext(right_box.maptext, "ARMED"), "Armed hand's label doesn't say so")
	TEST_ASSERT_EQUAL(mech.get_click_equipment(pilot, list(RIGHT_CLICK = "1")), rifle, "Armed right hand didn't answer a right click")
	TEST_ASSERT_NULL(mech.get_click_equipment(pilot, list()), "Arming the right hand armed the left")
	var/rounds = rifle.projectiles
	modular_mech_test_click(pilot, locate(mech.x, mech.y + 3, mech.z), "right=1;button=right")
	sleep(3)
	modular_mech_test_release(pilot, "right=1;button=right")
	TEST_ASSERT(rifle.projectiles < rounds, "Right click with an armed right hand didn't fire")
	var/after_release = rifle.projectiles
	sleep(5)
	TEST_ASSERT_EQUAL(rifle.projectiles, after_release, "The rifle kept firing after the button came up")

	// Left hand separately.
	mech.select_hardpoint(HARDPOINT_LEFT_HAND, pilot)
	TEST_ASSERT_EQUAL(mech.get_click_equipment(pilot, list()), shield, "Armed left hand didn't answer a left click")

	// Safe again: outline gone, clicks ignore it.
	right_box.on_click(pilot, list())
	TEST_ASSERT(!mech.armed_hands[HARDPOINT_RIGHT_HAND], "Clicking an armed hand again didn't make it safe")
	TEST_ASSERT(!length(right_box.underlays), "Safe hand still outlined")
	TEST_ASSERT_NULL(mech.get_click_equipment(pilot, list(RIGHT_CLICK = "1")), "Safe right hand still fires")

	mech.set_hand_armed(HARDPOINT_RIGHT_HAND, TRUE)

	// New equipment comes in safe.
	rifle.detach(run_loc_floor_bottom_left)
	TEST_ASSERT(!mech.armed_hands[HARDPOINT_RIGHT_HAND], "Hand stayed armed after its weapon came off")

	mech.remove_occupant(pilot)
	qdel(mech)

/// Clicking the exosuit from inside works the hatch, alt-click locks it; an empty hand outside opens it.
/datum/unit_test/modular_mech_hatch_clicks

/datum/unit_test/modular_mech_hatch_clicks/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	TEST_ASSERT(!mech.hatch_closed, "Hatch should start open")

	modular_mech_test_click(pilot, mech)
	sleep(1)
	TEST_ASSERT(mech.hatch_closed, "Clicking the exosuit from inside didn't close the hatch")
	modular_mech_test_click(pilot, mech, "alt=1")
	sleep(1)
	TEST_ASSERT(mech.hatch_locked, "Alt-clicking the exosuit from inside didn't lock the hatch")
	modular_mech_test_click(pilot, mech)
	sleep(1)
	TEST_ASSERT(mech.hatch_closed, "A locked hatch opened")

	var/mob/living/carbon/human/outsider = allocate_pilot()
	outsider.forceMove(get_step(mech, SOUTH))
	mech.attack_hand(outsider)
	TEST_ASSERT(mech.hatch_closed, "A locked hatch opened from outside")
	modular_mech_test_click(pilot, mech, "alt=1")
	sleep(1)
	TEST_ASSERT(!mech.hatch_locked, "Alt-click didn't unlock the hatch")
	mech.attack_hand(outsider)
	TEST_ASSERT(!mech.hatch_closed, "Clicking with an empty hand outside didn't open the hatch")
	outsider.a_intent = INTENT_HARM
	mech.attack_hand(outsider)
	TEST_ASSERT(!mech.hatch_closed, "A punch on harm intent worked the hatch")

	mech.remove_occupant(pilot)
	qdel(mech)

/// Calibres, ammo boxes that only fit their own gun, launcher payloads and where the guns mount.
/datum/unit_test/modular_mech_ballistics

/datum/unit_test/modular_mech_ballistics/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/security)
	var/mob/living/carbon/human/loader = allocate_pilot()
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle/rifle = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher/launcher = mech.hardpoints[HARDPOINT_LEFT_SHOULDER]
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/pdw/pdw = mech.hardpoints[HARDPOINT_RIGHT_SHOULDER]

	// A grenade crate fills only the launcher.
	var/rifle_reserve = rifle.projectiles_cache
	var/pdw_reserve = pdw.projectiles_cache
	var/launcher_reserve = launcher.projectiles_cache
	var/obj/item/mecha_ammo/exosuit_40mm/crate = allocate(/obj/item/mecha_ammo/exosuit_40mm)
	TEST_ASSERT(mech.ammo_resupply(crate, loader), "Grenade crate didn't load")
	TEST_ASSERT(launcher.projectiles_cache > launcher_reserve, "Grenade crate didn't fill the launcher")
	TEST_ASSERT_EQUAL(rifle.projectiles_cache, rifle_reserve, "Grenade crate loaded the rifle")
	TEST_ASSERT_EQUAL(pdw.projectiles_cache, pdw_reserve, "Grenade crate loaded the PDW")
	var/obj/item/mecha_ammo/exosuit_762/belt = allocate(/obj/item/mecha_ammo/exosuit_762)
	TEST_ASSERT(!mech.ammo_resupply(belt, loader, TRUE), "7.62 loaded into an exosuit with no 7.62 gun")
	TEST_ASSERT_EQUAL(belt.rounds, initial(belt.rounds), "7.62 box lost rounds to the wrong guns")

	// Payloads.
	TEST_ASSERT_EQUAL(launcher.ammotype, /datum/ammo/grenade_container/exosuit, "Launcher doesn't start on HE")
	TEST_ASSERT(launcher.set_payload("frag"), "Couldn't pick frag")
	TEST_ASSERT_EQUAL(launcher.ammotype, /datum/ammo/grenade_container/exosuit/frag, "Frag payload fires the wrong round")
	TEST_ASSERT(launcher.set_payload("HEAT"), "Couldn't pick HEAT")
	TEST_ASSERT_EQUAL(launcher.ammotype, /datum/ammo/rocket/atgun_shell, "HEAT payload fires the wrong round")
	TEST_ASSERT(!launcher.set_payload("nuclear"), "Picked a payload that doesn't exist")
	TEST_ASSERT_EQUAL(launcher.get_hud_control_label(), "payload", "Launcher control isn't labelled payload")

	// Where they mount.
	TEST_ASSERT(HARDPOINT_LEFT_HAND in launcher.get_modular_hardpoints(), "Grenade launcher doesn't fit a hand")
	TEST_ASSERT(HARDPOINT_LEFT_SHOULDER in launcher.get_modular_hardpoints(), "Grenade launcher doesn't fit a shoulder")
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/machine_gun/mg = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/machine_gun)
	TEST_ASSERT(!(HARDPOINT_LEFT_SHOULDER in mg.get_modular_hardpoints()), "Machine gun fits a shoulder")
	TEST_ASSERT(mg.fire_mode == GUN_FIREMODE_AUTOMATIC && pdw.fire_mode == GUN_FIREMODE_AUTOMATIC && rifle.fire_mode == GUN_FIREMODE_AUTOMATIC, "PDW, rifle and machine gun should be automatic")
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/antimateriel/fifty = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/antimateriel)
	TEST_ASSERT(fifty.fire_mode == GUN_FIREMODE_SEMIAUTO && launcher.fire_mode == GUN_FIREMODE_SEMIAUTO, "Anti-materiel rifle and launcher should be semi-automatic")
	// None of these go on /tg/ mechs.
	var/obj/vehicle/sealed/mecha/combat/gygax/gygax = allocate(/obj/vehicle/sealed/mecha/combat/gygax)
	TEST_ASSERT(!fifty.can_attach(gygax), "Exosuit ballistics attach to normal mechs")

/// The new premades spawn with every system they list mounted where it belongs.
/datum/unit_test/modular_mech_new_premades

/datum/unit_test/modular_mech_new_premades/Run()
	for(var/mech_type in list(
		/obj/vehicle/sealed/mecha/modular/premade/security,
		/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons,
		/obj/vehicle/sealed/mecha/modular/premade/recovery,
		/obj/vehicle/sealed/mecha/modular/premade/scout,
	))
		var/obj/vehicle/sealed/mecha/modular/premade/mech = allocate(mech_type)
		for(var/hardpoint in mech.initial_systems)
			var/path = mech.initial_systems[hardpoint]
			TEST_ASSERT(istype(mech.hardpoints[hardpoint], path), "[mech_type] is missing [path] on its [hardpoint]")
			var/obj/item/mecha_parts/mecha_equipment/equip = mech.hardpoints[hardpoint]
			if(equip.required_software)
				TEST_ASSERT(equip.required_software in mech.head.get_software(), "[mech_type] can't run its [equip.name]: no [equip.required_software]")
	var/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons/tank = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons)
	var/obj/vehicle/sealed/mecha/modular/premade/scout/scout = allocate(/obj/vehicle/sealed/mecha/modular/premade/scout)
	TEST_ASSERT(tank.get_stability() >= 70, "Heavy weapons exosuit on tracks should be hard to knock over")
	TEST_ASSERT(scout.get_stability() <= 30, "Scout on light legs should be easy to knock over")


/// NTF's burst-firing guns fire full auto on modular exosuits, unless the setting says bursts.
/datum/unit_test/modular_mech_full_auto

/datum/unit_test/modular_mech_full_auto/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/security)
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/burstrifle/rifle = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/burstrifle)
	TEST_ASSERT(rifle.is_burst_weapon(), "Test setup: the burst rifle should burst")
	var/datum/component/automatedfire/autofire/autofire = rifle.GetComponent(/datum/component/automatedfire/autofire)
	mech.hardpoints[HARDPOINT_LEFT_HAND]?.detach(run_loc_floor_bottom_left)
	TEST_ASSERT(mech.install_system(rifle, HARDPOINT_LEFT_HAND), "Couldn't mount the burst rifle")
	TEST_ASSERT_EQUAL(rifle.fire_mode, GUN_FIREMODE_AUTOMATIC, "Burst rifle didn't go full auto on a modular exosuit")
	TEST_ASSERT_EQUAL(autofire.fire_mode, GUN_FIREMODE_AUTOMATIC, "The autofire component wasn't told about full auto")
	TEST_ASSERT(autofire.auto_fire_shot_delay < rifle.projectile_delay, "Full auto is no faster than one burst per [rifle.projectile_delay]")
	mech.set_burst_weapons_full_auto(FALSE)
	TEST_ASSERT_EQUAL(rifle.fire_mode, initial(rifle.fire_mode), "Setting bursts didn't put the rifle back to bursting")
	mech.set_burst_weapons_full_auto(TRUE)
	TEST_ASSERT_EQUAL(rifle.fire_mode, GUN_FIREMODE_AUTOMATIC, "Setting full auto didn't switch the rifle back")
	rifle.detach(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(rifle.fire_mode, initial(rifle.fire_mode), "Taken off, the rifle stayed full auto")
	TEST_ASSERT_EQUAL(autofire.auto_fire_shot_delay, rifle.projectile_delay, "Taken off, the rifle kept its full-auto rate")

/// Shots into the cockpit: cover, pilot exposure, thinner armour from behind, and the frame taking
/// its share of shots from behind. No shot does more damage in all than it carries.
/datum/unit_test/modular_mech_cockpit_penetration

/datum/unit_test/modular_mech_cockpit_penetration/proc/shoot(obj/vehicle/sealed/mecha/modular/mech, travel_dir)
	var/atom/movable/projectile/laser = new(get_turf(mech))
	laser.generate_bullet(GLOB.ammo_list[/datum/ammo/energy/lasgun/marine])
	laser.starting_turf = get_turf(laser)
	laser.def_zone = BODY_ZONE_CHEST
	laser.setDir(travel_dir)
	mech.rolled_projectile = laser
	mech.rolled_zone = BODY_ZONE_CHEST
	mech.bullet_act(laser)
	. = laser.damage
	qdel(laser)

/datum/unit_test/modular_mech_cockpit_penetration/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/crawler/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/crawler)
	mech.setDir(NORTH)
	var/obj/item/mech_part/chassis/body = mech.body
	var/mob/living/carbon/human/pilot = allocate_pilot()
	mech.add_occupant(pilot)

	// From behind (the shot flies north into a north-facing exosuit) the crawler gives no cover.
	TEST_ASSERT_EQUAL(body.get_hit_side(SOUTH, NORTH), MECH_HIT_REAR, "A hit from behind isn't the rear")
	TEST_ASSERT_EQUAL(body.get_hit_side(EAST, NORTH), MECH_HIT_SIDE, "A hit from the east isn't the side")
	TEST_ASSERT_EQUAL(body.get_hit_side(NORTHWEST, NORTH), MECH_HIT_FRONT, "A diagonal hit from ahead isn't the front")

	// Exposure 0: every shot that gets in misses the pilot and hits the exosuit.
	body.pilot_exposure = 0
	var/frame_before = mech.obj_integrity
	shoot(mech, NORTH)
	TEST_ASSERT_EQUAL(pilot.getFireLoss(), 0, "A shot hit the pilot with no exposure")
	TEST_ASSERT(mech.obj_integrity < frame_before, "A shot that missed the pilot didn't hit the frame")

	// Exposure 100 from behind: the frame takes its share, the pilot the rest, never more than the shot.
	body.pilot_exposure = 100
	frame_before = mech.obj_integrity
	var/chassis_before = body.get_total_damage()
	var/carried = shoot(mech, NORTH)
	var/frame_taken = frame_before - mech.obj_integrity
	var/pilot_taken = pilot.getFireLoss()
	TEST_ASSERT(frame_taken > 0, "A shot from behind didn't hit the frame on its way to the pilot")
	TEST_ASSERT(pilot_taken > 0, "A shot from behind didn't reach the pilot")
	TEST_ASSERT(frame_taken + pilot_taken <= carried + 0.1, "A shot did [frame_taken] to the frame and [pilot_taken] to the pilot from [carried] damage")
	TEST_ASSERT(abs(body.get_total_damage() - chassis_before - frame_taken) < 0.1, "The chassis took [body.get_total_damage() - chassis_before] and its frame [frame_taken]")

	// From the side, a shot that gets in all goes to the pilot.
	body.pilot_coverage = 0
	frame_before = mech.obj_integrity
	pilot.heal_limb_damage(200, 200)
	shoot(mech, WEST)
	TEST_ASSERT_EQUAL(mech.obj_integrity, frame_before, "A side shot into the cockpit hit the frame too")
	TEST_ASSERT(pilot.getFireLoss() > 0, "A side shot into an open cockpit missed an exposed pilot")
	mech.remove_occupant(pilot)

	// Thinner armour from behind: the same hit does more to the chest from the back.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/target = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	target.setDir(NORTH)
	var/before = target.obj_integrity
	target.pending_hit_zone = BODY_ZONE_CHEST
	target.take_damage(40, BRUTE, BULLET, FALSE, NORTH)
	var/front_damage = before - target.obj_integrity
	before = target.obj_integrity
	target.pending_hit_zone = BODY_ZONE_CHEST
	target.take_damage(40, BRUTE, BULLET, FALSE, SOUTH)
	var/rear_damage = before - target.obj_integrity
	TEST_ASSERT(rear_damage > front_damage, "A hit from behind did [rear_damage], no more than [front_damage] from the front")
	TEST_ASSERT(rear_damage <= 40, "A hit from behind did more than it carried")

	// A wrecked sealed cockpit gives no cover, but the pilot is still missed by unexposed shots.
	var/mob/living/carbon/human/combat_pilot = allocate_pilot()
	target.add_occupant(combat_pilot)
	target.body.take_part_damage(target.body.max_damage, BRUTE)
	TEST_ASSERT(target.body.is_wrecked(), "Chassis didn't wreck")
	target.body.pilot_exposure = 0
	before = target.obj_integrity
	shoot(target, SOUTH)
	TEST_ASSERT_EQUAL(combat_pilot.getFireLoss(), 0, "A shot through a wrecked cockpit hit an unexposed pilot")
	TEST_ASSERT(target.obj_integrity < before, "A shot through a wrecked cockpit that missed the pilot didn't hit the frame")
	target.body.pilot_exposure = 100
	shoot(target, SOUTH)
	TEST_ASSERT(combat_pilot.getFireLoss() > 0, "A shot through a wrecked cockpit missed an exposed pilot")
	target.remove_occupant(combat_pilot)

/// On a modular exosuit the repair droid slowly mends the frame and the parts, wrecked ones too.
/datum/unit_test/modular_mech_repair_droid

/datum/unit_test/modular_mech_repair_droid/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/obj/item/mecha_parts/mecha_equipment/repair_droid/droid = new(mech)
	droid.required_software = null
	var/list/free = mech.get_free_hardpoints_for(droid)
	TEST_ASSERT(length(free), "No hardpoint for a repair droid")
	TEST_ASSERT(mech.install_system(droid, free[1]), "Couldn't mount the repair droid")
	mech.obj_integrity -= 50
	var/obj/item/mech_part/legs/leg = mech.left_leg
	leg.trips_when_damaged = FALSE
	leg.take_part_damage(leg.max_damage, BRUTE)
	TEST_ASSERT(leg.is_wrecked(), "Leg didn't wreck")
	var/frame_before = mech.obj_integrity
	var/leg_before = leg.get_total_damage()
	droid.activated = TRUE
	for(var/i in 1 to 4)
		droid.process(1)
	TEST_ASSERT(mech.obj_integrity > frame_before, "The droid didn't repair the frame")
	TEST_ASSERT(leg.get_total_damage() < leg_before, "The droid didn't repair the wrecked leg")
	TEST_ASSERT(!leg.is_wrecked(), "The repaired leg is still wrecked")
	TEST_ASSERT(leg_before - leg.get_total_damage() <= 4 * droid.health_boost + 0.01, "The droid isn't slow: it fixed [leg_before - leg.get_total_damage()] in 4 seconds")
	// Fully repaired: it switches itself off.
	mech.obj_integrity = mech.max_integrity
	for(var/obj/item/mech_part/part as anything in mech.get_parts())
		part.repair_part_damage(part.max_damage, BRUTE)
		part.repair_part_damage(part.max_damage, BURN)
	TEST_ASSERT_EQUAL(droid.process(1), PROCESS_KILL, "The droid didn't stop with nothing to repair")
	TEST_ASSERT(!droid.activated, "The droid is still on with nothing to repair")

/// High-penetration shots, overwhelming blows and big blasts get through a sealed cockpit's armour
/// to the pilot; ordinary ones don't.
/datum/unit_test/modular_mech_hull_penetration

/datum/unit_test/modular_mech_hull_penetration/proc/shoot(obj/vehicle/sealed/mecha/modular/mech, penetration)
	var/atom/movable/projectile/laser = new(get_turf(mech))
	laser.generate_bullet(GLOB.ammo_list[/datum/ammo/energy/lasgun/marine])
	laser.starting_turf = get_turf(laser)
	laser.def_zone = BODY_ZONE_CHEST
	laser.penetration = penetration
	laser.setDir(SOUTH) // Into the front of a north-facing exosuit.
	mech.rolled_projectile = laser
	mech.rolled_zone = BODY_ZONE_CHEST
	mech.bullet_act(laser)
	. = laser.damage
	qdel(laser)

/datum/unit_test/modular_mech_hull_penetration/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	mech.setDir(NORTH)
	mech.body.pilot_exposure = 100
	var/mob/living/carbon/human/pilot = allocate_pilot()
	mech.add_occupant(pilot)
	TEST_ASSERT(mech.body.is_enclosed(), "Combat cockpit isn't sealed")

	// Ordinary shots stop in the armour.
	var/frame_before = mech.obj_integrity
	shoot(mech, 0)
	TEST_ASSERT_EQUAL(pilot.getFireLoss(), 0, "A shot with no penetration reached the pilot of a sealed cockpit")
	TEST_ASSERT(mech.obj_integrity < frame_before, "A shot that stopped in the armour didn't hit the frame")

	// A high-penetration shot punches through: most of it reaches the pilot, the rest the exosuit,
	// never more in all than it carries.
	frame_before = mech.obj_integrity
	var/carried = shoot(mech, 100)
	var/pilot_taken = pilot.getFireLoss()
	var/frame_taken = frame_before - mech.obj_integrity
	TEST_ASSERT(pilot_taken > 0, "A high-penetration shot didn't get through the armour")
	TEST_ASSERT(frame_taken + pilot_taken <= carried + 0.1, "A shot did [frame_taken] to the frame and [pilot_taken] to the pilot from [carried] damage")
	TEST_ASSERT(mech.get_cockpit_penetration(LASER, 100, NORTH) > mech.get_cockpit_penetration(LASER, 40, NORTH), "More penetration doesn't get further through")
	TEST_ASSERT(mech.get_cockpit_penetration(LASER, 40, SOUTH) > mech.get_cockpit_penetration(LASER, 40, NORTH), "The back isn't easier to punch through")

	// Melee: an ordinary blow does nothing to the pilot; an overwhelming one dents the cockpit in on
	// them, but less than it does to the exosuit's worth.
	var/brute_before = pilot.getBruteLoss()
	mech.pending_hit_zone = BODY_ZONE_CHEST
	mech.take_damage(25, BRUTE, MELEE, FALSE, NORTH, 10)
	TEST_ASSERT_EQUAL(pilot.getBruteLoss(), brute_before, "An ordinary blow hurt the pilot of a sealed cockpit")
	mech.pending_hit_zone = BODY_ZONE_CHEST
	mech.take_damage(150, BRUTE, MELEE, FALSE, NORTH, 30)
	var/crushed = pilot.getBruteLoss() - brute_before
	TEST_ASSERT(crushed > 0, "An overwhelming blow didn't reach the pilot")
	TEST_ASSERT(crushed <= 150 * MECH_CRUSH_TRANSFER, "An overwhelming blow did [crushed] to the pilot")
	// A blow on a limb never reaches the cockpit.
	brute_before = pilot.getBruteLoss()
	mech.pending_hit_zone = BODY_ZONE_L_ARM
	mech.take_damage(150, BRUTE, MELEE, FALSE, NORTH, 30)
	TEST_ASSERT_EQUAL(pilot.getBruteLoss(), brute_before, "A blow on an arm hurt the pilot")
	mech.remove_occupant(pilot)

	// Blasts: a small one leaves the pilot be; a huge one throws them about.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/blasted = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/blasted_pilot = allocate_pilot()
	blasted.add_occupant(blasted_pilot)
	blasted.take_damage(60, BRUTE, BOMB)
	TEST_ASSERT_EQUAL(blasted_pilot.getBruteLoss(), 0, "A small blast hurt the pilot of a sealed cockpit")
	blasted.take_damage(1500, BRUTE, BOMB)
	TEST_ASSERT(blasted_pilot.getBruteLoss() > 0, "A devastating blast didn't reach the pilot")
	if(!QDELETED(blasted))
		blasted.remove_occupant(blasted_pilot)

/// Fixes from the review: shields cover the pilot too, a chassis sets up over cables, both legs
/// take a fall, and the pilot is told how to shut the maintenance panel.
/datum/unit_test/modular_mech_review_fixes

/datum/unit_test/modular_mech_review_fixes/proc/shoot_from_front(obj/vehicle/sealed/mecha/modular/mech)
	var/atom/movable/projectile/laser = new(get_turf(mech))
	laser.generate_bullet(GLOB.ammo_list[/datum/ammo/energy/lasgun/marine])
	laser.starting_turf = get_turf(laser)
	laser.def_zone = BODY_ZONE_CHEST
	laser.setDir(SOUTH)
	mech.rolled_projectile = laser
	mech.rolled_zone = BODY_ZONE_CHEST
	mech.bullet_act(laser)
	qdel(laser)

/datum/unit_test/modular_mech_review_fixes/Run()
	// An open cockpit, a pilot always in the way: the energy shield takes its cut of their share.
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	mech.setDir(NORTH)
	var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator = mech.hardpoints[HARDPOINT_BACK]
	TEST_ASSERT(istype(generator), "Heavy exosuit has no energy shield")
	var/mob/living/carbon/human/pilot = allocate_pilot()
	mech.add_occupant(pilot)
	mech.body.pilot_coverage = 0
	mech.body.pilot_exposure = 100
	shoot_from_front(mech)
	var/unshielded = pilot.getFireLoss()
	TEST_ASSERT(unshielded > 0, "A shot into an open cockpit missed an exposed pilot")
	pilot.heal_limb_damage(200, 200)
	mech.power = MECH_POWER_ON
	generator.set_raised(TRUE)
	var/charge_before = mech.cell.charge
	shoot_from_front(mech)
	TEST_ASSERT(pilot.getFireLoss() < unshielded, "The energy shield didn't protect the pilot ([pilot.getFireLoss()] vs [unshielded])")
	TEST_ASSERT(mech.cell.charge < charge_before, "The energy shield protected the pilot for free")
	generator.set_raised(FALSE)
	mech.remove_occupant(pilot)

	// Cables and pipes on the floor don't stop a chassis being set up; something solid does.
	var/obj/item/mech_part/chassis/chassis = allocate(/obj/item/mech_part/chassis/combat)
	var/turf/cabled = run_loc_floor_top_right
	allocate(/obj/structure/cable, cabled)
	TEST_ASSERT(chassis.can_deploy_at(cabled), "A cable on the floor stopped a chassis being set up")
	var/turf/blocked = locate(cabled.x - 1, cabled.y, cabled.z)
	allocate(/obj/structure/table, blocked)
	TEST_ASSERT(!chassis.can_deploy_at(blocked), "A chassis could be set up on a table")

	// A fall lands on both legs.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/faller = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	faller.onZImpact(get_turf(faller), 1)
	if(!QDELETED(faller))
		TEST_ASSERT(faller.left_leg?.get_total_damage() > 0, "The left leg took nothing from a fall")
		TEST_ASSERT(faller.right_leg?.get_total_damage() > 0, "The right leg took nothing from a fall")

	// The maintenance panel says what's left to do, and nothing once it's locked.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/serviced = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	serviced.construction_state = MECHA_OPEN_HATCH
	TEST_ASSERT(findtext(serviced.get_maintenance_steps(), "crowbar"), "An open panel doesn't say to close it with a crowbar")
	serviced.construction_state = MECHA_SECURE_BOLTS
	TEST_ASSERT(findtext(serviced.get_maintenance_steps(), "screwdriver"), "An unlocked panel doesn't say to lock it with a screwdriver")
	serviced.construction_state = MECHA_LOCKED
	TEST_ASSERT_EQUAL(serviced.get_maintenance_steps(), "", "A locked panel still has steps left")

/// Ways the cockpit could shut people in or out for good.
/datum/unit_test/modular_mech_softlocks

/datum/unit_test/modular_mech_softlocks/proc/board(obj/vehicle/sealed/mecha/modular/mech, mob/living/pilot)
	pilot.forceMove(mech)
	mech.add_occupant(pilot)

/datum/unit_test/modular_mech_softlocks/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	var/mob/living/carbon/human/outsider = allocate_pilot()
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_OFF, "Premade exosuit didn't start powered off")

	// A closed hatch keeps people out until someone opens it by hand.
	mech.set_hatch(TRUE)
	TEST_ASSERT(!mech.mob_try_enter(outsider), "Climbed in through a closed hatch")
	TEST_ASSERT(!(outsider in mech.occupants), "Climbed in through a closed hatch")
	mech.attack_hand(outsider)
	TEST_ASSERT(!mech.hatch_closed, "Opening the hatch by hand from outside didn't")

	// Locked in: no leaving and no opening from outside, but the pilot can unlock with the power off.
	board(mech, pilot)
	mech.set_hatch(TRUE, pilot)
	TEST_ASSERT(mech.set_hatch_lock(TRUE, pilot), "Couldn't lock the hatch")
	mech.resisted_against(pilot)
	TEST_ASSERT(pilot in mech.occupants, "Got out through a locked hatch")
	TEST_ASSERT(!mech.set_hatch(FALSE, outsider), "Opened a locked hatch from outside")
	TEST_ASSERT(mech.set_hatch_lock(FALSE, pilot), "Couldn't unlock the hatch with the power off")
	TEST_ASSERT(mech.set_hatch_lock(TRUE, pilot), "Couldn't lock the hatch again")

	// Leaving any other way (here, simply moved out) leaves the hatch locked. A crowbar forces it.
	pilot.forceMove(get_turf(mech))
	TEST_ASSERT(!(pilot in mech.occupants), "A pilot moved out still counts as inside")
	TEST_ASSERT(mech.hatch_locked, "An empty exosuit's hatch unlocked itself")
	TEST_ASSERT(!mech.set_hatch(FALSE, outsider), "Opened an empty exosuit's locked hatch by hand")
	mech.construction_state = MECHA_OPEN_HATCH
	TEST_ASSERT(!mech.can_pry_open(), "A crowbar forces the hatch instead of closing an open panel")
	mech.construction_state = MECHA_LOCKED
	TEST_ASSERT(mech.can_pry_open(), "An empty exosuit's locked hatch can't be forced")
	var/obj/item/tool/crowbar/crowbar = allocate(/obj/item/tool/crowbar)
	outsider.put_in_hands(crowbar)
	crowbar.melee_attack_chain(outsider, mech)
	TEST_ASSERT(!mech.hatch_locked && !mech.hatch_closed, "Forcing an empty exosuit's locked hatch didn't open it")
	TEST_ASSERT(!mech.can_pry_open(), "An empty exosuit with an open hatch can still be pried")
	outsider.drop_all_held_items()

	// A forced exit gets through a locked hatch and leaves it open.
	board(mech, pilot)
	mech.set_hatch(TRUE, pilot)
	mech.set_hatch_lock(TRUE, pilot)
	mech.mob_exit(pilot, TRUE, TRUE)
	TEST_ASSERT(!(pilot in mech.occupants), "A forced exit left the pilot inside")
	TEST_ASSERT(!mech.hatch_locked && !mech.hatch_closed, "A forced exit left the hatch shut")

	// A crowbar pries an occupied exosuit open whenever the panel is bolted; open, it works the panel;
	// toppled, it levers the exosuit up first.
	board(mech, pilot)
	mech.construction_state = MECHA_SECURE_BOLTS
	TEST_ASSERT(mech.can_pry_open(), "Can't pry a pilot out with the panel bolted but unlocked")
	mech.construction_state = MECHA_LOCKED
	TEST_ASSERT(mech.can_pry_open(), "Can't pry a pilot out with the panel locked")
	mech.construction_state = MECHA_OPEN_HATCH
	TEST_ASSERT(!mech.can_pry_open(), "A crowbar pries instead of closing an open panel")
	mech.construction_state = MECHA_LOCKED
	mech.set_hatch(TRUE, pilot)
	mech.set_hatch_lock(TRUE, pilot)
	mech.fall_over(MECH_FLIP_LEFT)
	TEST_ASSERT(pilot in mech.occupants, "A locked-in pilot fell out of a toppled exosuit")
	TEST_ASSERT(!mech.can_pry_open(), "A toppled exosuit gets pried instead of levered up")
	mech.set_upright()
	TEST_ASSERT(mech.can_pry_open(), "Can't pry the pilot out once it's back up")

	// Destroyed with the pilot locked in: they come out.
	qdel(mech)
	TEST_ASSERT(!QDELETED(pilot) && isturf(pilot.loc), "A pilot locked in a destroyed exosuit didn't come out")

	// A flat cell can be swapped without stripping the exosuit.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/flat = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/list/removable = flat.get_removable_subparts()
	var/cell_listed = FALSE
	for(var/label in removable)
		if(removable[label] == flat.body.cell)
			cell_listed = TRUE
	TEST_ASSERT(cell_listed, "The power cell can't be taken out of a built exosuit")

	// A conscious patient can climb out of the mounted sleeper on their own.
	var/obj/item/mecha_parts/mecha_equipment/medical/sleeper/sleeper = allocate(/obj/item/mecha_parts/mecha_equipment/medical/sleeper)
	var/mob/living/carbon/human/patient = allocate_pilot()
	patient.forceMove(sleeper)
	sleeper.patient = patient
	sleeper.relaymove(patient, NORTH)
	TEST_ASSERT(isturf(patient.loc), "A conscious patient couldn't climb out of the sleeper")
	TEST_ASSERT_NULL(sleeper.patient, "The sleeper still thinks it holds a patient")

/// The health doll shows each arm and leg on its own side, and a scratched part isn't "undamaged".
/datum/unit_test/modular_mech_health_doll

/datum/unit_test/modular_mech_health_doll/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	TEST_ASSERT_EQUAL(mech.left_arm.get_damage_string(), "undamaged", "A fresh arm isn't undamaged")
	mech.left_arm.take_part_damage(mech.left_arm.max_damage * 0.1, BRUTE)
	TEST_ASSERT_EQUAL(mech.left_arm.get_damage_string(), "lightly damaged", "A scratched arm still reads undamaged")
	mech.left_arm.take_part_damage(mech.left_arm.max_damage * 0.3, BRUTE)
	TEST_ASSERT_EQUAL(mech.left_arm.get_damage_string(), "damaged", "A 40% damaged arm doesn't read damaged")

	var/atom/movable/screen/modular_mech/health/doll = new(null, mech)
	var/atom/movable/screen/modular_mech/health/proto = doll
	var/mutable_appearance/left_arm = proto.get_part_overlay(proto.get_doll_half("dam_arms", MECH_SIDE_LEFT), mech.left_arm)
	var/mutable_appearance/right_arm = proto.get_part_overlay(proto.get_doll_half("dam_arms", MECH_SIDE_RIGHT), mech.right_arm)
	TEST_ASSERT_NOTEQUAL(left_arm.color, right_arm.color, "A damaged left arm colours the right arm too")
	TEST_ASSERT_EQUAL(right_arm.color, "#00ff00", "An undamaged right arm isn't green")
	var/mutable_appearance/missing = proto.get_part_overlay(proto.get_doll_half("dam_legs", MECH_SIDE_LEFT), null)
	TEST_ASSERT_EQUAL(missing.color, "#444444", "A missing leg isn't greyed out")
	doll.update()
	TEST_ASSERT_EQUAL(length(doll.overlays), 6, "The doll doesn't have a head, body, two arms and two legs")
	qdel(doll)

/// Spotlight and floodlight modes, the hatch from inside by left and right click, the exosuit keeping
/// its facing as people get in and out, and pilots drawn in the right order.
/datum/unit_test/modular_mech_lights_and_hatch

/datum/unit_test/modular_mech_lights_and_hatch/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	mech.power = MECH_POWER_ON
	var/obj/item/mecha_parts/mecha_equipment/spotlight/light = mech.hardpoints[HARDPOINT_HEAD]
	TEST_ASSERT(istype(light), "The combat exosuit has no spotlight")

	// Floodlight: the exosuit lights up all round.
	light.hud_toggle(null)
	TEST_ASSERT(light.lit && mech.light_on && (mech.mecha_flags & LIGHTS_ON), "The floodlight didn't light the exosuit")
	TEST_ASSERT(!light.beam?.light_on, "Floodlight mode threw a beam")
	// Spotlight: a beam thrown ahead instead, following the exosuit round.
	TEST_ASSERT(light.has_hud_alt_control(), "Right-clicking the spotlight's button does nothing")
	light.hud_alt_toggle(null)
	TEST_ASSERT_EQUAL(light.mode, MECH_SPOTLIGHT_BEAM, "The spotlight didn't switch mode")
	TEST_ASSERT(!mech.light_on, "Spotlight mode still lights all round")
	TEST_ASSERT(mech.mecha_flags & LIGHTS_ON, "Spotlight mode doesn't count as the lights being on")
	TEST_ASSERT(light.beam?.light_on, "Spotlight mode threw no beam")
	mech.setDir(EAST)
	TEST_ASSERT(light.beam.x > mech.x && light.beam.y == mech.y, "Facing east, the beam isn't ahead to the east")
	mech.setDir(NORTH)
	TEST_ASSERT(light.beam.y > mech.y && light.beam.x == mech.x, "Turning north, the beam didn't follow")
	TEST_ASSERT_EQUAL(light.get_hud_state_text(), "SPOT", "The HUD doesn't show spotlight mode")
	mech.power_down()
	TEST_ASSERT(!light.lit && !light.beam?.light_on && !mech.light_on, "Powering down left a light on")

	// Hatch from inside: left click opens and closes, right click locks and unlocks.
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	modular_mech_test_click(pilot, mech)
	TEST_ASSERT(mech.hatch_closed, "Left-clicking the exosuit from inside didn't close the hatch")
	modular_mech_test_click(pilot, mech, "right=1")
	TEST_ASSERT(mech.hatch_locked, "Right-clicking the exosuit from inside didn't lock the hatch")
	modular_mech_test_click(pilot, mech, "right=1")
	TEST_ASSERT(!mech.hatch_locked, "Right-clicking again didn't unlock the hatch")
	TEST_ASSERT(mech.hatch_closed, "Unlocking opened the hatch")

	// Getting out leaves it facing the way it was, not south.
	mech.setDir(EAST)
	mech.mob_exit(pilot, TRUE)
	TEST_ASSERT_EQUAL(mech.dir, EAST, "Getting out turned the exosuit round")
	TEST_ASSERT_EQUAL(mech.dir_in, EAST, "Getting in would turn the exosuit round")

	// A pilot's clothes are drawn straight after them, not sorted under the cage.
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/loader = allocate(/obj/vehicle/sealed/mecha/modular/premade/powerloader)
	var/mob/living/carbon/human/driver = allocate_pilot()
	driver.equip_to_slot_or_del(new /obj/item/clothing/under/marine(driver), SLOT_W_UNIFORM)
	driver.equip_to_slot_or_del(new /obj/item/clothing/gloves/marine(driver), SLOT_GLOVES)
	driver.forceMove(loader)
	loader.add_occupant(driver)
	var/list/pilots = loader.get_pilot_overlays(FALSE)
	TEST_ASSERT_EQUAL(length(pilots), 1, "The loader's pilot isn't drawn")
	var/mutable_appearance/drawn = pilots[1]
	// One flat picture, with nothing nested in it to sort under the exosuit's parts.
	TEST_ASSERT(drawn.icon, "The drawn pilot has no picture")
	TEST_ASSERT_EQUAL(length(drawn.overlays), 0, "The drawn pilot still has sub-layers")
	var/icon/flat = icon(drawn.icon)
	var/opaque = 0
	for(var/x in 1 to flat.Width())
		for(var/y in 1 to flat.Height())
			if(flat.GetPixel(x, y))
				opaque++
	TEST_ASSERT(opaque > 100, "The flattened pilot is nearly empty ([opaque] pixels)")
	// Cached: drawing again doesn't flatten again.
	TEST_ASSERT_EQUAL(loader.get_flat_pilot_icon(driver, loader.dir), loader.get_flat_pilot_icon(driver, loader.dir), "The flattened pilot isn't cached")
	loader.remove_occupant(driver)
	TEST_ASSERT(!LAZYACCESS(loader.flat_pilot_cache, REF(driver)), "A pilot who left is still cached")

	// Render sources in a pilot's appearance (the hair-under-hat clipping mask) feed filters
	// rather than being drawn. Flattening one would paint its mask as a solid white box.
	var/list/before = modular_mech_flatten(driver)
	var/icon/white = icon('icons/blanks/32x32.dmi', "nothing")
	white.DrawBox("#ffffff", 1, 1, 32, 32)
	var/image/mask_source = image(white)
	mask_source.render_target = "*test_hair_mask"
	driver.overlays += mask_source
	var/list/after = modular_mech_flatten(driver)
	var/icon/before_south = before[SOUTH]
	var/icon/after_south = after[SOUTH]
	var/unchanged = before_south.Width() == after_south.Width() && before_south.Height() == after_south.Height()
	if(unchanged)
		for(var/x in 1 to before_south.Width())
			for(var/y in 1 to before_south.Height())
				if(before_south.GetPixel(x, y) != after_south.GetPixel(x, y))
					unchanged = FALSE
					break
			if(!unchanged)
				break
	TEST_ASSERT(unchanged, "A render-target mask source is painted as a white box in the flattened pilot")
	driver.overlays -= mask_source

/// Equipment ported from Foundation: the gravitational catapult, the machete, the bulwark shield,
/// the rotary plasma cutter, and the flash's and clamp's one-click controls.
/datum/unit_test/modular_mech_foundation_equipment

/datum/unit_test/modular_mech_foundation_equipment/Run()
	var/turf/corner = run_loc_floor_bottom_left
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat, corner)
	mech.power = MECH_POWER_ON
	mech.setDir(EAST)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	var/obj/item/mecha_parts/mecha_equipment/old_right = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	old_right?.detach(corner)

	// Catapult, single target: lock on, then fling it.
	var/obj/item/mecha_parts/mecha_equipment/gravity_catapult/catapult = new(corner)
	TEST_ASSERT(mech.install_system(catapult, HARDPOINT_LEFT_HAND), "The catapult didn't mount in a hand")
	var/obj/structure/closet/crate/crate = allocate(/obj/structure/closet/crate, locate(corner.x + 1, corner.y, corner.z))
	catapult.action(pilot, crate)
	TEST_ASSERT_EQUAL(catapult.locked, crate, "The catapult didn't lock onto a crate")
	var/turf/start = crate.loc
	catapult.action(pilot, locate(corner.x + 4, corner.y + 3, corner.z))
	TEST_ASSERT_NULL(catapult.locked, "The catapult held on after throwing")
	sleep(1 SECONDS)
	TEST_ASSERT(crate.loc != start, "The catapult didn't throw the crate")
	// Out of the way of the next throw.
	qdel(crate)
	// Area: everything loose around the spot is shoved away from it.
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(catapult.cooldown_key))
	catapult.hud_toggle(null)
	TEST_ASSERT_EQUAL(catapult.mode, MECH_CATAPULT_AREA, "The catapult didn't switch to area mode")
	var/turf/centre = locate(corner.x + 2, corner.y + 2, corner.z)
	var/obj/structure/closet/crate/near = allocate(/obj/structure/closet/crate, locate(corner.x + 3, corner.y + 2, corner.z))
	var/old_dist = get_dist(near, centre)
	TEST_ASSERT(catapult.action(pilot, centre), "The area throw didn't go off")
	sleep(1 SECONDS)
	TEST_ASSERT(get_dist(near, centre) > old_dist, "The area throw didn't push the crate away")
	catapult.detach(corner)

	// Machete: hacks at whoever's next to the exosuit.
	var/obj/item/mecha_parts/mecha_equipment/mech_machete/machete = new(corner)
	TEST_ASSERT(mech.install_system(machete, HARDPOINT_RIGHT_HAND), "The machete didn't mount in a hand")
	var/mob/living/carbon/human/victim = allocate_pilot(locate(corner.x + 1, corner.y, corner.z))
	machete.action(pilot, victim)
	TEST_ASSERT(victim.getBruteLoss() > 0, "The machete didn't hurt anyone")
	TEST_ASSERT(machete.can_hud_toggle(), "The machete has no sweep")

	// Bulwark: always up, power or not, and it slows the exosuit.
	var/delay_before = mech.move_delay
	var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark/bulwark = new(corner)
	TEST_ASSERT(mech.install_system(bulwark, HARDPOINT_LEFT_HAND), "The bulwark didn't mount in a hand")
	TEST_ASSERT(mech.move_delay > delay_before, "The bulwark doesn't slow the exosuit")
	mech.power_down()
	TEST_ASSERT(bulwark.raised && bulwark.covers(EAST), "The bulwark dropped when the power went")
	mech.power = MECH_POWER_ON

	// Rotary plasma cutter: full auto.
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter/rotary/rotary = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter/rotary)
	TEST_ASSERT_EQUAL(rotary.fire_mode, GUN_FIREMODE_AUTOMATIC, "The rotary plasma cutter isn't full auto")

	// Clamp: its button sets down what it's carrying, in front.
	bulwark.detach(corner)
	machete.detach(corner)
	var/obj/item/mecha_parts/mecha_equipment/modular_clamp/clamp = new(corner)
	TEST_ASSERT(mech.install_system(clamp, HARDPOINT_LEFT_HAND), "The clamp didn't mount")
	var/obj/structure/closet/crate/cargo = allocate(/obj/structure/closet/crate)
	cargo.forceMove(clamp)
	clamp.carrying = cargo
	clamp.hud_toggle(pilot)
	TEST_ASSERT_NULL(clamp.carrying, "The clamp's button didn't set its load down")
	TEST_ASSERT(isturf(cargo.loc), "The clamp's load didn't land on the floor")
	mech.remove_occupant(pilot)

/// Exosuit punches hurt people (NTF's own mech melee only hurts objects), through their armour, and
/// knock them back.
/datum/unit_test/modular_mech_punches_hurt

/datum/unit_test/modular_mech_punches_hurt/Run()
	var/turf/corner = run_loc_floor_bottom_left
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat, corner)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	var/mob/living/carbon/human/victim = allocate_pilot(locate(corner.x + 1, corner.y, corner.z))
	var/taken = mech.land_blow(victim, pilot, mech.left_arm.melee_damage)
	TEST_ASSERT(victim.getBruteLoss() > 0, "A punch didn't hurt a person")
	TEST_ASSERT(taken <= mech.left_arm.melee_damage, "A punch did more than the arm's damage")
	sleep(0.5 SECONDS)
	TEST_ASSERT_EQUAL(victim.x, corner.x + 2, "A punch didn't knock the person back")
	// Armour soaks some of it.
	var/mob/living/carbon/human/armoured = allocate_pilot(locate(corner.x, corner.y + 1, corner.z))
	armoured.equip_to_slot_or_del(new /obj/item/clothing/under/marine(armoured), SLOT_W_UNIFORM)
	armoured.equip_to_slot_or_del(new /obj/item/clothing/suit/storage/marine(armoured), SLOT_WEAR_SUIT)
	TEST_ASSERT(armoured.wear_suit, "Couldn't put armour on the test dummy")
	var/mob/living/carbon/human/bare = allocate_pilot(locate(corner.x + 1, corner.y + 1, corner.z))
	pilot.zone_selected = BODY_ZONE_CHEST
	// Compared by what each punch itself did: being knocked into something afterwards adds more.
	var/through_armour = mech.land_blow(armoured, pilot, 30)
	var/unarmoured = mech.land_blow(bare, pilot, 30)
	TEST_ASSERT(through_armour < unarmoured, "Armour didn't soften a punch ([through_armour] vs [unarmoured])")
	mech.remove_occupant(pilot)

/datum/unit_test/modular_mech_loader_bar_and_xenos

/datum/unit_test/modular_mech_loader_bar_and_xenos/Run()
	// The power loader's roll bar is down when the hatch is shut and up when it's open, never both.
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/loader = allocate(/obj/vehicle/sealed/mecha/modular/premade/powerloader)
	var/lowered = loader.get_part_image(loader.body, "_overlay")
	var/raised = loader.get_part_image(loader.body, "_overlay_open")
	TEST_ASSERT(lowered && raised, "The power loader has no roll bar sprites")
	loader.hatch_closed = FALSE
	var/list/drawn = loader.update_overlays()
	TEST_ASSERT((raised in drawn) && !(lowered in drawn), "With the hatch open, the roll bar isn't up")
	loader.hatch_closed = TRUE
	drawn = loader.update_overlays()
	TEST_ASSERT((lowered in drawn) && !(raised in drawn), "With the hatch shut, the roll bar isn't down")
	// Shut or open, the bar is drawn over the pilot, as on Bay.
	var/mob/living/carbon/human/driver = allocate_pilot()
	driver.forceMove(loader)
	loader.add_occupant(driver)
	for(var/closed in list(TRUE, FALSE))
		loader.hatch_closed = closed
		drawn = loader.update_overlays()
		var/list/pilots = loader.get_pilot_overlays(closed)
		TEST_ASSERT(length(pilots), "The power loader's pilot isn't drawn with the hatch [closed ? "shut" : "open"]")
		var/pilot_index = 0
		for(var/i in 1 to length(drawn))
			var/mutable_appearance/piece = drawn[i]
			if(piece.icon == pilots[1]:icon)
				pilot_index = i
		var/bar_index = drawn.Find(closed ? lowered : raised)
		TEST_ASSERT(pilot_index && bar_index > pilot_index, "With the hatch [closed ? "shut" : "open"], the roll bar is drawn under the pilot")
	loader.remove_occupant(driver)
	// No health or battery bars beside it on the squad HUD, damaged or not.
	loader.take_damage(10, BRUTE, MELEE)
	loader.hud_set_mecha_battery()
	var/image/health_bar = loader.hud_list[MACHINE_HEALTH_HUD]
	var/image/battery_bar = loader.hud_list[MACHINE_AMMO_HUD]
	TEST_ASSERT(!health_bar?.icon_state && !battery_bar?.icon_state, "The power loader shows squad HUD bars")
	qdel(loader)

	// Xenos can't walk through an exosuit, even on help intent.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/turf/mech_turf = mech.loc
	var/turf/start = get_step(mech_turf, EAST)
	var/mob/living/carbon/xenomorph/drone/drone = allocate(/mob/living/carbon/xenomorph/drone, start)
	drone.a_intent = INTENT_HELP
	step(drone, WEST)
	TEST_ASSERT_EQUAL(drone.loc, start, "A xeno on help intent walked into the exosuit")
	TEST_ASSERT_EQUAL(mech.loc, mech_turf, "A xeno on help intent swapped places with the exosuit")
	TEST_ASSERT_EQUAL(drone.a_intent, INTENT_HELP, "Bumping the exosuit changed the xeno's intent")
	drone.a_intent = INTENT_HARM
	step(drone, WEST)
	TEST_ASSERT_EQUAL(drone.loc, start, "A xeno on harm intent walked into the exosuit")

/datum/unit_test/modular_mech_open_cockpit_blasts

/// Pilots of every chassis with an open cockpit (and of a sealed one with its hatch open) are caught
/// by an explosion as if they stood in it; a sealed cockpit with its hatch shut keeps it off them.
/datum/unit_test/modular_mech_open_cockpit_blasts/Run()
	var/turf/corner = run_loc_floor_bottom_left
	var/open_chassis = 0
	for(var/obj/vehicle/sealed/mecha/modular/premade/mech_type as anything in subtypesof(/obj/vehicle/sealed/mecha/modular/premade))
		var/obj/vehicle/sealed/mecha/modular/mech = allocate_jumping_mech(mech_type, corner)
		if(mech.body.is_enclosed())
			modular_mech_test_scrap(mech)
			continue
		open_chassis++
		var/mob/living/carbon/human/pilot = mech.occupants[1]
		mech.blast_open_cockpit(EXPLODE_LIGHT)
		var/hurt = pilot.getBruteLoss() + pilot.getFireLoss()
		TEST_ASSERT(hurt >= 30, "The pilot of [mech_type]'s open cockpit took only [hurt] damage from a light explosion")
		modular_mech_test_scrap(mech)
	TEST_ASSERT(open_chassis >= 2, "Only [open_chassis] premade exosuits have open cockpits: the power loader and crawler should")

	var/obj/vehicle/sealed/mecha/modular/premade/combat/combat = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/combat, corner)
	var/mob/living/carbon/human/combat_pilot = combat.occupants[1]
	combat.hatch_closed = TRUE
	combat.blast_open_cockpit(EXPLODE_LIGHT)
	TEST_ASSERT_EQUAL(combat_pilot.getBruteLoss() + combat_pilot.getFireLoss(), 0, "A blast reached the pilot through a shut hatch")
	combat.hatch_closed = FALSE
	combat.blast_open_cockpit(EXPLODE_LIGHT)
	TEST_ASSERT(combat_pilot.getBruteLoss() + combat_pilot.getFireLoss() > 0, "A blast didn't reach the pilot through an open hatch")
	modular_mech_test_scrap(combat)

#endif
