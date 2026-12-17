// Ported from Daedalus. Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/// Every premade modular exosuit spawns complete, with stats taken from its parts.
/datum/unit_test/modular_mech_premades

/datum/unit_test/modular_mech_premades/Run()
	for(var/mech_type in subtypesof(/obj/vehicle/sealed/mecha/modular/premade))
		var/obj/vehicle/sealed/mecha/modular/premade/mech = allocate(mech_type)
		TEST_ASSERT(mech.is_complete(), "[mech_type] spawned without all four parts")
		for(var/obj/item/mech_part/part as anything in mech.get_parts())
			TEST_ASSERT(part.ready_to_install(), "[mech_type] has [part.type] missing [english_list(part.get_missing_parts())]")
			TEST_ASSERT_EQUAL(part.owner, mech, "[part.type] in [mech_type] has the wrong owner")
		TEST_ASSERT_EQUAL(mech.cell, mech.body.cell, "[mech_type] cell is not the chassis cell")
		TEST_ASSERT_NULL(mech.capacitor, "[mech_type] has a capacitor")
		if(mech.head) // The crawler takes no sensors.
			TEST_ASSERT_NULL(mech.scanmod, "[mech_type] has a scanning module")
		TEST_ASSERT_EQUAL(mech.max_integrity, mech.body.mech_health, "[mech_type] integrity doesn't match its chassis")
		TEST_ASSERT_EQUAL(mech.move_delay, mech.left_leg.get_move_delay(), "[mech_type] speed doesn't match its legs")
		TEST_ASSERT_EQUAL(mech.force, mech.left_arm.melee_damage, "[mech_type] punch damage doesn't match its arms")
		TEST_ASSERT_EQUAL(mech.enclosed, mech.body.is_enclosed(), "[mech_type] cockpit enclosure doesn't match its chassis")
		var/datum/armor/chassis_armor = mech.body.get_part_armor()
		TEST_ASSERT_EQUAL(mech.soft_armor.getRating(BULLET), chassis_armor.getRating(BULLET), "[mech_type] doesn't show its chassis's armour")

/// Hits land on the part for the targeted zone, and wrecked parts disable what they do.
/datum/unit_test/modular_mech_damage

/datum/unit_test/modular_mech_damage/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)

	mech.pending_hit_zone = BODY_ZONE_L_LEG
	var/hull_before = mech.obj_integrity
	var/dealt = mech.take_damage(30, BRUTE, MELEE)
	TEST_ASSERT(dealt > 0, "Leg hit did nothing")
	TEST_ASSERT(mech.left_leg.brute_damage > 0, "Leg hit didn't damage the legs")
	TEST_ASSERT_EQUAL(mech.obj_integrity, hull_before, "Leg hit damaged the hull")
	TEST_ASSERT_EQUAL(mech.body.get_total_damage(), 0, "Leg hit damaged the chassis")
	TEST_ASSERT_EQUAL(mech.head.get_total_damage(), 0, "Leg hit damaged the sensors")
	TEST_ASSERT_EQUAL(mech.left_arm.get_total_damage(), 0, "Leg hit damaged the arms")

	mech.pending_hit_zone = BODY_ZONE_HEAD
	mech.take_damage(30, BURN, LASER)
	TEST_ASSERT(mech.head.burn_damage > 0, "Burn to the head didn't damage the sensors")

	// Legs are separate: one wrecked leg leaves the other working. Both wrecked: it can't move.
	mech.left_leg.take_part_damage(mech.left_leg.max_damage, BRUTE)
	TEST_ASSERT(mech.left_leg.is_wrecked(), "Leg at max damage is not wrecked")
	TEST_ASSERT(!mech.right_leg.is_wrecked(), "Wrecking the left leg wrecked the right one too")
	TEST_ASSERT_EQUAL(mech.get_working_leg_sides(), 1, "One wrecked leg stopped both")
	mech.right_leg.take_part_damage(mech.right_leg.max_damage, BRUTE)
	mech.power = MECH_POWER_ON
	var/turf/start = get_turf(mech)
	mech.vehicle_move(null, EAST)
	TEST_ASSERT_EQUAL(get_turf(mech), start, "Exosuit moved on wrecked legs")

	// Hits on a wrecked leg don't reach the hull or chassis; enough of them blow it off.
	var/body_before = mech.body.get_total_damage()
	var/hull_now = mech.obj_integrity
	var/obj/item/mech_part/legs/left_leg = mech.left_leg
	var/obj/item/mech_part/legs/wrecked_legs = mech.right_leg
	// Losing a leg can knock it over, and the fall itself hurts the chassis; that's covered by
	// modular_mech_toppling. Lay it down first so only the leg hits count here.
	mech.flipped = MECH_FLIP_FRONT
	for(var/i in 1 to 20)
		if(wrecked_legs.owner != mech)
			break
		mech.pending_hit_zone = BODY_ZONE_R_LEG
		mech.take_damage(20, BRUTE, MELEE)
	TEST_ASSERT_EQUAL(mech.body.get_total_damage(), body_before, "Damage to wrecked legs reached the chassis")
	TEST_ASSERT_EQUAL(mech.obj_integrity, hull_now, "Damage to wrecked legs reached the hull")
	TEST_ASSERT_NULL(wrecked_legs.owner, "Wrecked legs weren't blown off")
	TEST_ASSERT_NULL(mech.right_leg, "Exosuit still has its blown-off leg")
	TEST_ASSERT_EQUAL(mech.left_leg, left_leg, "Blowing off the right leg took the left one with it")
	mech.flipped = null
	TEST_ASSERT(isturf(wrecked_legs.loc), "Blown-off legs didn't land on the floor")

	// Wrecked arms: no punching, no equipment. Each arm is its own part.
	mech.left_arm.take_part_damage(mech.left_arm.max_damage, BRUTE)
	TEST_ASSERT(mech.force > 0, "Wrecking the left arm stopped the right one punching")
	mech.right_arm.take_part_damage(mech.right_arm.max_damage, BRUTE)
	TEST_ASSERT_EQUAL(mech.force, 0, "Exosuit with wrecked arms can still punch")
	TEST_ASSERT(!mech.can_use_hands(null), "Exosuit with wrecked arms can still use its hands")

	// Wrecked sensors: no software.
	mech.head.take_part_damage(mech.head.max_damage, BURN)
	TEST_ASSERT(!length(mech.head.get_software()), "Wrecked sensors still provide software")

	// Explosions spread over every part.
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/heavy = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	heavy.take_damage(100, BRUTE, BOMB)
	for(var/obj/item/mech_part/part as anything in heavy.get_parts())
		TEST_ASSERT(part.get_total_damage() > 0, "Explosion didn't damage [part.type]")

/// Parts can be removed and swapped, and stats follow the parts.
/datum/unit_test/modular_mech_part_swap

/datum/unit_test/modular_mech_part_swap/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	var/old_delay = mech.move_delay

	var/obj/item/mech_part/legs/old_legs = mech.remove_part(mech.left_leg, run_loc_floor_bottom_left)
	TEST_ASSERT_NOTNULL(old_legs, "Couldn't remove the left leg")
	TEST_ASSERT_NULL(mech.left_leg, "Left leg still referenced after removal")
	TEST_ASSERT_NOTNULL(mech.right_leg, "Removing the left leg took the right one too")
	TEST_ASSERT_NULL(old_legs.owner, "Removed leg still thinks it's installed")
	mech.remove_part(mech.right_leg, run_loc_floor_bottom_left)
	TEST_ASSERT(mech.is_complete(), "Exosuit without legs can't be piloted")

	var/obj/item/mech_part/legs/light/new_legs = allocate(/obj/item/mech_part/legs/light)
	var/obj/item/mech_part/legs/light/new_right_leg = allocate(/obj/item/mech_part/legs/light)
	new_legs.prebuild()
	new_right_leg.prebuild()
	TEST_ASSERT(mech.install_part(new_legs) && mech.install_part(new_right_leg), "Couldn't install two light legs")
	TEST_ASSERT(mech.left_leg == new_legs && mech.right_leg == new_right_leg, "Light legs didn't go on one each side")
	mech.refresh_parts()
	TEST_ASSERT(mech.is_complete(), "Exosuit with new legs isn't complete")
	TEST_ASSERT(mech.move_delay < old_delay, "Light legs didn't make the exosuit faster ([mech.move_delay] vs [old_delay])")
	TEST_ASSERT(mech.allow_diagonal_movement == new_legs.allow_diagonal, "Diagonal movement not taken from the legs")

	var/obj/item/mech_part/legs/spider/second_legs = allocate(/obj/item/mech_part/legs/spider)
	TEST_ASSERT(!mech.install_part(second_legs), "Installed a second set of legs")

	// Removing the chassis' cell takes power away from the exosuit.
	var/obj/item/cell/cell = mech.body.cell
	cell.forceMove(run_loc_floor_bottom_left)
	mech.body.update_components()
	mech.refresh_parts()
	TEST_ASSERT_NULL(mech.cell, "Exosuit kept a cell that was removed from its chassis")

/// A destroyed exosuit leaves wreckage holding its surviving parts.
/datum/unit_test/modular_mech_wreckage

/datum/unit_test/modular_mech_wreckage/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/light/mech = new(run_loc_floor_bottom_left)
	var/list/parts = mech.get_parts()
	var/list/equipment = LAZYCOPY(mech.flat_equipment)
	var/obj/item/mech_part/chassis/body = mech.body
	// Only the chest wears down the frame. A wrecked chassis part isn't a broken frame.
	// Wrecks the leg without tearing it off: losing a leg can topple the exosuit, and the fall
	// lands on a random part, the chassis included. Nor may the wrecked leg trip it over.
	mech.left_leg.trips_when_damaged = FALSE
	mech.pending_hit_zone = BODY_ZONE_L_LEG
	mech.take_damage(mech.left_leg.max_damage * 1.2, BRUTE)
	TEST_ASSERT(mech.left_leg?.is_wrecked(), "The leg didn't wreck")
	TEST_ASSERT(!QDELETED(mech), "Damage to a leg broke the exosuit apart")
	TEST_ASSERT_EQUAL(mech.obj_integrity, mech.max_integrity, "Damage to a leg wore down the frame")
	TEST_ASSERT_EQUAL(body.get_total_damage(), 0, "Damage to a leg reached the chassis")
	mech.pending_hit_zone = BODY_ZONE_CHEST
	TEST_ASSERT(body.mech_health > body.max_damage * 1.2, "Test setup: the frame should outlast the chassis part")
	mech.take_damage(body.max_damage * 1.2, BRUTE) // Unarmoured: wrecks the chassis part, short of the frame.
	TEST_ASSERT(body.is_wrecked(), "Test setup: the chassis part should be wrecked")
	TEST_ASSERT(!QDELETED(mech) && mech.obj_integrity > 0, "Wrecking the chassis part destroyed the exosuit")
	parts = mech.get_parts()
	// Breaking the frame: a wreck with every part and piece of equipment in it.
	mech.pending_hit_zone = BODY_ZONE_CHEST
	mech.take_damage(mech.max_integrity * 10, BRUTE, MELEE)
	TEST_ASSERT(QDELETED(mech), "Exosuit survived lethal damage")
	var/obj/structure/mecha_wreckage/modular/wreck = locate() in run_loc_floor_bottom_left
	TEST_ASSERT_NOTNULL(wreck, "No wreckage was left")
	for(var/obj/item/mech_part/part as anything in parts)
		TEST_ASSERT(part.integrated || (part in wreck.crowbar_salvage), "[part] was lost instead of going into the wreck")
	for(var/obj/item/mecha_parts/mecha_equipment/equip as anything in equipment)
		TEST_ASSERT(!equip.detachable || (equip in wreck.crowbar_salvage), "[equip] was lost instead of going into the wreck")
	// The chassis comes out with its frame broken, and can't be set up again.
	TEST_ASSERT_EQUAL(body.frame_integrity, 0, "The salvaged chassis's frame isn't broken")
	var/mob/living/carbon/human/mechanic = allocate_pilot(run_loc_floor_bottom_left)
	body.forceMove(run_loc_floor_bottom_left)
	wreck.crowbar_salvage -= body
	var/obj/item/tool/wrench/wrench = allocate(/obj/item/tool/wrench)
	mechanic.put_in_hands(wrench)
	body.wrench_act(mechanic, wrench)
	TEST_ASSERT_NULL(locate(/obj/vehicle/sealed/mecha/modular) in run_loc_floor_bottom_left, "A chassis with a broken frame was set up again")
	for(var/obj/item/salvage as anything in wreck.crowbar_salvage)
		TEST_ASSERT(salvage.loc == wreck, "[salvage] is salvage but isn't inside the wreckage")
		if(istype(salvage, /obj/item/mech_part))
			TEST_ASSERT(salvage in parts, "[salvage] is in the wreckage but wasn't on the exosuit")
			var/obj/item/mech_part/part = salvage
			TEST_ASSERT_NULL(part.owner, "Salvaged [part] still has an owner")
	qdel(wreck)

/// The standard /tg/ mechs still work alongside modular ones.
/datum/unit_test/modular_mech_tg_mechs_unaffected

/datum/unit_test/modular_mech_tg_mechs_unaffected/Run()
	var/obj/vehicle/sealed/mecha/working/ripley/ripley = allocate(/obj/vehicle/sealed/mecha/working/ripley)
	TEST_ASSERT_NOTNULL(ripley.cell, "Ripley has no cell")
	for(var/obj/item/mecha_parts/mecha_equipment/existing as anything in LAZYCOPY(ripley.flat_equipment))
		existing.detach(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill)
	var/delay_before = ripley.move_delay
	drill.attach(ripley, TRUE)
	TEST_ASSERT_EQUAL(ripley.equip_by_category[MECHA_R_ARM], drill, "Ripley drill didn't go in the right arm slot")
	TEST_ASSERT_NULL(drill.mounted_hardpoint, "Equipment on a normal mech got a modular hardpoint")
	drill.detach(run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(ripley.equip_by_category[MECHA_R_ARM], "Ripley right arm slot not cleared")
	TEST_ASSERT_EQUAL(ripley.move_delay, delay_before, "Attaching and detaching changed the Ripley's speed")



/// The chassis is the core: wrench it down and it's a bare exosuit, already pilotable. Legs, arms
/// (a pair, one or none) and sensors are optional. A bare chassis unbolts back into an item.
/datum/unit_test/modular_mech_chassis_core

/datum/unit_test/modular_mech_chassis_core/Run()
	var/obj/item/mech_part/chassis/light/body = allocate(/obj/item/mech_part/chassis/light)
	body.prebuild()
	var/obj/vehicle/sealed/mecha/modular/mech = body.deploy_chassis(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(mech.body, body, "Deployed exosuit doesn't use the chassis")
	TEST_ASSERT(mech.parts_accessible(), "Deployed exosuit's maintenance panel is shut")
	TEST_ASSERT(mech.is_complete(), "A bare chassis can't be piloted")
	var/mob/living/carbon/human/pilot = allocate_pilot()
	mech.power = MECH_POWER_ON
	var/turf/bare_start = get_turf(mech)
	mech.vehicle_move(null, EAST)
	TEST_ASSERT_EQUAL(get_turf(mech), bare_start, "Legless exosuit moved")
	mech.power = MECH_POWER_OFF

	var/obj/item/mech_part/legs/spider/legs = allocate(/obj/item/mech_part/legs/spider)
	legs.prebuild()
	TEST_ASSERT(mech.install_part(legs), "Legs didn't fit")
	mech.refresh_parts()
	TEST_ASSERT(mech.is_complete(), "Chassis and legs, no arms or sensors, isn't pilotable")
	TEST_ASSERT(!(HARDPOINT_LEFT_HAND in mech.hardpoints), "Armless exosuit has a hand")
	TEST_ASSERT(!(HARDPOINT_HEAD in mech.hardpoints), "Headless exosuit has a head hardpoint")

	// No sensors: sees only through the cockpit.
	mech.hatch_closed = FALSE
	TEST_ASSERT(mech.pilot_can_see(), "Headless exosuit is blind with the hatch open")

	// One arm: one hand, and it only catches its own side.
	var/obj/item/mech_part/arms/combat/left_arm = allocate(/obj/item/mech_part/arms/combat)
	left_arm.prebuild()
	TEST_ASSERT(mech.install_part(left_arm, FALSE, MECH_SIDE_LEFT), "Single arm didn't fit")
	mech.refresh_parts()
	TEST_ASSERT(HARDPOINT_LEFT_HAND in mech.hardpoints, "Left arm gave no left hand")
	TEST_ASSERT(!(HARDPOINT_RIGHT_HAND in mech.hardpoints), "Left arm gave a right hand")
	for(var/i in 1 to 60)
		TEST_ASSERT(mech.pick_fall_side() != MECH_FLIP_LEFT, "Fell on the side its arm holds up")
	TEST_ASSERT_NOTNULL(left_arm.get_mech_image(), "Single arm has no sprite on the exosuit")
	TEST_ASSERT(findtext("[mech.examine(pilot).Join()]", "right arm"), "Examine doesn't say the right arm is missing")

	// Broken sprites for wrecked parts.
	TEST_ASSERT_NOTNULL(legs.get_broken_state(), "Quadlegs have no broken sprite")
	TEST_ASSERT_NOTNULL(left_arm.get_broken_state(), "Single combat arm has no broken sprite")
	legs.take_part_damage(legs.max_damage * 2)
	TEST_ASSERT(legs.is_wrecked(), "Legs didn't wreck")
	var/mutable_appearance/wrecked_legs = legs.get_mech_image()
	TEST_ASSERT_EQUAL(wrecked_legs?.icon_state, legs.get_broken_state(), "Wrecked legs aren't drawn broken")

	// Can't unbolt the chassis with parts on it; can once they're off.
	var/mob/living/carbon/human/mechanic = allocate_pilot()
	var/obj/item/tool/wrench/wrench = allocate(/obj/item/tool/wrench)
	mechanic.put_in_hands(wrench)
	mech.wrench_act_secondary(mechanic, wrench)
	TEST_ASSERT(!QDELETED(mech), "Unbolted a chassis with legs and an arm still on it")
	mech.remove_part(legs, run_loc_floor_bottom_left)
	mech.remove_part(left_arm, run_loc_floor_bottom_left)
	mech.wrench_act_secondary(mechanic, wrench)
	TEST_ASSERT(QDELETED(mech), "Bare chassis didn't unbolt")
	TEST_ASSERT(isturf(body.loc) && !body.owner, "Unbolted chassis isn't a loose item")

/datum/unit_test/modular_mech_stock_parts

/datum/unit_test/modular_mech_stock_parts/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/powerloader)
	mech.construction_state = MECHA_OPEN_HATCH

	var/obj/item/cell/old_cell = mech.cell
	old_cell.forceMove(run_loc_floor_bottom_left)
	mech.body.update_components()
	mech.refresh_parts()
	TEST_ASSERT_NULL(mech.cell, "Exosuit kept a removed cell")

	var/obj/item/cell/new_cell = allocate(/obj/item/cell/high)
	TEST_ASSERT(mech.try_install_subpart_from(new_cell, null), "Cell install wasn't handled")
	TEST_ASSERT_EQUAL(new_cell.loc, mech.body, "Cell went somewhere other than the chassis")
	TEST_ASSERT_EQUAL(mech.cell, new_cell, "Exosuit isn't using the new cell")

	// No capacitors, scanning modules or manipulators: refused before the base mech's own install
	// can take them.
	for(var/stock_type in list(/obj/item/stock_parts/capacitor, /obj/item/stock_parts/scanning_module, /obj/item/stock_parts/manipulator))
		var/obj/item/stock_parts/spare = allocate(stock_type)
		TEST_ASSERT(mech.try_install_subpart_from(spare, null), "[stock_type] wasn't caught before the base mech's install")
		TEST_ASSERT_EQUAL(spare.loc, run_loc_floor_bottom_left, "Installed [stock_type]")
	TEST_ASSERT_NULL(mech.scanmod, "Exosuit took a scanning module")
	TEST_ASSERT_NULL(mech.capacitor, "Exosuit took a capacitor")

	// Closed hatch: refused.
	mech.construction_state = MECHA_LOCKED
	var/obj/item/cell/spare_cell = allocate(/obj/item/cell/high)
	new_cell.forceMove(run_loc_floor_bottom_left)
	mech.body.update_components()
	mech.try_install_subpart_from(spare_cell, null)
	TEST_ASSERT_EQUAL(spare_cell.loc, run_loc_floor_bottom_left, "Installed a cell with the maintenance hatch closed")

/// Paint and decals land on the parts, and every premade part has a sprite.
/datum/unit_test/modular_mech_paint

/datum/unit_test/modular_mech_paint/Run()
	for(var/mech_type in subtypesof(/obj/vehicle/sealed/mecha/modular/premade))
		var/obj/vehicle/sealed/mecha/modular/premade/mech = allocate(mech_type)
		for(var/obj/item/mech_part/part as anything in mech.get_parts())
			if(part.integrated)
				continue // Drawn as part of the chassis.
			TEST_ASSERT_NOTNULL(part.get_mech_image(), "[part.type] has no on-exosuit sprite")
			TEST_ASSERT(part.icon_state in icon_states(part.icon), "[part.type] has no held sprite")

	var/obj/item/mech_part/arms/arms = allocate(/obj/item/mech_part/arms/combat)
	TEST_ASSERT(arms.set_part_color("#ff0000"), "Recolouring didn't report a change")
	TEST_ASSERT_EQUAL(arms.color, "#ff0000", "Part colour didn't change")
	TEST_ASSERT(!arms.set_part_color("#ff0000"), "Same colour reported a change")
	arms.decal = GLOB.modular_mech_decals[1]
	TEST_ASSERT_NOTNULL(arms.get_mech_image(), "Decal broke the part sprite")

	// The exosuit painter paints a loose part on its own...
	var/mob/living/carbon/human/painter_user = allocate_pilot()
	var/obj/item/toy/crayon/exosuit_painter/painter = allocate(/obj/item/toy/crayon/exosuit_painter)
	painter.paint_color = "#33aa33"
	var/obj/item/mech_part/legs/loose_leg = allocate(/obj/item/mech_part/legs/light)
	painter_user.put_in_hands(painter)
	painter.melee_attack_chain(painter_user, loose_leg, "")
	TEST_ASSERT_EQUAL(loose_leg.color, "#33aa33", "The painter didn't paint a loose part")
	TEST_ASSERT_EQUAL(arms.color, "#ff0000", "Painting one loose part painted another")
	// ...and every part of a built exosuit at once, with its maintenance panel open.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/painted = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	painter.paint_color = "#3333aa"
	painter.melee_attack_chain(painter_user, painted, "")
	TEST_ASSERT(painted.body.color != "#3333aa", "Painted an exosuit with its maintenance panel shut")
	painted.construction_state = MECHA_OPEN_HATCH
	painter.melee_attack_chain(painter_user, painted, "")
	for(var/obj/item/mech_part/part as anything in painted.get_parts())
		TEST_ASSERT_EQUAL(part.color, "#3333aa", "Painting the exosuit missed its [part.name]")

/// Hardpoints come from the parts, equipment mounts on them, and clicks use the right one.
/datum/unit_test/modular_mech_hardpoints

/datum/unit_test/modular_mech_hardpoints/Run()
	for(var/mech_type in subtypesof(/obj/vehicle/sealed/mecha/modular/premade))
		var/obj/vehicle/sealed/mecha/modular/premade/mech = allocate(mech_type)
		var/list/expected = list()
		for(var/obj/item/mech_part/part as anything in mech.get_parts())
			expected |= part.get_hardpoints()
		for(var/hardpoint in expected)
			TEST_ASSERT(hardpoint in mech.hardpoints, "[mech_type] is missing its [hardpoint] hardpoint")
		TEST_ASSERT_EQUAL(length(mech.hardpoints), length(expected), "[mech_type] has hardpoints its parts don't give")
		for(var/hardpoint in mech.initial_systems)
			var/obj/item/mecha_parts/mecha_equipment/equip = mech.hardpoints[hardpoint]
			TEST_ASSERT(istype(equip, mech.initial_systems[hardpoint]), "[mech_type] didn't mount its [hardpoint] equipment")
			TEST_ASSERT_EQUAL(equip.chassis, mech, "[equip] on [mech_type] has the wrong chassis")
			TEST_ASSERT(!mech.can_use_equipment(null, equip), "[mech_type] can use [equip] while powered off")
			mech.power = MECH_POWER_ON
			TEST_ASSERT(mech.can_use_equipment(null, equip), "[mech_type] can't use its own [equip] (missing software?)")
			mech.power = MECH_POWER_OFF
			if(equip.mech_overlay_state)
				TEST_ASSERT(modular_mech_overlay_exists(equip.mech_overlay_icon, "[equip.mech_overlay_state]_[hardpoint]"), "[mech_type] mounts [equip] on its [hardpoint], which has no sprite there (it would be invisible)")

	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/obj/item/mecha_parts/mecha_equipment/taser = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT_EQUAL(mech.equip_by_category[MECHA_R_ARM], taser, "Right hand equipment isn't in the right arm slot")
	TEST_ASSERT_NULL(mech.get_click_equipment(null, list(RIGHT_CLICK = "1")), "Right click used a safe right hand")
	mech.select_hardpoint(HARDPOINT_RIGHT_HAND)
	TEST_ASSERT(mech.armed_hands[HARDPOINT_RIGHT_HAND], "Selecting the right hand didn't arm it")
	TEST_ASSERT_EQUAL(mech.get_click_equipment(null, list(RIGHT_CLICK = "1")), taser, "Right click doesn't use the armed right hand")
	TEST_ASSERT_NULL(mech.get_click_equipment(null, list()), "Left click with an empty left hand picked something")
	var/obj/item/mecha_parts/mecha_equipment/shoulder_gun = mech.hardpoints[HARDPOINT_LEFT_SHOULDER]
	TEST_ASSERT(shoulder_gun in mech.equip_by_category[MECHA_UTILITY], "Shoulder equipment isn't in the mech's equipment list")
	mech.select_hardpoint(HARDPOINT_LEFT_SHOULDER)
	TEST_ASSERT_EQUAL(mech.get_selected_equipment(), shoulder_gun, "Selecting a shoulder didn't select its gun")
	TEST_ASSERT_NULL(mech.get_click_equipment(null, list()), "A click picked a shoulder weapon; those only fire from the FIRE button")
	mech.select_hardpoint(HARDPOINT_RIGHT_HAND)
	TEST_ASSERT_NULL(mech.get_click_equipment(null, list(RIGHT_CLICK = "1")), "Selecting the armed right hand again didn't make it safe")

	// Mounting rules.
	var/obj/item/mecha_parts/mecha_equipment/generator/jets = allocate(/obj/item/mecha_parts/mecha_equipment/generator)
	TEST_ASSERT(!mech.install_system(jets, HARDPOINT_LEFT_HAND), "Generator mounted in a hand")
	TEST_ASSERT(mech.install_system(jets, HARDPOINT_BACK), "Generator didn't mount on the back")
	TEST_ASSERT(!mech.install_system(allocate(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/laser), HARDPOINT_RIGHT_HAND), "Mounted on an occupied hardpoint")
	TEST_ASSERT(!length(mech.get_free_hardpoints_for(allocate(/obj/item/mecha_parts/mecha_equipment/melee_core))), "Greyscale-only equipment is offered a hardpoint")
	TEST_ASSERT(!length(mech.get_free_hardpoints_for(allocate(/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp))), "Ripley clamp is offered a hardpoint")

	// Unmounting clears every reference.
	taser.detach(run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(mech.hardpoints[HARDPOINT_RIGHT_HAND], "Hardpoint still holds detached equipment")
	TEST_ASSERT_NULL(mech.equip_by_category[MECHA_R_ARM], "Arm slot still holds detached equipment")
	TEST_ASSERT_NULL(taser.mounted_hardpoint, "Detached equipment still thinks it's mounted")

	// Removing the arms drops hand equipment and removes the hand hardpoints.
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser/second_taser = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser)
	TEST_ASSERT(mech.install_system(second_taser, HARDPOINT_LEFT_HAND), "Couldn't mount in the left hand")
	mech.remove_part(mech.left_arm, run_loc_floor_bottom_left)
	TEST_ASSERT(!(HARDPOINT_LEFT_HAND in mech.hardpoints), "Hand hardpoint survived removing the arms")
	TEST_ASSERT_NULL(second_taser.chassis, "Hand equipment stayed attached after the arms came off")
	TEST_ASSERT_EQUAL(shoulder_gun.chassis, mech, "Shoulder equipment fell off with the arms")

/// Equipment needs its software board.
/datum/unit_test/modular_mech_software

/datum/unit_test/modular_mech_software/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	mech.power = MECH_POWER_ON
	var/obj/item/mecha_parts/mecha_equipment/taser = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT(mech.can_use_equipment(null, taser), "Combat exosuit can't use its right hand weapon")
	for(var/obj/item/mech_software_board/board as anything in mech.head.software.get_boards())
		board.forceMove(run_loc_floor_bottom_left)
	mech.head.software.update_software()
	TEST_ASSERT(!mech.can_use_equipment(null, taser), "Taser works without weapons software")
	var/obj/item/mech_software_board/weapons/board = allocate(/obj/item/mech_software_board/weapons)
	TEST_ASSERT(mech.head.software.install_board(board), "Couldn't load a weapons board")
	TEST_ASSERT(mech.can_use_equipment(null, taser), "Taser still blocked after loading weapons software")
	TEST_ASSERT(mech.head.software.install_board(allocate(/obj/item/mech_software_board/utility)), "Couldn't load a second board")
	TEST_ASSERT(!mech.head.software.install_board(allocate(/obj/item/mech_software_board/medical)), "Loaded a third board")

/// Power state gates movement and drains the cell; the hatch gates entry.
/datum/unit_test/modular_mech_power_and_hatch

/datum/unit_test/modular_mech_power_and_hatch/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/mech = new(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_OFF, "Exosuits should start powered off")
	var/turf/start = get_turf(mech)
	mech.vehicle_move(null, EAST)
	TEST_ASSERT_EQUAL(get_turf(mech), start, "Exosuit moved while powered off")
	TEST_ASSERT(!mech.can_use_hands(null), "Exosuit can punch while powered off")

	mech.power = MECH_POWER_ON
	TEST_ASSERT(mech.get_passive_drain() > 0, "Powered exosuit drains nothing")
	var/charge_before = mech.cell.charge
	mech.process(1)
	TEST_ASSERT(mech.cell.charge < charge_before, "Powered exosuit didn't drain its cell")
	mech.cell.charge = 0
	mech.process(1)
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_OFF, "Exosuit stayed on with an empty cell")

	TEST_ASSERT(!mech.set_hatch_lock(TRUE), "Locked an open hatch")
	TEST_ASSERT(mech.set_hatch(TRUE), "Couldn't close the hatch")
	TEST_ASSERT(mech.is_hatch_closed(), "Hatch doesn't report closed")
	TEST_ASSERT(mech.set_hatch_lock(TRUE), "Couldn't lock a closed hatch")
	TEST_ASSERT(!mech.set_hatch(FALSE), "Opened a locked hatch")
	mech.set_hatch_lock(FALSE)
	TEST_ASSERT(mech.set_hatch(FALSE), "Couldn't open an unlocked hatch")
	qdel(mech)

/// Base /tg/ mechs still use the arm slots after the equipment slot refactor.
/datum/unit_test/modular_mech_tg_equipment_slots

/datum/unit_test/modular_mech_tg_equipment_slots/Run()
	var/obj/vehicle/sealed/mecha/combat/gygax/gygax = allocate(/obj/vehicle/sealed/mecha/combat/gygax)
	for(var/obj/item/mecha_parts/mecha_equipment/existing as anything in LAZYCOPY(gygax.flat_equipment))
		existing.detach(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser_rifle/left = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser_rifle)
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser_rifle/right = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser_rifle)
	left.attach(gygax, FALSE)
	right.attach(gygax, TRUE)
	TEST_ASSERT_EQUAL(gygax.equip_by_category[MECHA_L_ARM], left, "Left arm slot wrong after attach")
	TEST_ASSERT_EQUAL(gygax.equip_by_category[MECHA_R_ARM], right, "Right arm slot wrong after attach")
	right.detach(run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(gygax.equip_by_category[MECHA_R_ARM], "Right arm slot not cleared")
	TEST_ASSERT_EQUAL(gygax.equip_by_category[MECHA_L_ARM], left, "Detaching the right arm touched the left")
	var/obj/item/mecha_parts/mecha_equipment/repair_droid/droid = allocate(/obj/item/mecha_parts/mecha_equipment/repair_droid)
	droid.attach(gygax, FALSE)
	TEST_ASSERT(droid in gygax.equip_by_category[MECHA_UTILITY], "Utility equipment not listed")
	droid.detach(run_loc_floor_bottom_left)
	TEST_ASSERT(!(droid in gygax.equip_by_category[MECHA_UTILITY]), "Utility equipment not removed")

/// Every overlay state set on equipment exists for at least one hardpoint.
/datum/unit_test/modular_mech_equipment_overlays

/datum/unit_test/modular_mech_equipment_overlays/Run()
	for(var/equip_type in subtypesof(/obj/item/mecha_parts/mecha_equipment))
		var/obj/item/mecha_parts/mecha_equipment/equip = equip_type
		var/state = initial(equip.mech_overlay_state)
		if(!state)
			continue
		var/found = FALSE
		for(var/hardpoint in ALL_MECH_HARDPOINTS)
			if(modular_mech_overlay_exists(initial(equip.mech_overlay_icon), "[state]_[hardpoint]"))
				found = TRUE
				break
		TEST_ASSERT(found, "[equip_type] uses overlay [state], which has no hardpoint sprites")

/// Changing stock parts and sub-parts on a built exosuit changes its stats.
/datum/unit_test/modular_mech_subpart_stats

/datum/unit_test/modular_mech_subpart_stats/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	TEST_ASSERT(mech.mecha_flags & ADDING_MAINT_ACCESS_POSSIBLE, "Fresh exosuit doesn't allow maintenance, so its panel can't be opened from outside")
	mech.construction_state = MECHA_OPEN_HATCH

	// Walking blind (broken sensors) costs more power per step.
	var/drain_before = mech.step_energy_drain
	mech.head.take_part_damage(mech.head.max_damage, BRUTE)
	TEST_ASSERT(mech.step_energy_drain > drain_before, "Broken sensors didn't raise step drain")
	mech.head.repair_part_damage(mech.head.max_damage, BRUTE)
	TEST_ASSERT_EQUAL(mech.step_energy_drain, drain_before, "Repaired sensors didn't bring step drain back down")

	// Armour is built into each part: heavier parts are better armoured, and a hit on a limb goes
	// through that limb's own armour.
	var/obj/item/mech_part/legs/heavy/heavy_leg = allocate(/obj/item/mech_part/legs/heavy)
	var/obj/item/mech_part/legs/light/light_leg = allocate(/obj/item/mech_part/legs/light)
	var/datum/armor/heavy_armor = heavy_leg.get_part_armor()
	var/datum/armor/light_armor = light_leg.get_part_armor()
	TEST_ASSERT(heavy_armor.getRating(BULLET) > light_armor.getRating(BULLET), "Heavy legs aren't better armoured than light legs")
	var/obj/item/mech_part/chassis/heavy/heavy_body = allocate(/obj/item/mech_part/chassis/heavy)
	var/obj/item/mech_part/chassis/light/light_body = allocate(/obj/item/mech_part/chassis/light)
	TEST_ASSERT(heavy_body.get_part_armor().getRating(MELEE) > light_body.get_part_armor().getRating(MELEE), "The reinforced chassis isn't better armoured than the light one")
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/tank = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	var/obj/vehicle/sealed/mecha/modular/premade/scout/scout = allocate(/obj/vehicle/sealed/mecha/modular/premade/scout)
	tank.pending_hit_zone = BODY_ZONE_L_LEG
	var/tank_took = tank.take_damage(40, BRUTE, BULLET)
	scout.pending_hit_zone = BODY_ZONE_L_LEG
	var/scout_took = scout.take_damage(40, BRUTE, BULLET)
	TEST_ASSERT(tank_took < scout_took, "A shot at heavy legs did as much as one at light legs ([tank_took] vs [scout_took])")
	// The exosuit itself has no armour: a shot at the torso goes through the chassis's own armour.
	var/tank_hull = tank.obj_integrity
	var/scout_hull = scout.obj_integrity
	tank.pending_hit_zone = BODY_ZONE_CHEST
	tank.take_damage(40, BRUTE, BULLET)
	scout.pending_hit_zone = BODY_ZONE_CHEST
	scout.take_damage(40, BRUTE, BULLET)
	TEST_ASSERT(tank_hull - tank.obj_integrity < scout_hull - scout.obj_integrity, "A shot at the heavy chassis did as much as one at the light chassis")
	// Explosions hit every part through that part's own armour.
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/tank2 = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	var/obj/vehicle/sealed/mecha/modular/premade/scout/scout2 = allocate(/obj/vehicle/sealed/mecha/modular/premade/scout)
	var/tank_blast = tank2.take_damage(100, BRUTE, BOMB)
	var/scout_blast = scout2.take_damage(100, BRUTE, BOMB)
	TEST_ASSERT(tank_blast < scout_blast, "An explosion did as much to the heavy exosuit as the scout ([tank_blast] vs [scout_blast])")
	TEST_ASSERT(scout2.left_leg.get_total_damage() > tank2.left_leg.get_total_damage(), "The blast did as much to heavy legs as light ones")

	// Wrecked legs stop the exosuit.
	mech.power = MECH_POWER_ON
	for(var/obj/item/mech_part/legs/leg as anything in mech.get_leg_parts())
		leg.trips_when_damaged = FALSE
		leg.take_part_damage(leg.max_damage, BRUTE)
	TEST_ASSERT(!mech.get_working_leg_sides(), "Wrecked legs work")
	var/turf/start = get_turf(mech)
	for(var/i in 1 to 2)
		COOLDOWN_RESET(mech, cooldown_vehicle_move)
		mech.vehicle_move(null, EAST)
	TEST_ASSERT_EQUAL(get_turf(mech), start, "Exosuit moved on wrecked legs")
	for(var/obj/item/mech_part/legs/leg as anything in mech.get_leg_parts())
		leg.repair_part_damage(leg.max_damage, BRUTE)

	// Software boards load straight into a built exosuit.
	for(var/obj/item/mech_software_board/board as anything in mech.head.software.get_boards())
		board.forceMove(run_loc_floor_bottom_left)
	mech.head.software.update_software()
	TEST_ASSERT(mech.try_install_subpart_from(allocate(/obj/item/mech_software_board/medical), null), "Software board install not handled")
	TEST_ASSERT(MECH_SOFTWARE_MEDICAL in mech.head.get_software(), "Board loaded into a built exosuit doesn't give its software")

	// Everything is refused with the maintenance hatch closed.
	mech.construction_state = MECHA_LOCKED
	var/obj/item/cell/spare_cell = allocate(/obj/item/cell)
	mech.try_install_subpart_from(spare_cell, null)
	TEST_ASSERT(spare_cell.loc != mech.body, "Installed a cell with the maintenance hatch closed")

/// Modular exosuits give out no action buttons and have no tgui panel: the HUD runs everything.
/// The HUD buttons work, and the spotlight needs power and goes out when the power does.
/datum/unit_test/modular_mech_pilot_actions

/datum/unit_test/modular_mech_pilot_actions/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	TEST_ASSERT(!length(mech.occupant_actions[pilot]), "Pilot was given action buttons: [english_list(mech.occupant_actions[pilot])]")
	mech.build_hud()
	var/list/buttons = list()
	for(var/atom/movable/screen/modular_mech/element as anything in mech.hud_elements)
		buttons[element.type] = element

	var/atom/movable/screen/modular_mech/hatch_button = buttons[/atom/movable/screen/modular_mech/toggle/hatch]
	hatch_button.on_click(pilot, list())
	TEST_ASSERT(mech.hatch_closed, "Hatch button didn't close the hatch")
	var/atom/movable/screen/modular_mech/lock_button = buttons[/atom/movable/screen/modular_mech/toggle/lock]
	lock_button.on_click(pilot, list())
	TEST_ASSERT(mech.hatch_locked, "Lock button didn't lock the hatch")
	lock_button.on_click(pilot, list())
	TEST_ASSERT(!mech.hatch_locked, "Lock button didn't unlock the hatch")

	// The spotlight: one click on its hardpoint switches it (only with the power on).
	var/obj/item/mecha_parts/mecha_equipment/spotlight/spotlight = mech.hardpoints[HARDPOINT_HEAD]
	TEST_ASSERT(istype(spotlight), "Premade has no spotlight on its head")
	var/atom/movable/screen/modular_mech/hardpoint/head_button = mech.hud_hardpoint_buttons[HARDPOINT_HEAD]
	head_button.on_click(pilot, list())
	TEST_ASSERT(!spotlight.lit && !(mech.mecha_flags & LIGHTS_ON), "Spotlight came on with the power off")
	mech.power = MECH_POWER_ON
	head_button.on_click(pilot, list())
	TEST_ASSERT(spotlight.lit && (mech.mecha_flags & LIGHTS_ON) && mech.light_on, "Spotlight didn't come on with the power on")
	TEST_ASSERT_EQUAL(spotlight.mech_overlay_state, "mech_floodlight-on", "Lit spotlight isn't drawn lit")
	var/atom/movable/screen/modular_mech/power_button = buttons[/atom/movable/screen/modular_mech/toggle/power]
	power_button.on_click(pilot, list())
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_OFF, "Power button didn't power down")
	TEST_ASSERT(!spotlight.lit && !(mech.mecha_flags & LIGHTS_ON) && !mech.light_on, "Spotlight stayed on after powering down")

	// No tgui panel, no malfunctions.
	mech.ui_interact(pilot)
	TEST_ASSERT(!SStgui.get_open_ui(pilot, mech), "Modular exosuit opened a tgui panel")
	mech.set_internal_damage(MECHA_INT_FIRE)
	TEST_ASSERT(!mech.internal_damage, "Modular exosuit got an internal malfunction")

	mech.remove_occupant(pilot)
	pilot.forceMove(run_loc_floor_bottom_left)

/// The pilot loses sight with broken sensors, or with the power off behind an opaque, closed cockpit.
/datum/unit_test/modular_mech_pilot_vision

/datum/unit_test/modular_mech_pilot_vision/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)

	TEST_ASSERT_NULL(pilot.fullscreens["modular_mech_blind"], "Pilot blind with the power off and the hatch open")
	mech.set_hatch(TRUE)
	TEST_ASSERT_NOTNULL(pilot.fullscreens["modular_mech_blind"], "Pilot can see out of a closed, opaque, powered-off cockpit")
	mech.power = MECH_POWER_ON
	mech.update_all_pilot_vision()
	TEST_ASSERT_NULL(pilot.fullscreens["modular_mech_blind"], "Pilot blind with working sensors and the power on")

	// 85% damage: not wrecked, but past the 80% sensor limit.
	mech.head.take_part_damage(mech.head.max_damage * 0.85, BRUTE)
	TEST_ASSERT(!mech.head.is_wrecked(), "Test setup: sensors shouldn't be wrecked yet")
	TEST_ASSERT_NOTNULL(pilot.fullscreens["modular_mech_blind"], "Pilot can still see with sensors at 85% damage")
	mech.head.repair_part_damage(mech.head.max_damage, BRUTE)
	TEST_ASSERT_NULL(pilot.fullscreens["modular_mech_blind"], "Repairing the sensors didn't restore sight")

	mech.remove_occupant(pilot)
	TEST_ASSERT_NULL(pilot.fullscreens["modular_mech_blind"], "Blindness stayed after leaving")
	pilot.forceMove(run_loc_floor_bottom_left)

/// Locks: the hatch lock keeps the pilot in, access and DNA locks keep people out.
/datum/unit_test/modular_mech_locks

/datum/unit_test/modular_mech_locks/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.set_hatch(TRUE)
	mech.set_hatch_lock(TRUE)
	TEST_ASSERT(!mech.resisted_against(pilot), "Pilot could start getting out through a locked hatch")
	TEST_ASSERT(pilot in mech.occupants, "Pilot left through a locked hatch")
	mech.set_hatch_lock(FALSE)
	mech.mob_exit(pilot)
	TEST_ASSERT(!(pilot in mech.occupants), "Pilot couldn't leave through an unlocked hatch")
	TEST_ASSERT(!mech.hatch_closed, "Getting out didn't open the hatch")

	// A forced exit (destruction, death) gets through a locked hatch.
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.set_hatch(TRUE)
	mech.set_hatch_lock(TRUE)
	mech.mob_exit(pilot, TRUE, TRUE)
	TEST_ASSERT(!(pilot in mech.occupants), "Forced exit was stopped by the hatch lock")
	TEST_ASSERT(!mech.hatch_locked && !mech.hatch_closed, "Forced exit left the hatch locked or closed")

	// Getting in: closed hatch, access lock and DNA lock all refuse.
	pilot.forceMove(run_loc_floor_bottom_left)
	mech.forceMove(run_loc_floor_bottom_left)
	mech.set_hatch(TRUE)
	TEST_ASSERT(!mech.mob_try_enter(pilot), "Got in through a closed hatch")
	mech.set_hatch(FALSE)
	mech.operation_req_access = list(ACCESS_MARINE_CAPTAIN)
	TEST_ASSERT(!mech.operation_allowed(pilot), "Access lock let someone without access in")
	mech.operation_req_access = list()
	TEST_ASSERT(mech.operation_allowed(pilot), "Cleared access lock still refuses")
	mech.dna_lock = "not this pilot"
	TEST_ASSERT(!mech.mob_try_enter(pilot), "DNA lock let the wrong person in")
	TEST_ASSERT(!(pilot in mech.occupants), "DNA-locked exosuit has the wrong person inside")
	mech.dna_lock = null

/// Mounted energy weapons draw from the exosuit's cell and stop without one.
/datum/unit_test/modular_mech_weapon_power

/datum/unit_test/modular_mech_weapon_power/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/shooter = allocate_pilot()
	mech.power = MECH_POWER_ON
	// Mounted energy guns draw from the exosuit's cell on every shot.
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser/taser = mech.hardpoints[HARDPOINT_LEFT_SHOULDER]
	TEST_ASSERT(istype(taser), "Combat exosuit doesn't have its shoulder taser")
	TEST_ASSERT(taser.energy_drain > 0, "Test setup: taser should cost energy")
	var/turf/target = locate(mech.x, mech.y - 3, mech.z)

	var/charge_before = mech.cell.charge
	taser.current_firer = shooter // Normally set by action() before it checks.
	TEST_ASSERT(taser.action_checks(target), "Taser can't fire with a charged cell")
	taser.action(shooter, target, list())
	TEST_ASSERT(mech.cell.charge <= charge_before - taser.energy_drain, "Firing didn't take energy from the exosuit's cell")

	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(taser.cooldown_key))
	mech.cell.charge = taser.energy_drain - 1
	TEST_ASSERT(!taser.action_checks(target), "Taser fires with too little charge")

	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(taser.cooldown_key))
	var/obj/item/cell/cell = mech.cell
	cell.forceMove(run_loc_floor_bottom_left)
	mech.body.update_components()
	mech.refresh_parts()
	TEST_ASSERT(!taser.action_checks(target), "Taser fires with no cell")
	mech.process(1)
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_OFF, "Exosuit stayed powered with no cell")

/// Equipment overlays follow mounting and unmounting.
/datum/unit_test/modular_mech_equipment_icons

/datum/unit_test/modular_mech_equipment_icons/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/before = length(mech.get_equipment_overlays())
	TEST_ASSERT_EQUAL(before, 3, "Combat exosuit's laser, taser and flash aren't all drawn over the pilot")
	// The spotlight on its head goes behind the pilot, as on Bay.
	var/list/under_pilot = mech.get_equipment_overlays(under_pilot = TRUE)
	TEST_ASSERT_EQUAL(length(under_pilot), 1, "The combat exosuit's spotlight isn't drawn behind the pilot")
	var/list/drawn = mech.update_overlays()
	TEST_ASSERT(drawn.Find(under_pilot[1]) && drawn.Find(under_pilot[1]) < length(drawn) - 3, "The spotlight is drawn over everything")
	var/obj/item/mecha_parts/mecha_equipment/taser = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	taser.detach(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(length(mech.get_equipment_overlays()), before - 1, "Overlay stayed after unmounting")
	mech.install_system(taser, HARDPOINT_RIGHT_HAND)
	TEST_ASSERT_EQUAL(length(mech.get_equipment_overlays()), before, "Overlay didn't come back after remounting")

/// The pilot HUD tracks the exosuit and its buttons work.
/datum/unit_test/modular_mech_hud

/datum/unit_test/modular_mech_hud/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	TEST_ASSERT(pilot in mech.get_hud_viewers(), "The driver isn't a HUD viewer")
	mech.build_hud()
	mech.update_hud()

	// One button per hardpoint, following part changes.
	for(var/hardpoint in mech.hardpoints)
		TEST_ASSERT_NOTNULL(mech.hud_hardpoint_buttons[hardpoint], "No HUD button for [hardpoint]")
	TEST_ASSERT_EQUAL(length(mech.hud_hardpoint_buttons), length(mech.hardpoints), "HUD has buttons for hardpoints that don't exist")

	// Hardpoint button selects.
	var/atom/movable/screen/modular_mech/hardpoint/shoulder_button = mech.hud_hardpoint_buttons[HARDPOINT_LEFT_SHOULDER]
	shoulder_button.on_click(pilot, list())
	TEST_ASSERT_EQUAL(mech.selected_hardpoint, HARDPOINT_LEFT_SHOULDER, "Hardpoint button didn't select its hardpoint")
	TEST_ASSERT_EQUAL(shoulder_button.icon_state, "hardpoint_selected", "Selected hardpoint button isn't highlighted")

	// Toggles.
	var/atom/movable/screen/modular_mech/toggle/power/power_button = locate() in mech.hud_elements
	var/atom/movable/screen/modular_mech/toggle/hatch/hatch_button = locate() in mech.hud_elements
	var/atom/movable/screen/modular_mech/toggle/lock/lock_button = locate() in mech.hud_elements
	var/atom/movable/screen/modular_mech/toggle/sensors/sensor_button = locate() in mech.hud_elements
	var/atom/movable/screen/modular_mech/eject/eject_button = locate() in mech.hud_elements
	TEST_ASSERT(power_button && hatch_button && lock_button && sensor_button && eject_button, "A HUD button is missing")

	hatch_button.on_click(pilot, list())
	TEST_ASSERT(mech.hatch_closed, "HUD hatch button didn't close the hatch")
	TEST_ASSERT_EQUAL(hatch_button.icon_state, "small_enabled", "HUD hatch button didn't light up")
	lock_button.on_click(pilot, list())
	TEST_ASSERT(mech.hatch_locked, "HUD lock button didn't lock")
	TEST_ASSERT(!eject_button.owner.resisted_against(pilot), "Eject went through a locked hatch")
	lock_button.on_click(pilot, list())
	TEST_ASSERT(!mech.hatch_locked, "HUD lock button didn't unlock")

	// Sensors: need power; give the combat head's thermal vision; go away on power down and exit.
	TEST_ASSERT(!mech.toggle_sensors(pilot), "Sensors came on with the power off")
	mech.power = MECH_POWER_ON
	sensor_button.on_click(pilot, list())
	TEST_ASSERT(mech.sensors_working(), "HUD sensor button didn't turn sensors on")
	TEST_ASSERT(mech.head.vision_flags & SEE_MOBS, "Combat sensors don't give thermal vision")
	power_button.on_click(pilot, list())
	TEST_ASSERT_EQUAL(mech.power, MECH_POWER_OFF, "HUD power button didn't power down")
	TEST_ASSERT(!mech.sensors_working(), "Sensor vision stayed after powering down")
	mech.power = MECH_POWER_ON
	mech.update_all_pilot_vision()
	TEST_ASSERT(mech.sensors_working(), "Sensor vision didn't come back on power up")
	mech.head.take_part_damage(mech.head.max_damage, BRUTE)
	TEST_ASSERT(!mech.sensors_working(), "Sensor vision stayed with wrecked sensors")
	// Wrecked sensors: blind behind a shut hatch, but the pilot can still look out of an open one.
	var/was_closed = mech.hatch_closed
	mech.hatch_closed = TRUE
	TEST_ASSERT(mech.body.transparent_cabin || !mech.pilot_can_see(), "Pilot can see out of a shut cockpit with wrecked sensors")
	mech.hatch_closed = FALSE
	TEST_ASSERT(mech.pilot_can_see(), "Pilot can't see out of an open hatch with wrecked sensors")
	mech.hatch_closed = was_closed
	mech.head.repair_part_damage(mech.head.max_damage, BRUTE)

	// Damage diagram and power readout.
	var/atom/movable/screen/modular_mech/health/health = mech.hud_health
	TEST_ASSERT_EQUAL(length(health.overlays), 6, "Damage diagram doesn't show a head, body, two arms and two legs")
	TEST_ASSERT(findtext(mech.hud_power.maptext, "PWR"), "Power readout is blank")

	// Removing the arms removes the hand buttons.
	mech.remove_occupant(pilot)
	mech.remove_part(mech.left_arm, run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(mech.hud_hardpoint_buttons[HARDPOINT_LEFT_HAND], "Left hand button stayed after the arms came off")
	TEST_ASSERT_EQUAL(length(mech.hud_hardpoint_buttons), length(mech.hardpoints), "HUD buttons don't match hardpoints after a part change")
	pilot.forceMove(run_loc_floor_bottom_left)

/// Mounted guns fire from their own cell and refill it from the exosuit, only while powered.
/datum/unit_test/modular_mech_mounted_guns

/datum/unit_test/modular_mech_mounted_guns/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/shooter = allocate_pilot()
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/laser/laser = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT(istype(laser), "Combat exosuit doesn't have its mounted laser")
	TEST_ASSERT(!laser.can_attach(allocate(/obj/vehicle/sealed/mecha/combat/gygax)), "Mounted gun fits a normal mech")
	mech.power = MECH_POWER_ON
	// The HUD bar shows the exosuit's charge.
	TEST_ASSERT_EQUAL(laser.get_hud_status_value(), mech.cell.charge / mech.cell.maxcharge, "HUD bar doesn't show exosuit charge")
	// A shoulder taser fires once per click, from the exosuit's cell.
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser/taser = mech.hardpoints[HARDPOINT_LEFT_SHOULDER]
	var/mech_before = mech.cell.charge
	taser.action(shooter, locate(mech.x, mech.y - 3, mech.z), list())
	TEST_ASSERT(mech.cell.charge < mech_before, "Mounted taser didn't take exosuit power")
	// No exosuit cell: no shot.
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(taser.cooldown_key))
	var/obj/item/cell/mech_cell = mech.cell
	mech_cell.forceMove(run_loc_floor_bottom_left)
	mech.body.update_components()
	mech.refresh_parts()
	TEST_ASSERT(!taser.action_checks(locate(mech.x, mech.y - 3, mech.z)), "Mounted gun fires with no exosuit cell")
	TEST_ASSERT_EQUAL(laser.get_hud_status_value(), 0, "HUD bar shows charge with no cell")

/// The clamp picks up one loose object and puts it down again.
/datum/unit_test/modular_mech_clamp

/datum/unit_test/modular_mech_clamp/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	mech.power = MECH_POWER_ON
	var/obj/item/mecha_parts/mecha_equipment/modular_clamp/clamp = mech.hardpoints[HARDPOINT_LEFT_HAND]
	TEST_ASSERT(istype(clamp), "Power loader doesn't have its clamp")
	// Equipment only works in the direction the exosuit faces.
	mech.setDir(EAST)
	var/turf/next_turf = get_step(mech, EAST)
	var/obj/structure/closet/crate/crate = new(next_turf)
	TEST_ASSERT(clamp.can_grab(crate), "Clamp can't grab a crate")
	TEST_ASSERT(!clamp.can_grab(pilot), "Clamp can grab a person")
	crate.anchored = TRUE
	TEST_ASSERT(!clamp.can_grab(crate), "Clamp can grab an anchored crate")
	crate.anchored = FALSE

	clamp.action(pilot, crate, list())
	TEST_ASSERT_EQUAL(clamp.carrying, crate, "Clamp didn't pick up the crate")
	TEST_ASSERT_EQUAL(crate.loc, clamp, "Crate isn't in the clamp")
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(clamp.type))
	clamp.action(pilot, next_turf, list())
	TEST_ASSERT_NULL(clamp.carrying, "Clamp still holding after putting down")
	TEST_ASSERT_EQUAL(crate.loc, next_turf, "Crate wasn't put down on the clicked turf")

	// Unmounting drops whatever it holds.
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(clamp.type))
	clamp.action(pilot, crate, list())
	clamp.detach(run_loc_floor_bottom_left)
	TEST_ASSERT(isturf(crate.loc), "Unmounted clamp kept the crate")
	qdel(crate)
	qdel(clamp)
	qdel(mech)

/// Drill heads wear out, can be swapped, and the drill refuses without one.
/datum/unit_test/modular_mech_drill_heads

/datum/unit_test/modular_mech_drill_heads/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/powerloader)
	mech.power = MECH_POWER_ON
	var/obj/item/mecha_parts/mecha_equipment/drill/modular/drill = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT(istype(drill), "Power loader doesn't have its drill")
	TEST_ASSERT_NOTNULL(drill.head, "Drill came without a head")
	TEST_ASSERT(drill.action_checks(run_loc_floor_top_right), "Drill with a fresh head refuses to work")

	drill.head.durability = 0
	TEST_ASSERT(!drill.action_checks(run_loc_floor_top_right), "Drill works with a worn-out head")

	// Fitting a new head through the exosuit's maintenance panel.
	mech.construction_state = MECHA_OPEN_HATCH
	var/obj/item/mech_drill_head/old_head = drill.head
	var/obj/item/mech_drill_head/diamond/new_head = allocate(/obj/item/mech_drill_head/diamond)
	TEST_ASSERT(mech.try_install_subpart_from(new_head, null), "Drill head install not handled")
	TEST_ASSERT_EQUAL(drill.head, new_head, "New drill head wasn't fitted")
	TEST_ASSERT(old_head.loc != drill, "Old drill head wasn't removed")
	TEST_ASSERT(drill.action_checks(run_loc_floor_top_right), "Drill refuses with a new head")

	new_head.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(drill.head, "Drill still thinks it has a head after it was taken out")
	TEST_ASSERT(!drill.action_checks(run_loc_floor_top_right), "Drill works with no head")

/// The flash confuses people looking at the exosuit; the mender heals.
/datum/unit_test/modular_mech_flash_and_mender

/datum/unit_test/modular_mech_flash_and_mender/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/combat/combat = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	var/mob/living/carbon/human/bystander = new(get_step(combat, EAST))
	combat.power = MECH_POWER_ON
	var/obj/item/mecha_parts/mecha_equipment/mech_flash/flash = combat.hardpoints[HARDPOINT_RIGHT_SHOULDER]
	TEST_ASSERT(istype(flash), "Combat exosuit doesn't have its flash")
	var/charge_before = combat.cell.charge
	flash.action(pilot, bystander, list())
	TEST_ASSERT(bystander.IsConfused(), "Flash didn't confuse someone next to the exosuit")
	TEST_ASSERT(combat.cell.charge < charge_before, "Flash didn't use power")

	var/obj/vehicle/sealed/mecha/modular/premade/light/medic = allocate(/obj/vehicle/sealed/mecha/modular/premade/light)
	var/obj/item/mecha_parts/mecha_equipment/mender/mender = medic.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT(istype(mender), "Light exosuit doesn't have its mender")
	bystander.adjustBruteLoss(20)
	var/brute_before = bystander.getBruteLoss()
	mender.work_on(bystander, pilot)
	TEST_ASSERT(bystander.getBruteLoss() < brute_before, "Mender didn't heal")
	qdel(bystander)
	qdel(combat)

/// Ballistic shield blocks frontal hits; energy shield absorbs while powered and collapses when it can't pay.
/datum/unit_test/modular_mech_shields

/datum/unit_test/modular_mech_shields/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/shield = mech.hardpoints[HARDPOINT_LEFT_HAND]
	var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator = mech.hardpoints[HARDPOINT_BACK]
	TEST_ASSERT(istype(shield) && istype(generator), "Heavy exosuit is missing a shield")
	mech.setDir(NORTH)

	// Ballistic shield: folded it blocks nothing; raised, the front.
	TEST_ASSERT(!shield.raised, "Ballistic shield starts raised")
	TEST_ASSERT(!shield.covers(NORTH), "Folded ballistic shield blocks")
	TEST_ASSERT_NULL(mech.get_covering_plate(mech.body, NORTH), "Folded ballistic shield covers the chassis")
	TEST_ASSERT(shield.hud_instant_toggle(), "Ballistic shield isn't a one-click switch")
	shield.hud_toggle(null)
	TEST_ASSERT(!shield.raised, "Ballistic shield unfolded with the power off")
	mech.power = MECH_POWER_ON
	var/charge_before_raise = mech.cell.charge
	shield.hud_toggle(null)
	TEST_ASSERT(shield.raised, "Ballistic shield didn't raise")
	TEST_ASSERT_EQUAL(mech.cell.charge, charge_before_raise, "Raising the ballistic shield used power")
	// Back to off for the energy shield checks below, without power_down() folding the shield.
	mech.power = MECH_POWER_OFF
	TEST_ASSERT_EQUAL(shield.mech_overlay_state, "mech_shield_on", "Raised ballistic shield isn't drawn raised")
	TEST_ASSERT(modular_mech_overlay_exists(shield.mech_overlay_icon, "mech_shield_on_[shield.mounted_hardpoint]"), "No raised shield sprite for [shield.mounted_hardpoint]")
	TEST_ASSERT(modular_mech_overlay_exists(shield.mech_overlay_icon, "mech_shield_[shield.mounted_hardpoint]"), "No folded shield sprite for [shield.mounted_hardpoint]")
	TEST_ASSERT_EQUAL(shield.get_hud_state_text(), "UP", "HUD doesn't show the shield up")
	TEST_ASSERT(shield.covers(NORTH), "Ballistic shield doesn't cover the front")
	TEST_ASSERT(!shield.covers(SOUTH), "Ballistic shield covers the back")
	// A steel plate in front of the chassis and the arm holding it; the legs stick out below it.
	TEST_ASSERT_EQUAL(mech.get_covering_plate(mech.body, NORTH), shield, "Raised shield doesn't cover the chassis from the front")
	TEST_ASSERT_EQUAL(mech.get_covering_plate(mech.left_arm, NORTH), shield, "Raised shield doesn't cover the arm holding it")
	TEST_ASSERT_NULL(mech.get_covering_plate(mech.left_leg, NORTH), "Raised shield covers the legs")
	TEST_ASSERT_NULL(mech.get_covering_plate(mech.body, SOUTH), "Raised shield covers the back")
	TEST_ASSERT_EQUAL(mech.apply_shields(40, BRUTE, NORTH), 40, "The ballistic shield still soaks a share of hits behind the armour")
	// It stops what can't punch through it dead, dented; what can goes through, slowed.
	var/shield_hp = shield.obj_integrity
	var/list/rifle_hit = shield.plate_hit(25, BULLET, 5)
	TEST_ASSERT_EQUAL(rifle_hit[1], 0, "A rifle round got through the plate")
	TEST_ASSERT(shield.obj_integrity < shield_hp, "A stopped round didn't dent the plate")
	var/list/sniper_hit = shield.plate_hit(90, BULLET, 60)
	TEST_ASSERT(sniper_hit[1] > 0 && sniper_hit[1] < 90, "A heavy round didn't punch through slowed: [sniper_hit[1]] of 90")
	// A battered plate stops less.
	var/fresh_rating = shield.get_plate_rating(BULLET)
	shield.take_damage(shield.max_integrity / 2, BRUTE, null, FALSE)
	TEST_ASSERT(shield.get_plate_rating(BULLET) < fresh_rating, "A battered plate is as good as new")
	mech.left_arm.take_part_damage(mech.left_arm.max_damage, BRUTE)
	TEST_ASSERT(!shield.covers(NORTH), "Ballistic shield works with wrecked arms")
	TEST_ASSERT(!shield.raised, "Ballistic shield stayed up after its arm was wrecked and it fell off")

	// Energy shield: needs power to raise, absorbs while up, collapses on an empty cell.
	var/mob/living/carbon/human/pilot = allocate_pilot()
	generator.action(pilot, mech, list())
	TEST_ASSERT(!generator.activated, "Energy shield raised with the power off")
	mech.power = MECH_POWER_ON
	generator.action(pilot, mech, list())
	TEST_ASSERT(generator.activated, "Energy shield didn't raise")
	var/charge_before = mech.cell.charge
	var/left = mech.apply_shields(40, BRUTE, SOUTH)
	TEST_ASSERT(left < 40, "Raised energy shield absorbed nothing")
	TEST_ASSERT(mech.cell.charge < charge_before, "Energy shield absorbed for free")
	mech.cell.charge = 10
	mech.apply_shields(40, BRUTE, SOUTH)
	TEST_ASSERT(!generator.activated, "Energy shield stayed up when it couldn't pay")
	TEST_ASSERT_EQUAL(mech.apply_shields(40, BRUTE, SOUTH), 40, "Lowered energy shield still absorbs")

/// Shields through the real paths: a pilot's click raises the energy shield, a real bullet from the
/// front is blocked by the ballistic shield once (not twice), and the HUD button toggles the shield.
/// (The shield test above calls apply_shields() directly, which missed both of these.)
/datum/unit_test/modular_mech_shields_in_play

/datum/unit_test/modular_mech_shields_in_play/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/shield = mech.hardpoints[HARDPOINT_LEFT_HAND]
	var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator = mech.hardpoints[HARDPOINT_BACK]
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.setDir(NORTH)
	shield.set_raised(TRUE)
	// The bullet punches through the cockpit: keep the pilot out of its way, so it's all hull damage.
	mech.body.pilot_exposure = 0

	// Ballistic shield, real bullet from the north. The shield takes 3x what the hull takes
	// (75% blocked). If shields ran twice per bullet it would take far more.
	var/atom/movable/projectile/bullet = new(get_step(mech, NORTH))
	bullet.generate_bullet(GLOB.ammo_list[/datum/ammo/bullet/rifle])
	bullet.damage = 40
	bullet.penetration = 100
	bullet.setDir(SOUTH)
	bullet.starting_turf = get_turf(bullet)
	bullet.def_zone = BODY_ZONE_CHEST
	var/shield_before = shield.obj_integrity
	var/hull_before = mech.obj_integrity
	mech.bullet_act(bullet)
	var/shield_loss = shield_before - shield.obj_integrity
	var/hull_loss = hull_before - mech.obj_integrity
	TEST_ASSERT(shield_loss > 0, "A bullet punching through the ballistic shield didn't hole it")
	TEST_ASSERT(hull_loss > 0, "A bullet that overmatches the ballistic shield did no hull damage")
	qdel(bullet)

	// An ordinary rifle round off the same plate: stopped dead, the hull untouched.
	var/atom/movable/projectile/rifle_round = new(get_step(mech, NORTH))
	rifle_round.generate_bullet(GLOB.ammo_list[/datum/ammo/bullet/rifle])
	rifle_round.setDir(SOUTH)
	rifle_round.starting_turf = get_turf(rifle_round)
	rifle_round.def_zone = BODY_ZONE_CHEST
	shield_before = shield.obj_integrity
	hull_before = mech.obj_integrity
	mech.bullet_act(rifle_round)
	TEST_ASSERT_EQUAL(mech.obj_integrity, hull_before, "A rifle round got through the ballistic shield to the hull")
	TEST_ASSERT(shield.obj_integrity < shield_before, "A rifle round stopped by the ballistic shield didn't dent it")
	qdel(rifle_round)

	// Energy shield: select the back hardpoint and click a far tile, as a pilot would.
	mech.select_hardpoint(HARDPOINT_BACK)
	var/turf/far = locate(mech.x, mech.y + 3, mech.z) // In front: mechs ignore clicks behind them.
	modular_mech_test_click(pilot, far)
	sleep(1)
	TEST_ASSERT(generator.activated, "Clicking a far tile with the energy shield selected didn't raise it")
	// Clicking its selected hardpoint button lowers it.
	mech.build_hud()
	var/atom/movable/screen/modular_mech/hardpoint/back_button = mech.hud_hardpoint_buttons[HARDPOINT_BACK]
	back_button.on_click(pilot, list())
	TEST_ASSERT(!generator.activated, "Clicking the selected hardpoint button didn't lower the energy shield")

	mech.remove_occupant(pilot)
	pilot.forceMove(run_loc_floor_bottom_left)

/// Fixes from the first in-game test.
/datum/unit_test/modular_mech_feedback_fixes

/datum/unit_test/modular_mech_feedback_fixes/Run()
	// Mounted guns: a shot sets a cooldown, so a second click right away doesn't fire again,
	// and the shot can never hit its own exosuit.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/combat = allocate(/obj/vehicle/sealed/mecha/modular/premade/combat)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(combat)
	combat.add_occupant(pilot)
	combat.power = MECH_POWER_ON
	var/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/laser = combat.hardpoints[HARDPOINT_LEFT_SHOULDER]
	var/turf/target = locate(combat.x, combat.y - 3, combat.z)
	var/charge_before = combat.cell.charge
	laser.action(pilot, target, list())
	TEST_ASSERT(combat.cell.charge < charge_before, "Mounted taser didn't fire")
	charge_before = combat.cell.charge
	laser.action(pilot, target, list())
	TEST_ASSERT_EQUAL(combat.cell.charge, charge_before, "Mounted taser fired twice with no delay")
	TEST_ASSERT(laser.equip_cooldown >= 1 SECONDS, "Mounted gun cooldown is too short")

	// Examine: one hull damage line, and part damage is colour-coded.
	var/list/lines = combat.examine(pilot)
	var/hull_lines = 0
	for(var/line in lines)
		if(findtext(line, "damaged") && !findtext(line, "It has "))
			hull_lines++
		if(findtext(line, "It looks slightly damaged") || findtext(line, "It's fully intact"))
			TEST_FAIL("Examine still has the generic vehicle or mech damage line: [line]")
	TEST_ASSERT(hull_lines <= 1, "Examine has [hull_lines] hull damage lines")
	TEST_ASSERT(findtext(jointext(lines, ""), "color:"), "Part damage isn't colour-coded")

	// Power-up needs a real charge, not just any.
	combat.remove_occupant(pilot)
	pilot.forceMove(combat)
	combat.add_occupant(pilot)
	combat.power = MECH_POWER_OFF
	combat.cell.charge = 0.01
	TEST_ASSERT(!combat.power_up(pilot), "Powered up on a nearly flat cell")
	combat.cell.charge = combat.cell.maxcharge
	combat.remove_occupant(pilot)
	pilot.forceMove(run_loc_floor_bottom_left)

	// Equipment takes the paint of its part through its mask.
	combat.left_arm.color = "#ff0000"
	var/mutable_appearance/painted_laser = get_modular_mech_image("mech_lasercarbine_right hand", 'ntf_modular/icons/mecha/modular/mech_weapon_overlays.dmi', "#ff0000")
	TEST_ASSERT(length(painted_laser.overlays), "Painted equipment overlay has no paint layer")

	// Only chassis drawn for it show the pilot.
	var/obj/vehicle/sealed/mecha/modular/premade/heavy/heavy = allocate(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	var/mob/living/carbon/human/heavy_pilot = allocate_pilot()
	heavy_pilot.forceMove(heavy)
	heavy.add_occupant(heavy_pilot)
	heavy.hatch_closed = FALSE
	TEST_ASSERT(!length(heavy.get_pilot_overlays(FALSE)), "Heavy chassis draws the pilot, but its sprite has no room for one")
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/loader = allocate(/obj/vehicle/sealed/mecha/modular/premade/powerloader)
	TEST_ASSERT(loader.body.show_pilot, "Powerloader roll cage should show its pilot")
	heavy.remove_occupant(heavy_pilot)
	heavy_pilot.forceMove(run_loc_floor_bottom_left)

	// Wreckage looks wrecked: tipped over and charred, not a copy of the exosuit.
	var/turf/wreck_turf = get_turf(heavy)
	heavy.obj_destruction(0, BRUTE, MELEE)
	if(!QDELETED(heavy))
		qdel(heavy)
	var/obj/structure/mecha_wreckage/modular/wreck = locate() in wreck_turf
	TEST_ASSERT_NOTNULL(wreck, "No wreckage")
	var/matrix/upright = matrix()
	TEST_ASSERT(!(wreck.transform ~= upright), "Wreckage isn't tipped over")
	TEST_ASSERT(wreck.get_filter("wreck_char"), "Wreckage isn't charred")
	qdel(wreck)

/// /tg/ equipment settings that only existed in the tgui panel work from the HUD: clicking the
/// selected hardpoint's button switches them on and off, cycles modes, or reloads.
/datum/unit_test/modular_mech_tg_equipment_controls

/datum/unit_test/modular_mech_tg_equipment_controls/Run()
	var/mob/living/carbon/human/pilot = allocate_pilot()
	for(var/equip_type in list(
		/obj/item/mecha_parts/mecha_equipment/generator,
		/obj/item/mecha_parts/mecha_equipment/repair_droid,
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot,
	))
		var/obj/vehicle/sealed/mecha/modular/premade/combat/mech = new(run_loc_floor_bottom_left)
		pilot.forceMove(mech)
		mech.add_occupant(pilot)
		mech.power = MECH_POWER_ON
		var/obj/item/mecha_parts/mecha_equipment/equip = new equip_type(mech)
		equip.required_software = null // Testing the control, not the software check.
		var/list/free = mech.get_free_hardpoints_for(equip)
		TEST_ASSERT(length(free), "[equip_type] has no free hardpoint on a combat exosuit")
		var/hardpoint = free[1]
		TEST_ASSERT(mech.install_system(equip, hardpoint), "Couldn't mount [equip_type]")
		TEST_ASSERT(equip.can_hud_toggle(), "[equip_type] has no HUD control")
		mech.build_hud()
		var/atom/movable/screen/modular_mech/hardpoint/button = mech.hud_hardpoint_buttons[hardpoint]
		var/was_active = equip.activated
		var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/gun = equip
		if(istype(gun))
			gun.projectiles = 0
		// An unfuelled generator switches itself off on its next process tick, which can land
		// inside the sleep below.
		var/obj/item/mecha_parts/mecha_equipment/generator/generator = equip
		if(istype(generator))
			generator.fuel.amount = 10
		// Likewise a repair droid with nothing to repair.
		if(istype(equip, /obj/item/mecha_parts/mecha_equipment/repair_droid))
			mech.obj_integrity = mech.max_integrity - 100
		button.on_click(pilot, list(RIGHT_CLICK = "1")) // right-click: use the control
		sleep(1)
		if(istype(gun))
			TEST_ASSERT(gun.projectiles > 0, "HUD didn't reload [equip_type]")
		else
			TEST_ASSERT_NOTEQUAL(equip.activated, was_active, "HUD didn't switch [equip_type]")
			if(equip.activated)
				TEST_ASSERT(datum_flags_check(equip), "[equip_type] switched on but isn't running")
		mech.remove_occupant(pilot)
		pilot.forceMove(run_loc_floor_bottom_left)
		qdel(mech)

	// The sleeper has a control (eject or check the patient) on modular exosuits.
	var/obj/item/mecha_parts/mecha_equipment/medical/sleeper/sleeper = allocate(/obj/item/mecha_parts/mecha_equipment/medical/sleeper)
	TEST_ASSERT(sleeper.can_hud_toggle(), "Sleeper has no HUD control")

/// TRUE if `thing` is on a processing subsystem.
/datum/unit_test/modular_mech_tg_equipment_controls/proc/datum_flags_check(datum/thing)
	return (thing.datum_flags & DF_ISPROCESSING)

/// Every buildable modular exosuit item can be bought from requisitions, and so can every premade.
/datum/unit_test/modular_mech_designs

/datum/unit_test/modular_mech_designs/Run()
	var/list/buildable = list()
	buildable += subtypesof(/obj/item/mech_part/chassis)
	buildable += subtypesof(/obj/item/mech_part/arms)
	buildable += subtypesof(/obj/item/mech_part/legs)
	buildable += subtypesof(/obj/item/mech_part/sensors)
	buildable += subtypesof(/obj/item/mech_software_board)
	buildable += /obj/item/mech_software_module
	buildable += typesof(/obj/item/mech_drill_head)
	buildable += /obj/item/mech_decal_kit
	buildable += typesof(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted) - /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted
	buildable += /obj/item/mecha_parts/mecha_equipment/modular_clamp
	buildable += /obj/item/mecha_parts/mecha_equipment/drill/modular
	buildable += /obj/item/mecha_parts/mecha_equipment/mech_flash
	buildable += /obj/item/mecha_parts/mecha_equipment/mender
	buildable += /obj/item/mecha_parts/mecha_equipment/medical/sleeper
	buildable += /obj/item/mecha_parts/mecha_equipment/ballistic_shield
	buildable += /obj/item/mecha_parts/mecha_equipment/shield_generator
	buildable += /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow
	buildable += /obj/item/mecha_parts/mecha_equipment/stun_baton
	buildable += subtypesof(/obj/vehicle/sealed/mecha/modular/premade)
	// Built into a chassis, never bought on their own.
	buildable -= typesof(/obj/item/mech_part/arms/integrated)

	var/list/sold = list()
	for(var/pack_type in subtypesof(/datum/supply_packs/modular_exosuit))
		var/datum/supply_packs/pack = new pack_type
		if(!pack.name)
			continue
		TEST_ASSERT(pack.cost > 0, "[pack_type] costs nothing")
		sold |= pack.contains
	for(var/item_type in buildable)
		TEST_ASSERT(item_type in sold, "[item_type] can't be bought from requisitions")

	// Limbs arrive ready to fit; a chassis still needs its cell.
	var/obj/item/mech_part/legs/printed = allocate(/obj/item/mech_part/legs/powerloader)
	TEST_ASSERT(printed.ready_to_install(), "Fresh legs need something fitted: [english_list(printed.get_missing_parts())]")
	var/obj/item/mech_part/chassis/printed_body = allocate(/obj/item/mech_part/chassis/powerloader)
	TEST_ASSERT(!printed_body.ready_to_install(), "A fresh chassis already has a cell")

/// A pilot's click is consumed by the mech: no click cooldown, so equipment do_afters survive.
/// (Before the fix, every pilot click fell through to the blocked-hands branch of ClickOn, set a
/// click cooldown, and cancelled the drill/clamp/RCD/sleeper do_after it had just started.)
/datum/unit_test/modular_mech_pilot_clicks

/datum/unit_test/modular_mech_pilot_clicks/Run()
	// NTF mechs act on mouse down. A pilot's press doesn't set a click cooldown, so equipment
	// do_afters survive it.
	for(var/mech_type in list(/obj/vehicle/sealed/mecha/modular/premade/powerloader, /obj/vehicle/sealed/mecha/combat/gygax))
		var/obj/vehicle/sealed/mecha/mech = new mech_type(run_loc_floor_bottom_left)
		var/mob/living/carbon/human/pilot = allocate_pilot()
		pilot.forceMove(mech)
		mech.add_occupant(pilot)
		if(istype(mech, /obj/vehicle/sealed/mecha/modular))
			var/obj/vehicle/sealed/mecha/modular/modular_mech = mech
			modular_mech.set_hand_armed(HARDPOINT_LEFT_HAND, TRUE)
		pilot.next_move = 0
		modular_mech_test_click(pilot, get_step(mech, mech.dir))
		TEST_ASSERT(pilot.next_move <= world.time, "[mech_type]: a pilot click set a click cooldown, which cancels equipment do_afters")
		mech.remove_occupant(pilot)
		pilot.forceMove(run_loc_floor_bottom_left)
		qdel(mech)

	// The clamp's do_after survives a real click.
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/loader = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/driver = allocate_pilot()
	driver.forceMove(loader)
	loader.add_occupant(driver)
	loader.power = MECH_POWER_ON
	loader.setDir(EAST)
	var/obj/structure/closet/crate/crate = new(get_step(loader, EAST))
	var/obj/item/mecha_parts/mecha_equipment/modular_clamp/clamp = loader.hardpoints[HARDPOINT_LEFT_HAND]
	loader.set_hand_armed(HARDPOINT_LEFT_HAND, TRUE)
	modular_mech_test_click(driver, crate)
	sleep(2 SECONDS)
	TEST_ASSERT_EQUAL(clamp.carrying, crate, "Clamp didn't finish picking up the crate after a real click")
	clamp.drop_carried(run_loc_floor_bottom_left)
	loader.remove_occupant(driver)
	driver.forceMove(run_loc_floor_bottom_left)
	qdel(crate)
	qdel(loader)

/// A pilot's mouse press on `target`, the way NTF mechs receive clicks.
/proc/modular_mech_test_click(mob/pilot, atom/target, params = "")
	pilot.next_click = 0
	SEND_SIGNAL(pilot, COMSIG_MOB_MOUSEDOWN, target, isturf(target) ? target : (isturf(target.loc) ? target.loc : null), null, params)

/// The pilot's mouse button coming back up.
/proc/modular_mech_test_release(mob/pilot, params = "")
	SEND_SIGNAL(pilot, COMSIG_MOB_MOUSEUP, null, null, null, params)




#endif
