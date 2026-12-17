// Ported from Daedalus. Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/*
 * Modular exosuit tests for left and right arms and legs, limb damage (no hull damage, dropped
 * equipment, limbs blown off), parts without their stock parts, unbolting equipment with a
 * wrench, the hardpoint lock, and one-click on/off equipment.
 */

/// Single arms and legs go on either side; arm pairs and two-in-one legs fill both; mixed limbs work.
/datum/unit_test/modular_mech_limb_sides

/datum/unit_test/modular_mech_limb_sides/Run()
	var/obj/item/mech_part/chassis/combat/body = allocate(/obj/item/mech_part/chassis/combat)
	body.prebuild()
	var/obj/vehicle/sealed/mecha/modular/mech = body.deploy_chassis(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/mechanic = allocate_pilot()

	// Aiming picks the side.
	var/obj/item/mech_part/arms/combat/right_arm = allocate(/obj/item/mech_part/arms/combat)
	right_arm.prebuild()
	mechanic.zone_selected = BODY_ZONE_R_ARM
	TEST_ASSERT_EQUAL(mech.pick_limb_side(right_arm, mechanic), MECH_SIDE_RIGHT, "Aiming at the right arm didn't pick the right side")
	mechanic.zone_selected = BODY_ZONE_PRECISE_L_HAND
	TEST_ASSERT_EQUAL(mech.pick_limb_side(right_arm, mechanic), MECH_SIDE_LEFT, "Aiming at the left hand didn't pick the left side")
	TEST_ASSERT(mech.install_part(right_arm, FALSE, MECH_SIDE_RIGHT), "Single arm didn't go on the right")
	mech.refresh_parts()
	TEST_ASSERT_EQUAL(mech.right_arm, right_arm, "Right arm slot is empty")
	TEST_ASSERT_NULL(mech.left_arm, "Single arm filled the left side too")
	TEST_ASSERT(HARDPOINT_RIGHT_HAND in mech.hardpoints, "Right arm gave no right hand")
	TEST_ASSERT(!(HARDPOINT_LEFT_HAND in mech.hardpoints), "Right arm gave a left hand")
	TEST_ASSERT_EQUAL(right_arm.get_mech_state(), "combat_arm_right", "Right arm is drawn with the wrong sprite")
	TEST_ASSERT_NOTNULL(right_arm.get_mech_image(), "Right arm has no sprite on the exosuit")

	// That side is taken now; with one side left, a leg-zone aim at an arm just uses the free side.
	mechanic.zone_selected = BODY_ZONE_R_ARM
	var/obj/item/mech_part/arms/light/left_arm = allocate(/obj/item/mech_part/arms/light)
	left_arm.prebuild()
	TEST_ASSERT_NULL(mech.pick_limb_side(left_arm, mechanic), "Picked a side that already has an arm")
	mechanic.zone_selected = BODY_ZONE_CHEST
	TEST_ASSERT_EQUAL(mech.pick_limb_side(left_arm, mechanic), MECH_SIDE_LEFT, "Didn't use the only free side")
	TEST_ASSERT(!right_arm.paired && !left_arm.paired, "Arms come as a pair")

	// Two different arms: both hands, the stronger one punches.
	TEST_ASSERT(mech.install_part(left_arm, FALSE, MECH_SIDE_LEFT), "Second single arm didn't go on the left")
	mech.refresh_parts()
	TEST_ASSERT((HARDPOINT_LEFT_HAND in mech.hardpoints) && (HARDPOINT_RIGHT_HAND in mech.hardpoints), "Two single arms don't give two hands")
	TEST_ASSERT_EQUAL(mech.force, max(left_arm.melee_damage, right_arm.melee_damage), "Mixed arms don't punch with the stronger arm")
	TEST_ASSERT_EQUAL(mech.get_arm_for_hand(HARDPOINT_LEFT_HAND), left_arm, "Left hand isn't on the left arm")

	// No legs: it can't move. (No sensors either: they're not needed to walk.)
	mech.power = MECH_POWER_ON
	mech.construction_state = MECHA_LOCKED
	var/turf/start = get_turf(mech)
	mech.vehicle_move(null, EAST)
	TEST_ASSERT_EQUAL(get_turf(mech), start, "Legless exosuit moved")
	TEST_ASSERT_EQUAL(mech.get_stability(), MECH_MAX_STABILITY, "Legless exosuit isn't resting steady on the ground")

	// One leg: it hops, slowly and unsteadily.
	var/obj/item/mech_part/legs/combat/left_leg = allocate(/obj/item/mech_part/legs/combat)
	left_leg.prebuild()
	TEST_ASSERT(mech.install_part(left_leg, FALSE, MECH_SIDE_LEFT), "Single leg didn't fit")
	mech.refresh_parts()
	TEST_ASSERT_NULL(mech.right_leg, "Single leg filled both sides")
	TEST_ASSERT_EQUAL(mech.get_working_leg_sides(), 1, "One leg counted as two")
	TEST_ASSERT_EQUAL(mech.move_delay, left_leg.get_move_delay() * 3, "One-legged exosuit isn't slowed to a hop")
	TEST_ASSERT(!mech.allow_diagonal_movement, "One-legged exosuit can move diagonally")
	TEST_ASSERT(mech.get_stability() < left_leg.stability, "One leg is as steady as two")
	TEST_ASSERT_NOTNULL(left_leg.get_mech_image(), "Single leg has no sprite on the exosuit")
	var/icon/half = get_modular_mech_half_icon(left_leg.on_mech_icon, left_leg.get_mech_state(), MECH_SIDE_LEFT)
	TEST_ASSERT_NOTNULL(half, "No half sprite for a single leg")
	for(var/i in 1 to 2) // Turn, then hop.
		COOLDOWN_RESET(mech, cooldown_vehicle_move)
		mech.vehicle_move(null, EAST)
	TEST_ASSERT_NOTEQUAL(get_turf(mech), start, "One-legged, headless exosuit can't hop")
	TEST_ASSERT_NULL(mech.scanmod, "Headless exosuit kept the stand-in scanning module after moving")

	// A different leg on the other side: walks at the slower leg's pace.
	var/obj/item/mech_part/legs/heavy/right_leg = allocate(/obj/item/mech_part/legs/heavy)
	right_leg.prebuild()
	TEST_ASSERT(mech.install_part(right_leg, FALSE, MECH_SIDE_RIGHT), "Second single leg didn't fit")
	mech.refresh_parts()
	TEST_ASSERT_EQUAL(mech.get_working_leg_sides(), 2, "Two single legs don't count as two")
	TEST_ASSERT_EQUAL(mech.move_delay, max(left_leg.get_move_delay(), right_leg.get_move_delay()), "Mixed legs don't go at the slower leg's pace")
	TEST_ASSERT_EQUAL(mech.zone_to_limb(BODY_ZONE_R_LEG), right_leg, "A hit on the right leg doesn't land on the right leg")

	// Ordinary legs come singly; quadlegs and tracks are two-in-one and need both sides.
	TEST_ASSERT(!left_leg.paired && !right_leg.paired, "Ordinary legs come as a pair")
	TEST_ASSERT(quad_type_paired(/obj/item/mech_part/legs/spider) && quad_type_paired(/obj/item/mech_part/legs/tracks), "Quadlegs or tracks aren't two-in-one")
	mech.remove_part(right_leg, run_loc_floor_bottom_left)
	var/obj/item/mech_part/legs/spider/quad = allocate(/obj/item/mech_part/legs/spider)
	TEST_ASSERT(!mech.install_part(quad), "Quadlegs fitted with one side taken")
	mech.remove_part(left_leg, run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(left_leg.side, "Removed leg still thinks it's on a side")
	TEST_ASSERT(mech.install_part(quad), "Quadlegs didn't fit an empty exosuit")
	TEST_ASSERT(mech.left_leg == quad && mech.right_leg == quad, "Quadlegs don't fill both sides")
	TEST_ASSERT_EQUAL(length(mech.get_leg_parts()), 1, "Quadlegs counted twice")

/// TRUE if parts of `part_type` are two-in-one.
/datum/unit_test/modular_mech_limb_sides/proc/quad_type_paired(part_type)
	var/obj/item/mech_part/part = allocate(part_type)
	return part.paired

/// Parts go on without their stock parts, and just don't do that part's job.
/datum/unit_test/modular_mech_parts_without_subparts

/datum/unit_test/modular_mech_parts_without_subparts/Run()
	var/obj/item/mech_part/chassis/light/body = allocate(/obj/item/mech_part/chassis/light)
	// No cell: still deploys.
	var/obj/vehicle/sealed/mecha/modular/mech = body.deploy_chassis(run_loc_floor_bottom_left)
	TEST_ASSERT_NOTNULL(mech, "A chassis with no stock parts didn't deploy")
	TEST_ASSERT_NULL(mech.cell, "Exosuit has a cell from nowhere")
	var/obj/item/mech_part/legs/spider/legs = allocate(/obj/item/mech_part/legs/spider)
	var/obj/item/mech_part/arms/light/arms = allocate(/obj/item/mech_part/arms/light)
	var/obj/item/mech_part/sensors/light/head = allocate(/obj/item/mech_part/sensors/light)
	TEST_ASSERT(mech.install_part(legs) && mech.install_part(arms) && mech.install_part(head), "Parts without stock parts didn't fit")
	mech.refresh_parts()
	// Arms, legs and sensors need nothing fitted to work.
	TEST_ASSERT_EQUAL(mech.get_working_leg_sides(), 2, "Bare legs don't work")
	TEST_ASSERT(mech.has_working_arm(), "Bare arms don't work")
	TEST_ASSERT(head.is_functional(), "Bare sensors don't work")
	// The chassis still needs its cell.
	var/mob/living/carbon/human/viewer = allocate_pilot()
	TEST_ASSERT(findtext("[mech.examine(viewer).Join()]", "missing"), "Examine doesn't say the chassis is missing its cell")

/// Hits on arms, legs and sensors spare the hull. Wrecked limbs drop their equipment; keep hitting
/// them and they're blown off.
/datum/unit_test/modular_mech_limb_damage

/datum/unit_test/modular_mech_limb_damage/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = new(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/laser = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	var/obj/item/mecha_parts/mecha_equipment/light = mech.hardpoints[HARDPOINT_HEAD]
	TEST_ASSERT_NOTNULL(laser, "Combat premade has nothing in its right hand")
	var/hull = mech.obj_integrity

	// Head: sensors only.
	mech.pending_hit_zone = BODY_ZONE_HEAD
	mech.take_damage(15, BRUTE, MELEE)
	TEST_ASSERT(mech.head.get_total_damage() > 0, "Head hit missed the sensors")
	TEST_ASSERT_EQUAL(mech.obj_integrity, hull, "Head hit damaged the hull")

	// Wreck the right arm: its hand's equipment falls off and won't take more. The left arm is fine.
	var/obj/item/mech_part/arms/arms = mech.right_arm
	var/obj/item/mech_part/arms/other_arm = mech.left_arm
	for(var/i in 1 to 30)
		if(arms.is_wrecked())
			break
		mech.pending_hit_zone = BODY_ZONE_R_ARM
		mech.take_damage(20, BRUTE, MELEE)
	TEST_ASSERT(arms.is_wrecked(), "Right arm never wrecked")
	TEST_ASSERT(!other_arm.is_wrecked(), "Hits on the right arm wrecked the left one")
	TEST_ASSERT_EQUAL(mech.obj_integrity, hull, "Arm hits damaged the hull")
	TEST_ASSERT_NULL(mech.hardpoints[HARDPOINT_RIGHT_HAND], "Wrecked arm kept its equipment")
	TEST_ASSERT(isturf(laser.loc), "Equipment from the wrecked arm didn't fall to the floor")
	TEST_ASSERT(!(HARDPOINT_RIGHT_HAND in mech.get_free_hardpoints_for(laser)), "A wrecked arm takes new equipment")
	TEST_ASSERT_EQUAL(mech.hardpoints[HARDPOINT_HEAD], light, "Wrecking the arms dropped the sensors' equipment")

	// Keep shooting the wreck: the arm comes off. Still no hull damage.
	for(var/i in 1 to 30)
		if(arms.owner != mech)
			break
		mech.pending_hit_zone = BODY_ZONE_R_ARM
		mech.take_damage(20, BRUTE, MELEE)
	TEST_ASSERT_NULL(arms.owner, "Wrecked arm was never shot off")
	TEST_ASSERT_NULL(mech.right_arm, "Shot-off arm still fitted")
	TEST_ASSERT_EQUAL(mech.left_arm, other_arm, "Shooting off the right arm took the left one too")
	TEST_ASSERT_EQUAL(arms.loc, get_turf(mech), "Shot-off arm didn't drop straight to the ground under the exosuit")
	TEST_ASSERT_EQUAL(mech.obj_integrity, hull, "Shooting the arm off damaged the hull")

	// With the arm gone, a hit there lands on the chassis and the hull.
	mech.pending_hit_zone = BODY_ZONE_R_ARM
	mech.take_damage(20, BRUTE, MELEE)
	TEST_ASSERT(mech.obj_integrity < hull, "A hit where the arms were didn't reach the hull")

	// Repairing a wrecked part clears its progress towards being shot off.
	var/obj/item/mech_part/sensors/head = mech.head
	head.take_part_damage(head.max_damage * 2, BRUTE)
	head.sever_damage = 5
	head.repair_part_damage(head.max_damage, BRUTE)
	TEST_ASSERT_EQUAL(head.sever_damage, 0, "Repaired part is still half shot off")

/// Equipment can be unbolted from outside with a wrench, unless the pilot locks the hardpoints.
/datum/unit_test/modular_mech_wrench_and_lock

/datum/unit_test/modular_mech_wrench_and_lock/Run()
	var/obj/item/mech_part/chassis/heavy/body = allocate(/obj/item/mech_part/chassis/heavy)
	body.prebuild()
	var/obj/vehicle/sealed/mecha/modular/mech = body.deploy_chassis(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator = new(run_loc_floor_bottom_left)
	TEST_ASSERT(mech.install_system(generator, HARDPOINT_BACK), "Couldn't mount the shield generator")
	mech.construction_state = MECHA_LOCKED
	var/mob/living/carbon/human/thief = allocate_pilot()
	thief.forceMove(get_step(mech, EAST))
	var/obj/item/tool/wrench/wrench = allocate(/obj/item/tool/wrench)
	thief.put_in_hands(wrench)

	// Locked: the wrench gets nowhere.
	TEST_ASSERT(!mech.set_hardpoints_locked(TRUE, null), "Locked the hardpoints with the power off")
	mech.power = MECH_POWER_ON
	TEST_ASSERT(mech.set_hardpoints_locked(TRUE, null), "Couldn't lock the hardpoints")
	mech.wrench_act(thief, wrench)
	TEST_ASSERT_EQUAL(generator.chassis, mech, "Equipment came off locked hardpoints")

	// Locked hardpoints refuse new equipment too.
	var/obj/item/mecha_parts/mecha_equipment/spotlight/new_light = allocate(/obj/item/mecha_parts/mecha_equipment/spotlight)
	thief.put_in_hands(new_light)
	TEST_ASSERT(!mech.try_mount_from(new_light, thief), "Mounted equipment on locked hardpoints")
	thief.dropItemToGround(new_light) // Free a hand for what comes off next.

	// Unlocked: it comes off into the thief's hands.
	mech.set_hardpoints_locked(FALSE, null)
	mech.wrench_act(thief, wrench)
	TEST_ASSERT_NULL(generator.chassis, "Wrench didn't unbolt the equipment")
	TEST_ASSERT_NULL(mech.hardpoints[HARDPOINT_BACK], "Back hardpoint still holds the unbolted equipment")
	TEST_ASSERT(generator.loc == thief, "Unbolted equipment isn't in the user's hands")

	// With the maintenance panel unlocked, the wrench works the panel bolts instead.
	mech.install_system(generator, HARDPOINT_BACK)
	mech.construction_state = MECHA_SECURE_BOLTS
	mech.wrench_act(thief, wrench)
	TEST_ASSERT_EQUAL(mech.construction_state, MECHA_LOOSE_BOLTS, "Wrench didn't loosen the panel bolts")
	TEST_ASSERT_EQUAL(generator.chassis, mech, "Loosening the panel bolts unbolted equipment")

	// The HUD has a button for it.
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.build_hud()
	var/atom/movable/screen/modular_mech/toggle/hardpoint_lock/lock_button = locate() in mech.hud_elements
	TEST_ASSERT_NOTNULL(lock_button, "No hardpoint lock button on the HUD")
	lock_button.on_click(pilot, list())
	TEST_ASSERT(mech.hardpoints_locked, "Hardpoint lock button didn't lock")
	TEST_ASSERT(lock_button.is_on(), "Hardpoint lock button doesn't show as on")

	// The lock is electric: losing power releases it, and it won't engage again without power.
	var/drain_before = mech.get_passive_drain()
	mech.set_hardpoints_locked(FALSE, null)
	TEST_ASSERT_EQUAL(mech.get_passive_drain(), drain_before, "The hardpoint lock draws power")
	mech.set_hardpoints_locked(TRUE, null)
	mech.power_down()
	TEST_ASSERT(!mech.hardpoints_locked, "Hardpoint lock held with the power off")
	TEST_ASSERT(!lock_button.is_on(), "Hardpoint lock button shows as on with the power off")
	lock_button.on_click(pilot, list())
	TEST_ASSERT(!mech.hardpoints_locked, "Hardpoint lock engaged with the power off")
	mech.remove_occupant(pilot)

/// On/off equipment switches with one click on its HUD button, without selecting it first.
/datum/unit_test/modular_mech_instant_toggle

/datum/unit_test/modular_mech_instant_toggle/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.build_hud()
	var/obj/item/mecha_parts/mecha_equipment/spotlight/light = mech.hardpoints[HARDPOINT_HEAD]
	var/atom/movable/screen/modular_mech/hardpoint/head_box = mech.hud_hardpoint_buttons[HARDPOINT_HEAD]
	TEST_ASSERT(light.hud_instant_toggle(), "Spotlight isn't a one-click switch")
	head_box.on_click(pilot, list())
	sleep(1)
	TEST_ASSERT(light.lit, "One click didn't switch the spotlight on")
	TEST_ASSERT_NULL(mech.selected_hardpoint, "Switching the spotlight selected its hardpoint")
	head_box.on_click(pilot, list())
	sleep(1)
	TEST_ASSERT(!light.lit, "A second click didn't switch the spotlight off")
	// Weapons still select first.
	var/atom/movable/screen/modular_mech/hardpoint/shoulder_box = mech.hud_hardpoint_buttons[HARDPOINT_LEFT_SHOULDER]
	shoulder_box.on_click(pilot, list())
	TEST_ASSERT_EQUAL(mech.selected_hardpoint, HARDPOINT_LEFT_SHOULDER, "Clicking a weapon didn't select it")

/// Shots aimed where a limb is missing usually go straight through; aimed at a fitted part they hit.
/datum/unit_test/modular_mech_missing_limb_misses

/datum/unit_test/modular_mech_missing_limb_misses/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	mech.remove_part(mech.left_arm, run_loc_floor_bottom_left)
	mech.remove_part(mech.right_arm, run_loc_floor_bottom_left)
	var/turf/here = get_turf(mech)
	var/atom/movable/projectile/shot = allocate(/atom/movable/projectile, here)
	shot.generate_bullet(GLOB.ammo_list[/datum/ammo/energy/lasgun/marine])
	shot.distance_travelled = 0 // Point blank: only the part's own miss chance applies.

	var/passed_through = 0
	for(var/i in 1 to 100)
		shot.def_zone = BODY_ZONE_L_ARM
		if(!mech.roll_hit_zone(shot))
			passed_through++
	TEST_ASSERT(passed_through >= 65, "Shots at a missing arm only went through [passed_through] times in 100")
	TEST_ASSERT(passed_through < 100, "Shots at a missing arm never strayed onto the rest of the exosuit")

	for(var/i in 1 to 50)
		shot.def_zone = BODY_ZONE_CHEST
		TEST_ASSERT_NOTNULL(mech.roll_hit_zone(shot), "A shot at the chassis went through")
		shot.def_zone = BODY_ZONE_R_LEG
		TEST_ASSERT_NOTNULL(mech.roll_hit_zone(shot), "A shot at fitted legs went through")
		// Strays only land on parts that are there.
		shot.def_zone = BODY_ZONE_HEAD
		var/zone = mech.roll_hit_zone(shot)
		TEST_ASSERT(zone != BODY_ZONE_L_ARM && zone != BODY_ZONE_R_ARM, "A stray shot hit an arm that isn't there")
	TEST_ASSERT(mech.is_missing_limb_zone(BODY_ZONE_L_ARM), "A missing arm's zone doesn't count as missing")
	TEST_ASSERT(!mech.is_missing_limb_zone(BODY_ZONE_CHEST), "The chassis counts as missing")

/// Left clicks punch with the left arm, right clicks with the right.
/datum/unit_test/modular_mech_punching_arm

/datum/unit_test/modular_mech_punching_arm/Run()
	var/obj/item/mech_part/chassis/combat/body = allocate(/obj/item/mech_part/chassis/combat)
	body.prebuild()
	var/obj/vehicle/sealed/mecha/modular/mech = body.deploy_chassis(run_loc_floor_bottom_left)
	var/obj/item/mech_part/arms/heavy/right_arm = allocate(/obj/item/mech_part/arms/heavy)
	right_arm.prebuild()
	mech.install_part(right_arm, FALSE, MECH_SIDE_RIGHT)
	mech.refresh_parts()
	mech.construction_state = MECHA_LOCKED
	mech.power = MECH_POWER_ON
	mech.setDir(NORTH)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)

	TEST_ASSERT_NULL(mech.get_punching_arm(list()), "Left click punches with an arm the exosuit doesn't have")
	TEST_ASSERT_EQUAL(mech.get_punching_arm(list(RIGHT_CLICK = "1")), right_arm, "Right click doesn't punch with the right arm")

	var/obj/structure/closet/crate/crate = allocate(/obj/structure/closet/crate, get_step(mech, NORTH))
	var/full = crate.obj_integrity
	modular_mech_test_click(pilot, crate)
	sleep(right_arm.get_action_delay() + 2)
	TEST_ASSERT_EQUAL(crate.obj_integrity, full, "Left click punched with no left arm")
	TEST_ASSERT_NULL(mech.punching_hand, "Punching hand stuck after the click")

	// Telegraphed: the blow lands after the arm's wind-up, not on the click.
	modular_mech_test_click(pilot, crate, "right=1;button=right")
	TEST_ASSERT(mech.punch_winding_up, "Right click didn't wind up a punch")
	TEST_ASSERT_EQUAL(crate.obj_integrity, full, "The punch landed with no wind-up")
	// More clicks during the wind-up neither start another punch nor cancel this one.
	modular_mech_test_click(pilot, crate, "right=1;button=right")
	sleep(right_arm.get_action_delay() + 2)
	TEST_ASSERT(!mech.punch_winding_up, "Wind-up never finished")
	TEST_ASSERT(QDELETED(crate) || crate.obj_integrity < full, "Right click didn't punch with the right arm")
	TEST_ASSERT_EQUAL(mech.force, right_arm.melee_damage, "Punch force wasn't restored after the punch")

	// A target that steps out of reach during the wind-up is missed.
	var/obj/structure/closet/crate/dodger = allocate(/obj/structure/closet/crate, get_step(mech, NORTH))
	if(!QDELETED(crate))
		qdel(crate)
	var/dodger_full = dodger.obj_integrity
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_MELEE_ATTACK)
	INVOKE_ASYNC(mech, TYPE_PROC_REF(/obj/vehicle/sealed/mecha/modular, wind_up_punch), pilot, dodger, HARDPOINT_RIGHT_HAND)
	sleep(1)
	dodger.forceMove(get_step(dodger, NORTH))
	sleep(right_arm.get_action_delay() + 2)
	TEST_ASSERT_EQUAL(dodger.obj_integrity, dodger_full, "A target that moved away was still hit")

	// Smashing into an obstacle (the smash setting) winds up a punch; repeated bumps don't cancel it.
	var/obj/structure/closet/crate/wall_crate = allocate(/obj/structure/closet/crate, get_step(mech, NORTH))
	wall_crate.anchored = TRUE // Unpushable, like a wall.
	var/wall_full = wall_crate.obj_integrity
	mech.bumpsmash = TRUE
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_MELEE_ATTACK)
	mech.Bump(wall_crate)
	TEST_ASSERT(mech.punch_winding_up, "Bumping with smash on didn't wind up a punch")
	for(var/i in 1 to 5)
		mech.Bump(wall_crate)
		sleep(1)
	sleep(right_arm.get_action_delay() + 2)
	TEST_ASSERT(QDELETED(wall_crate) || wall_crate.obj_integrity < wall_full, "Held-down smash never landed: the bumps cancelled it")
	mech.remove_occupant(pilot)

/// The settings menu's options: melee arm, hotkeys, auto-reload, safe hands on exit, low-power alarm.
/datum/unit_test/modular_mech_settings

/datum/unit_test/modular_mech_settings/Run()
	// Melee arm modes, on an exosuit with two different single arms.
	var/obj/item/mech_part/chassis/combat/body = allocate(/obj/item/mech_part/chassis/combat)
	body.prebuild()
	var/obj/vehicle/sealed/mecha/modular/brawler = body.deploy_chassis(run_loc_floor_bottom_left)
	var/obj/item/mech_part/arms/combat/weak_arm = allocate(/obj/item/mech_part/arms/combat)
	var/obj/item/mech_part/arms/heavy/strong_arm = allocate(/obj/item/mech_part/arms/heavy)
	weak_arm.prebuild()
	strong_arm.prebuild()
	brawler.install_part(weak_arm, FALSE, MECH_SIDE_LEFT)
	brawler.install_part(strong_arm, FALSE, MECH_SIDE_RIGHT)
	brawler.refresh_parts()
	var/list/left_click = list()
	var/list/right_click = list(RIGHT_CLICK = "1")
	TEST_ASSERT_EQUAL(brawler.get_punching_arm(left_click), weak_arm, "By button: left click isn't the left arm")
	TEST_ASSERT_EQUAL(brawler.get_punching_arm(right_click), strong_arm, "By button: right click isn't the right arm")
	brawler.melee_arm_mode = MECH_MELEE_LEFT
	TEST_ASSERT_EQUAL(brawler.get_punching_arm(right_click), weak_arm, "Left arm only: right click used the right arm")
	brawler.melee_arm_mode = MECH_MELEE_RIGHT
	TEST_ASSERT_EQUAL(brawler.get_punching_arm(left_click), strong_arm, "Right arm only: left click used the left arm")
	brawler.melee_arm_mode = MECH_MELEE_STRONGEST
	TEST_ASSERT_EQUAL(brawler.get_punching_arm(left_click), strong_arm, "Strongest arm: didn't pick the heavy arm")
	brawler.melee_arm_mode = MECH_MELEE_ALTERNATE
	var/first = brawler.get_punching_hand(left_click)
	brawler.note_punch(first)
	TEST_ASSERT_NOTEQUAL(brawler.get_punching_hand(left_click), first, "Taking turns: the same arm punched twice")
	brawler.reset_settings()
	TEST_ASSERT_EQUAL(brawler.melee_arm_mode, MECH_MELEE_BUTTON, "Defaults didn't restore the melee setting")

	// Hotkeys, on an exosuit with a rifle in its right hand and a grenade launcher on a shoulder.
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.build_hud()
	TEST_ASSERT_NOTNULL(locate(/atom/movable/screen/modular_mech/settings) in mech.hud_elements, "No settings button on the HUD")
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/rifle = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/launcher = mech.hardpoints[HARDPOINT_LEFT_SHOULDER]
	rifle.projectiles = 0
	launcher.projectiles = 0

	TEST_ASSERT(mech.bind_hotkey("r", "reload_right", pilot), "Couldn't bind a hotkey")
	TEST_ASSERT_EQUAL(mech.hotkeys["R"], "reload_right", "Hotkey wasn't stored by its key")
	TEST_ASSERT(mech.handle_hotkey(pilot, "R"), "Bound hotkey did nothing")
	TEST_ASSERT(rifle.projectiles > 0, "Reload hotkey didn't reload the right hand")
	TEST_ASSERT_EQUAL(launcher.projectiles, 0, "Reload hotkey touched a shoulder weapon")
	for(var/action in GLOB.modular_mech_hotkey_actions)
		TEST_ASSERT(!findtext(action, "shoulder") && !findtext(action, "aim") && !findtext(action, "fire"), "Hotkey action [action] works shoulder weapons")

	// Binding by pressing a key; the press binds instead of running anything.
	mech.start_hotkey_capture(pilot, "power")
	mech.handle_hotkey(pilot, "P")
	TEST_ASSERT_EQUAL(mech.hotkeys["P"], "power", "Pressing a key while binding didn't bind it")
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_ON, "The key being bound also ran its action")
	mech.bind_hotkey("O", "power", pilot)
	TEST_ASSERT(!mech.hotkeys["P"] && mech.hotkeys["O"] == "power", "Rebinding an action left its old key")
	mech.start_hotkey_capture(pilot, "power")
	mech.handle_hotkey(pilot, "Back")
	TEST_ASSERT_NULL(mech.get_hotkey("power"), "Backspace didn't clear the hotkey")
	mech.handle_hotkey(pilot, "Q")
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_ON, "An unbound key did something")

	// Hotkeys and settings stay with the exosuit, not the pilot.
	mech.bind_hotkey("H", "hatch", pilot)
	var/mob/living/carbon/human/second_pilot = allocate_pilot()
	mech.remove_occupant(pilot)
	second_pilot.forceMove(mech)
	mech.add_occupant(second_pilot)
	var/hatch_was = mech.hatch_closed
	mech.handle_hotkey(second_pilot, "H")
	TEST_ASSERT_NOTEQUAL(mech.hatch_closed, hatch_was, "The next pilot can't use the exosuit's hotkeys")

	// Auto-reload: needs power, and loads after a short delay.
	launcher.projectiles = initial(launcher.projectiles) // Only the rifle is empty.
	rifle.projectiles = 0
	mech.auto_reload_weapons()
	TEST_ASSERT_EQUAL(rifle.projectiles, 0, "Weapons reloaded with auto-reload off")
	mech.auto_reload = TRUE
	mech.power = MECH_POWER_OFF
	mech.auto_reload_weapons()
	TEST_ASSERT(!(rifle in mech.auto_reloading), "Auto-reload started with the power off")
	mech.power = MECH_POWER_ON
	mech.auto_reload_weapons()
	TEST_ASSERT_EQUAL(rifle.projectiles, 0, "Auto-reload loaded instantly instead of after a delay")
	mech.auto_reload_weapons()
	TEST_ASSERT_EQUAL(length(mech.auto_reloading), 1, "Auto-reload started twice on the same weapon")
	sleep(2 SECONDS)
	TEST_ASSERT(rifle.projectiles > 0, "Auto-reload didn't reload an empty weapon")
	// Power lost mid-reload: nothing loads.
	rifle.projectiles = 0
	mech.auto_reload_weapons()
	mech.power = MECH_POWER_OFF
	sleep(2 SECONDS)
	TEST_ASSERT_EQUAL(rifle.projectiles, 0, "Auto-reload finished with the power off")
	mech.power = MECH_POWER_ON

	// Auto hatch: needs power, closes after a short delay.
	mech.auto_close_hatch = TRUE
	mech.set_hatch(FALSE, null)
	mech.power = MECH_POWER_OFF
	mech.schedule_auto_close(second_pilot)
	sleep(2 SECONDS)
	TEST_ASSERT(!mech.hatch_closed, "Auto hatch closed with the power off")
	mech.power = MECH_POWER_ON
	mech.schedule_auto_close(second_pilot)
	TEST_ASSERT(!mech.hatch_closed, "Auto hatch closed instantly instead of after a delay")
	sleep(2 SECONDS)
	TEST_ASSERT(mech.hatch_closed, "Auto hatch didn't close the hatch")
	mech.auto_close_hatch = FALSE

	// Safe hands on exit.
	mech.set_hand_armed(HARDPOINT_RIGHT_HAND, TRUE, null)
	mech.remove_occupant(second_pilot)
	TEST_ASSERT(!mech.armed_hands[HARDPOINT_RIGHT_HAND], "Hands stayed armed after the pilot left")

	// Low-power alarm.
	second_pilot.forceMove(mech)
	mech.add_occupant(second_pilot)
	mech.power = MECH_POWER_ON
	mech.cell.charge = mech.cell.maxcharge * 0.1
	mech.check_low_power()
	TEST_ASSERT(mech.low_power_warned, "No low-power alarm at 10% charge")
	mech.cell.charge = mech.cell.maxcharge
	mech.check_low_power()
	TEST_ASSERT(!mech.low_power_warned, "Low-power alarm didn't reset after recharging")

	// Spotlight colour, hue and brightness set the exosuit's light.
	mech.set_spotlight_color("#ff0000")
	TEST_ASSERT_EQUAL(lowertext(mech.light_color), "#ff0000", "Spotlight colour didn't reach the light")
	mech.shift_spotlight_hue(4) // 120 degrees: red to green.
	var/list/shifted = rgb2num(mech.light_color)
	TEST_ASSERT(shifted[2] > shifted[1], "Turning red's hue by 120 degrees didn't make it greener ([mech.light_color])")
	mech.reset_spotlight_settings()
	mech.shift_spotlight_hue(-2)
	TEST_ASSERT_NOTEQUAL(lowertext(mech.light_color), "#ffffff", "Hue does nothing to a white light")
	TEST_ASSERT_EQUAL(mech.spotlight_hue, -60, "Hue didn't turn back")
	for(var/i in 1 to 6)
		mech.shift_spotlight_hue(1)
	TEST_ASSERT(mech.spotlight_hue > -180 && mech.spotlight_hue <= 180, "Hue ran past a full turn ([mech.spotlight_hue])")
	var/dim_range = mech.light_range
	mech.cycle_spotlight_brightness() // 100 -> 150
	TEST_ASSERT_EQUAL(mech.spotlight_brightness, 150, "Brightness didn't step up")
	TEST_ASSERT_EQUAL(mech.light_power, 1.5, "Brightness didn't reach the light")
	TEST_ASSERT(mech.light_range > dim_range, "A brighter spotlight doesn't reach further")
	mech.reset_settings()
	TEST_ASSERT(mech.spotlight_brightness == 100 && !mech.spotlight_hue && lowertext(mech.light_color) == "#ffffff", "Defaults didn't reset the spotlight")
	mech.remove_occupant(second_pilot)

/// Maintenance takes a screwdriver (no ID), equipment bolts on with the panel shut, the exosuit
/// stays on when the pilot leaves, and the shields draw and block the way they should.
/datum/unit_test/modular_mech_access_and_shields

/datum/unit_test/modular_mech_access_and_shields/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/mechanic = allocate_pilot()
	mechanic.forceMove(get_step(mech, EAST))

	// Screwdriver, no access.
	var/obj/item/card/id/id = allocate(/obj/item/card/id)
	mechanic.put_in_hands(id)
	id.melee_attack_chain(mechanic, mech)
	TEST_ASSERT_EQUAL(mech.construction_state, MECHA_LOCKED, "An ID swipe changed the maintenance lock")
	mechanic.dropItemToGround(id)
	var/obj/item/tool/screwdriver/screwdriver = allocate(/obj/item/tool/screwdriver)
	mechanic.put_in_hands(screwdriver)
	mech.screwdriver_act(mechanic, screwdriver)
	TEST_ASSERT_EQUAL(mech.construction_state, MECHA_SECURE_BOLTS, "Screwdriver didn't unlock maintenance")
	mech.screwdriver_act(mechanic, screwdriver)
	TEST_ASSERT_EQUAL(mech.construction_state, MECHA_LOCKED, "Screwdriver didn't lock maintenance")
	mechanic.dropItemToGround(screwdriver)

	// Equipment bolts on with the panel shut.
	var/obj/item/mecha_parts/mecha_equipment/spotlight/old_light = mech.hardpoints[HARDPOINT_HEAD]
	old_light?.detach(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/spotlight/light = allocate(/obj/item/mecha_parts/mecha_equipment/spotlight)
	mechanic.put_in_hands(light)
	TEST_ASSERT(mech.try_mount_from(light, mechanic), "Couldn't bolt equipment on with the maintenance panel shut")
	TEST_ASSERT_EQUAL(light.chassis, mech, "Bolted-on equipment isn't on the exosuit")

	// Getting out leaves it running.
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.mob_exit(pilot)
	TEST_ASSERT(!(pilot in mech.occupants), "Pilot didn't get out")
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_ON, "Exosuit powered down when the pilot got out")

	// Ballistic shield: front, front corners and its own hand's side; no paint.
	var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/shield = mech.hardpoints[HARDPOINT_LEFT_HAND]
	TEST_ASSERT(istype(shield), "Heavy exosuit has no ballistic shield in its left hand")
	TEST_ASSERT(shield.set_raised(TRUE), "Couldn't raise the ballistic shield")
	mech.setDir(NORTH)
	TEST_ASSERT(shield.covers(NORTH) && shield.covers(NORTHEAST) && shield.covers(NORTHWEST), "Left-hand shield doesn't cover the front")
	TEST_ASSERT(shield.covers(WEST), "Left-hand shield doesn't cover its own (left) side")
	TEST_ASSERT(!shield.covers(EAST), "Left-hand shield covers the far (right) side")
	TEST_ASSERT(!shield.covers(SOUTH) && !shield.covers(SOUTHWEST), "Shield covers behind")
	mech.setDir(EAST)
	TEST_ASSERT(shield.covers(NORTH) && !shield.covers(SOUTH), "Facing east, a left-hand shield should cover the north (left) side, not the south")
	TEST_ASSERT(!shield.takes_paint, "Ballistic shield takes the arm's paint")
	// The left-hand plate hides behind the exosuit on the far side: facing north, and facing east.
	for(var/facing in GLOB.cardinals)
		mech.setDir(facing)
		var/far = facing == NORTH || facing == EAST
		TEST_ASSERT(has_shield_plate(mech.get_equipment_overlays(behind = TRUE)) == far, "Facing [dir2text(facing)], the left-hand shield is [far ? "not " : ""]drawn behind the exosuit")
		TEST_ASSERT(has_shield_plate(mech.get_equipment_overlays(behind = FALSE)) != far, "Facing [dir2text(facing)], the left-hand shield is [far ? "" : "not "]drawn over the exosuit")
	// Powering down folds it; it won't unfold again without power.
	mech.power_down()
	TEST_ASSERT(!shield.raised, "Ballistic shield stayed up after the power went")
	TEST_ASSERT(!shield.set_raised(TRUE), "Ballistic shield unfolded without power")

	// Energy shield bubble: in front facing the viewer, behind the exosuit facing away.
	var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator = mech.hardpoints[HARDPOINT_BACK]
	TEST_ASSERT(istype(generator), "Heavy exosuit has no energy shield")
	generator.activated = TRUE
	mech.setDir(SOUTH)
	TEST_ASSERT(has_bubble(mech.get_equipment_overlays(behind = FALSE)), "Facing south, the shield bubble isn't drawn in front")
	TEST_ASSERT(!has_bubble(mech.get_equipment_overlays(behind = TRUE)), "Facing south, the shield bubble is drawn behind")
	mech.setDir(NORTH)
	TEST_ASSERT(has_bubble(mech.get_equipment_overlays(behind = TRUE)), "Facing north, the shield bubble isn't drawn behind the exosuit")
	TEST_ASSERT(!has_bubble(mech.get_equipment_overlays(behind = FALSE)), "Facing north, the shield bubble is drawn over the exosuit")
	generator.activated = FALSE

/datum/unit_test/modular_mech_access_and_shields/proc/has_shield_plate(list/overlays)
	for(var/mutable_appearance/overlay as anything in overlays)
		if(overlay.icon == 'ntf_modular/icons/mecha/modular/ballistic_shield.dmi')
			return TRUE
	return FALSE

/datum/unit_test/modular_mech_access_and_shields/proc/has_bubble(list/overlays)
	for(var/mutable_appearance/overlay as anything in overlays)
		if(overlay.icon == 'ntf_modular/icons/mecha/modular/shield.dmi')
			return TRUE
	return FALSE


#endif
