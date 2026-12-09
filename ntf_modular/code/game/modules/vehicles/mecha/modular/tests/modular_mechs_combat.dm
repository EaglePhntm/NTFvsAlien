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
	TEST_ASSERT(pilot in mech.occupants, "Pilot fell out of a locked cockpit")
	TEST_ASSERT(!mech.fall_over(MECH_FLIP_FRONT, "test"), "A toppled exosuit toppled again")

	// Can't move or turn; only weapons work; nobody climbs in.
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.vehicle_move(null, NORTH)
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.vehicle_move(null, EAST)
	TEST_ASSERT_EQUAL(mech.loc, start, "Toppled exosuit moved")
	TEST_ASSERT_EQUAL(mech.dir, NORTH, "Toppled exosuit turned")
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

#endif
