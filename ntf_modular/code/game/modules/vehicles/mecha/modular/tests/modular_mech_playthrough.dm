// Ported from Daedalus. Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/**
 * Scripted playthrough of the modular exosuit loop, driven through the same entry points a
 * player's clicks use: stack recipes, items and tools via melee_attack_chain, pilot clicks via
 * ClickOn, HUD buttons, action buttons and movement relays. Built from a chassis, not a frame.
 *
 * Every step is logged to tests.log as "PLAYTHROUGH:". Checks are soft: a failed step is recorded
 * and the playthrough carries on, so one run shows everything that breaks.
 *
 * Known gaps (no real client in unit tests): climbing in is done with add_occupant(), because
 * moved_inside() requires a client; tgui buttons are pressed through a fake window (press()); hardpoint choices with more than
 * one option need a client, so the first item is mounted directly.
 *
 * Run alone: powershell -File WorkInProgress\modular_mechs\run_tests.ps1 -Playthrough
 */
/datum/unit_test/modular_mech_playthrough
	var/list/problems = list()
	var/mob/living/carbon/human/player

/datum/unit_test/modular_mech_playthrough/proc/say(text)
	log_test("PLAYTHROUGH: [text]")

/datum/unit_test/modular_mech_playthrough/proc/check(condition, text)
	if(condition)
		say("  ok: [text]")
		return TRUE
	say("  PROBLEM: [text]")
	problems += text
	return FALSE

/// Puts `item` in the player's hand and clicks `target` with it, as a player would.
/datum/unit_test/modular_mech_playthrough/proc/use(obj/item/item, atom/target, params = "")
	if(item.loc != player)
		// Put down whatever else is held so the item really ends up in a hand (ID access checks
		// look at held items, and a full pair of hands would leave it on the floor).
		player.drop_all_held_items()
		player.put_in_hands(item)
	item.melee_attack_chain(player, target, params)

/// TRUE once the player is out of `mech`.
/datum/unit_test/modular_mech_playthrough/proc/is_out(obj/vehicle/sealed/mecha/mech)
	return !(player in mech.occupants)

/// Waits up to `timeout` for `condition` to return TRUE.
/datum/unit_test/modular_mech_playthrough/proc/wait_until(datum/callback/condition, timeout = 5 SECONDS)
	var/end = world.time + timeout
	while(world.time < end && !condition.Invoke())
		sleep(1)

/// Presses a tgui button on `target`, as if its window were open and the player clicked it.
/datum/unit_test/modular_mech_playthrough/proc/press(datum/target, action, list/params = list())
	var/datum/tgui/window = new(player, target, "playthrough")
	window.status = UI_INTERACTIVE
	. = target.ui_act(action, params, window, window.state)
	qdel(window)

/// The pilot clicks `target` from inside the exosuit.
/datum/unit_test/modular_mech_playthrough/proc/pilot_click(atom/target, params = "")
	player.next_click = 0
	player.next_move = 0
	modular_mech_test_click(player, target, params)

/datum/unit_test/modular_mech_playthrough/Run()
	player = allocate_pilot()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/north = get_step(start, NORTH)
	var/turf/east = get_step(start, EAST)
	usr = player

	// Tools used throughout.
	var/obj/item/tool/wrench/wrench = new(start)
	var/obj/item/tool/weldingtool/experimental/welder = new(start)
	var/obj/item/stack/cable_coil/cable = new(start, 30)

	// ---------------------------------------------------------------- Parts
	say("1. Fit sub-parts to the parts")
	var/obj/item/mech_part/chassis/powerloader/body = new(start)
	var/obj/item/mech_part/arms/powerloader/arms = new(start)
	var/obj/item/mech_part/arms/powerloader/right_arm = new(start)
	var/obj/item/mech_part/legs/powerloader/legs = new(start)
	var/obj/item/mech_part/legs/powerloader/right_leg = new(start)
	var/obj/item/mech_part/sensors/powerloader/head = new(start)
	check(legs.ready_to_install() && right_leg.ready_to_install() && arms.ready_to_install() && right_arm.ready_to_install(), "arms and legs ready as they come")
	use(new /obj/item/cell/high(start), body)
	check(body.ready_to_install(), "cell fitted to chassis")
	var/obj/item/mech_software_module/module = new(start)
	use(new /obj/item/mech_software_board/utility(start), module)
	use(new /obj/item/mech_software_board/engineering(start), module)
	check(length(module.installed_software) == 2, "two boards loaded into the control module")
	use(module, head)
	check(head.ready_to_install() && head.software == module, "control module fitted to sensors")

	say("2. Wrench the chassis down: it becomes a bare exosuit")
	use(wrench, body)
	var/obj/vehicle/sealed/mecha/modular/mech = locate() in start
	if(!check(mech && mech.body == body, "chassis became an exosuit"))
		return finish()
	check(mech.parts_accessible(), "new exosuit has its maintenance panel open")
	check(mech.is_complete(), "a bare chassis can already be piloted (everything else is optional)")

	say("3. Fit legs, arms and sensors")
	// Legs come one at a time: aim at the side each one goes on.
	player.zone_selected = BODY_ZONE_L_LEG
	use(legs, mech)
	player.zone_selected = BODY_ZONE_R_LEG
	use(right_leg, mech)
	player.zone_selected = BODY_ZONE_CHEST
	check(mech.left_leg == legs && mech.right_leg == right_leg, "a leg fitted to each side, by where the player aimed")
	player.zone_selected = BODY_ZONE_L_ARM
	use(arms, mech)
	player.zone_selected = BODY_ZONE_R_ARM
	use(right_arm, mech)
	player.zone_selected = BODY_ZONE_CHEST
	check(mech.left_arm == arms && mech.right_arm == right_arm, "an arm fitted to each side, by where the player aimed")
	use(head, mech)
	check(mech.head == head, "sensors fitted")

	say("4. Paint")
	var/obj/item/toy/crayon/exosuit_painter/can = new(start)
	player.put_in_hands(can)
	can.paint_color = "#cc3333"
	use(can, mech)
	check(body.color == "#cc3333" && legs.color == "#cc3333" && right_leg.color == "#cc3333" && right_arm.color == "#cc3333", "all fitted parts painted")

	say("5. Close maintenance: crowbar, wrench, screwdriver")
	var/obj/item/tool/crowbar/crowbar = new(start)
	use(crowbar, mech)
	check(mech.construction_state == MECHA_LOOSE_BOLTS, "maintenance hatch closed")
	use(wrench, mech)
	check(mech.construction_state == MECHA_SECURE_BOLTS, "bolts secured")
	var/obj/item/card/id/id = new(start)
	use(id, mech)
	check(mech.construction_state == MECHA_SECURE_BOLTS, "an ID swipe does nothing: there's no card reader")
	var/obj/item/tool/screwdriver/screwdriver = new(start)
	use(screwdriver, mech)
	check(mech.construction_state == MECHA_LOCKED, "screwdriver locked maintenance (no access needed)")
	check(mech.obj_integrity == mech.max_integrity, "exosuit at full integrity")
	check(mech.power == MECH_POWER_OFF, "exosuit starts powered off")

	// ---------------------------------------------------------------- Piloting
	say("8. Climb in (add_occupant: no client in tests), power up from the HUD")
	player.forceMove(mech)
	mech.add_occupant(player)
	check(player in mech.get_hud_viewers(), "player is the driver")
	mech.build_hud()
	mech.update_hud()
	var/atom/movable/screen/modular_mech/toggle/power/power_button = locate() in mech.hud_elements
	power_button.on_click(player, list())
	check(mech.power == MECH_POWER_TRANSITION, "HUD power button started powering up")
	sleep(2 SECONDS)
	check(mech.power == MECH_POWER_ON, "HUD power button powered up")

	say("9. Walk north and back")
	var/turf/before = get_turf(mech)
	for(var/i in 1 to 2)
		COOLDOWN_RESET(mech, cooldown_vehicle_move)
		mech.relaymove(player, NORTH)
	check(get_turf(mech) == north, "exosuit turned and stepped north")
	for(var/i in 1 to 2)
		COOLDOWN_RESET(mech, cooldown_vehicle_move)
		mech.relaymove(player, SOUTH)
	check(get_turf(mech) == before, "exosuit came back")

	say("10. Hatch: close, lock, try to eject, unlock")
	var/atom/movable/screen/modular_mech/toggle/hatch/hatch_button = locate() in mech.hud_elements
	var/atom/movable/screen/modular_mech/toggle/lock/lock_button = locate() in mech.hud_elements
	hatch_button.on_click(player, list())
	lock_button.on_click(player, list())
	check(mech.hatch_closed && mech.hatch_locked, "hatch closed and locked")
	var/atom/movable/screen/modular_mech/eject/eject = locate() in mech.hud_elements
	eject.on_click(player, list())
	sleep(1 SECONDS)
	check(player in mech.occupants, "locked hatch kept the pilot in")
	lock_button.on_click(player, list())
	check(!mech.hatch_locked, "hatch unlocked")

	say("11. Get out (HUD eject button)")
	eject.on_click(player, list())
	wait_until(CALLBACK(src, PROC_REF(is_out), mech))
	check(!(player in mech.occupants) && isturf(player.loc), "pilot got out")
	check(!mech.hatch_closed, "hatch opened on the way out")
	check(mech.power == MECH_POWER_ON, "exosuit stays powered after the pilot gets out")

	// ---------------------------------------------------------------- Maintenance
	say("12. Maintenance: screwdriver unlocks, wrench, crowbar")
	use(screwdriver, mech)
	check(mech.construction_state == MECHA_SECURE_BOLTS, "screwdriver unlocked maintenance")
	use(wrench, mech)
	check(mech.construction_state == MECHA_LOOSE_BOLTS, "bolts loosened")
	use(crowbar, mech)
	check(mech.construction_state == MECHA_OPEN_HATCH, "maintenance hatch open")

	say("13. Mount a drill (direct: two free hands would prompt) and a clamp (by hand)")
	var/obj/item/mecha_parts/mecha_equipment/drill/modular/drill = new(start)
	check(mech.install_system(drill, HARDPOINT_RIGHT_HAND), "drill mounted in the right hand")
	var/obj/item/mecha_parts/mecha_equipment/modular_clamp/clamp = new(start)
	use(clamp, mech)
	check(mech.hardpoints[HARDPOINT_LEFT_HAND] == clamp, "clamp mounted by hand into the left hand")

	say("14. Close maintenance")
	use(crowbar, mech)
	use(wrench, mech)
	use(screwdriver, mech)
	check(mech.construction_state == MECHA_LOCKED, "screwdriver locked maintenance again")

	// ---------------------------------------------------------------- Working
	say("15. Back in, powered, clamp a crate")
	player.forceMove(mech)
	mech.add_occupant(player)
	// It stayed on while empty; only power it up if something turned it off.
	if(mech.power != MECH_POWER_ON)
		power_button.on_click(player, list())
		sleep(2 SECONDS)
	check(mech.power == MECH_POWER_ON, "still powered on climbing back in")
	var/obj/structure/closet/crate/crate = new(north)
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.relaymove(player, NORTH)
	check(mech.dir == NORTH, "turned to face the crate")
	var/atom/movable/screen/modular_mech/hardpoint/left_hand_button = mech.hud_hardpoint_buttons[HARDPOINT_LEFT_HAND]
	left_hand_button.on_click(player, list())
	check(mech.armed_hands[HARDPOINT_LEFT_HAND], "left hand button armed the clamp")
	say("  state: dir [dir2text(mech.dir)], crate [dir2text(get_dir(mech, crate))], power [mech.power], use [mech.can_use_equipment(player, clamp)], checks [clamp.action_checks(crate)], grab [clamp.can_grab(crate)], maint [mech.construction_state], ctrl [(player in mech.return_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT))], click_equip [mech.get_click_equipment(player, list())]")
	pilot_click(crate)
	// Regression: the click must not set a click cooldown, which would cancel the clamp's do_after.
	check(player.next_move <= world.time, "pilot click didn't put the pilot on click cooldown")
	sleep(2 SECONDS)
	check(clamp.carrying == crate, "clamp picked up the crate")
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(clamp.type))
	pilot_click(north)
	sleep(1)
	check(crate.loc == north, "crate put down in front")

	say("16. Drill a wall to the east (right click)")
	var/turf/wall = east.ChangeTurf(/turf/closed/wall)
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.relaymove(player, EAST)
	check(mech.dir == EAST, "turned to face the wall")
	var/atom/movable/screen/modular_mech/hardpoint/right_hand_button = mech.hud_hardpoint_buttons[HARDPOINT_RIGHT_HAND]
	right_hand_button.on_click(player, list())
	check(mech.armed_hands[HARDPOINT_RIGHT_HAND], "right hand button armed the drill")
	var/durability_before = drill.head.durability
	say("  state: wall [wall.type] [dir2text(get_dir(mech, wall))], checks [drill.action_checks(wall)], click_equip [mech.get_click_equipment(player, list(RIGHT_CLICK = "1"))]")
	pilot_click(wall, "right=1")
	sleep(10 SECONDS)
	say("  after: east is [get_step(mech, EAST)?.type]")
	check(!istype(get_step(mech, EAST), /turf/closed/wall), "drill cut through the wall")
	check(drill.head.durability < durability_before, "drill head wore down")
	get_step(mech, EAST).ChangeTurf(/turf/open/floor/iron)

	// ---------------------------------------------------------------- Damage
	say("17. Shoot the legs until they break")
	// Wrecked legs can topple the exosuit and throw the pilot out; that's covered by
	// modular_mech_toppling. Keep this run on its feet so the repair steps are predictable.
	legs.trips_when_damaged = FALSE
	right_leg.trips_when_damaged = FALSE
	var/shots = 0
	while(!(legs.is_wrecked() && right_leg.is_wrecked()) && shots < 80 && !QDELETED(mech))
		var/atom/movable/projectile/laser = new(get_turf(mech))
		laser.generate_bullet(GLOB.ammo_list[/datum/ammo/energy/lasgun/marine])
		laser.starting_turf = get_turf(laser)
		laser.def_zone = legs.is_wrecked() ? BODY_ZONE_R_LEG : BODY_ZONE_L_LEG
		// Aimed shots, so the loop stays short: the zone is rolled once, here, and kept.
		mech.rolled_projectile = laser
		mech.rolled_zone = laser.def_zone
		mech.bullet_act(laser)
		qdel(laser)
		shots++
	check(legs.is_wrecked() && right_leg.is_wrecked(), "both legs wrecked after [shots] shots")
	var/turf/legs_turf = get_turf(mech)
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.relaymove(player, EAST)
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	mech.relaymove(player, EAST)
	check(get_turf(mech) == legs_turf, "exosuit can't walk on wrecked legs")

	say("18. Break the sensors: the loader's cage is open, so the pilot can still see out")
	mech.head.take_part_damage(mech.head.max_damage, BRUTE)
	mech.update_all_pilot_vision()
	check(!player.fullscreens["modular_mech_blind"], "pilot still sees out of the open cage")

	say("19. Get out, repair with the welder and cable")
	player.put_in_hands(welder)
	if(!welder.isOn())
		welder.attack_self(player)
	say("  state: in [(player in mech.occupants)], locked [mech.hatch_locked], ejecting [mech.is_currently_ejecting], do_actions [json_encode(player.do_actions)]")
	eject = locate() in mech.hud_elements
	eject.on_click(player, list())
	wait_until(CALLBACK(src, PROC_REF(is_out), mech))
	say("  after eject: in [(player in mech.occupants)], loc [player.loc]")
	check(!(player in mech.occupants), "pilot got out of the damaged exosuit")
	// Wrecked legs often give way under it. Lever it back up before working on it.
	if(mech.flipped)
		say("  it fell over when its legs gave way: levering it upright")
		use(crowbar, mech)
		check(!mech.flipped, "crowbar levered the toppled exosuit upright")
	use(screwdriver, mech)
	use(wrench, mech)
	use(crowbar, mech)
	var/welds = 0
	while((legs.brute_damage || right_leg.brute_damage || mech.head.brute_damage) && welds < 40)
		use(welder, mech)
		welds++
	check(!legs.brute_damage && !right_leg.brute_damage && !mech.head.brute_damage, "welding cleared the physical damage after [welds] welds")
	var/rewires = 0
	while((legs.burn_damage || right_leg.burn_damage || mech.head.burn_damage) && rewires < 40)
		use(cable, mech)
		rewires++
	check(!legs.burn_damage && !right_leg.burn_damage, "burn damage rewired after [rewires] uses")
	check(!legs.is_wrecked() && !right_leg.is_wrecked() && !mech.head.is_wrecked(), "legs and sensors working again (lasers burn: welding alone isn't enough)")

	// ---------------------------------------------------------------- Salvage
	say("20. Destroy it and salvage the wreck")
	mech.pending_hit_zone = BODY_ZONE_CHEST // Unaimed hits can land on a limb, which spares the exosuit.
	mech.take_damage(mech.max_integrity * 10, BRUTE, MELEE)
	var/obj/structure/mecha_wreckage/modular/wreck = locate() in get_turf(start)
	if(check(wreck, "wreckage left behind"))
		var/salvage_before = length(wreck.crowbar_salvage)
		use(crowbar, wreck)
		check(length(wreck.crowbar_salvage) < salvage_before || !salvage_before, "crowbar pried something out ([salvage_before] salvageable)")
		qdel(wreck)
	finish()

/datum/unit_test/modular_mech_playthrough/proc/finish()
	usr = null
	say("Done. [length(problems)] problem(s).")
	for(var/problem in problems)
		TEST_FAIL("Playthrough: [problem]")

#endif
