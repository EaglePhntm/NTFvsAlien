// Ported from Daedalus. Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/*
 * Modular exosuit tests for the parts ported from CEV-Eris: the crawler chassis (built-in claws,
 * no sensors, no hatch, cover from the front), the cubical chassis, the crossbow and the stun baton.
 */

/// The crawler: claws built in, no arms or sensors, no hatch, runs its own software, front cover.
/datum/unit_test/modular_mech_crawler

/datum/unit_test/modular_mech_crawler/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/crawler/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/crawler)
	var/obj/item/mech_part/arms/claws = mech.left_arm
	TEST_ASSERT(istype(claws, /obj/item/mech_part/arms/integrated/crawler), "Crawler has no built-in claws")
	TEST_ASSERT_EQUAL(mech.right_arm, claws, "Crawler claws don't fill both sides")
	TEST_ASSERT((HARDPOINT_LEFT_HAND in mech.hardpoints) && (HARDPOINT_RIGHT_HAND in mech.hardpoints), "Crawler has no hands")
	TEST_ASSERT_NULL(mech.head, "Crawler has sensors")
	TEST_ASSERT(!(claws in mech.get_removable_parts()), "Built-in claws can be pried off")
	TEST_ASSERT_NULL(claws.get_mech_image(), "Built-in claws are drawn over the chassis sprite")
	TEST_ASSERT(MECH_SOFTWARE_WEAPONS in mech.get_software(), "Crawler doesn't run weapons software without sensors")
	TEST_ASSERT_NOTNULL(mech.body.software, "Crawler's control module isn't in its chassis")

	// The control module comes out of the chassis and goes back in, taking its software with it.
	mech.construction_state = MECHA_OPEN_HATCH
	var/obj/item/mech_software_module/module = mech.body.software
	var/list/removable = mech.get_removable_subparts()
	var/offered = FALSE
	for(var/label in removable)
		if(removable[label] == module)
			offered = TRUE
	TEST_ASSERT(offered, "Chassis control module isn't offered for removal")
	module.forceMove(run_loc_floor_bottom_left)
	mech.body.update_components()
	mech.refresh_parts()
	TEST_ASSERT(!(MECH_SOFTWARE_WEAPONS in mech.get_software()), "Software stayed after the control module came out")
	TEST_ASSERT(mech.try_install_subpart_from(module, null), "Control module install wasn't handled")
	TEST_ASSERT_EQUAL(module.loc, mech.body, "Control module didn't go into the chassis of a sensorless exosuit")
	TEST_ASSERT(MECH_SOFTWARE_WEAPONS in mech.get_software(), "Refitted control module gives no software")
	// Boards load into the chassis's module.
	var/obj/item/mech_software_board/medical/board = allocate(/obj/item/mech_software_board/medical)
	// Free a slot (it came with weapons and utility boards).
	var/obj/item/mech_software_board/utility/utility_board = locate() in module
	utility_board.forceMove(run_loc_floor_bottom_left)
	module.update_software()
	TEST_ASSERT(mech.try_install_subpart_from(board, null), "Board install wasn't handled")
	TEST_ASSERT(MECH_SOFTWARE_MEDICAL in mech.get_software(), "Board loaded into the chassis's module gives no software")
	mech.construction_state = MECHA_LOCKED
	mech.power = MECH_POWER_ON
	var/obj/item/mecha_parts/mecha_equipment/baton = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT(mech.can_use_equipment(null, baton), "Crawler can't use the weapon in its claws")
	TEST_ASSERT(mech.force > 0, "Crawler claws can't punch")

	// No arms or sensors go on.
	var/obj/item/mech_part/arms/combat/arm = allocate(/obj/item/mech_part/arms/combat)
	TEST_ASSERT(!mech.install_part(arm, FALSE, MECH_SIDE_LEFT), "Fitted an arm to a crawler")
	var/obj/item/mech_part/sensors/combat/head = allocate(/obj/item/mech_part/sensors/combat)
	TEST_ASSERT(!mech.install_part(head), "Fitted sensors to a crawler")
	var/mob/living/carbon/human/viewer = allocate_pilot()
	var/examine_text = "[mech.examine(viewer).Join()]"
	TEST_ASSERT(!findtext(examine_text, "no sensors") && !findtext(examine_text, "no arms"), "Examine asks for parts a crawler can't take")

	// No hatch: always open, can't be locked, pilot sees out.
	TEST_ASSERT(!mech.set_hatch(TRUE, null), "Closed a crawler's hatch")
	TEST_ASSERT(!mech.hatch_closed, "Crawler's cockpit is shut")
	TEST_ASSERT(!mech.set_hatch_lock(TRUE, null), "Locked a crawler's hatch")
	TEST_ASSERT(mech.pilot_can_see(), "Crawler pilot can't see out")
	TEST_ASSERT(!mech.enclosed, "Crawler counts as a sealed cockpit")

	// Cover from the front, a little from the sides, none from behind.
	var/obj/item/mech_part/chassis/body = mech.body
	TEST_ASSERT_EQUAL(body.get_pilot_coverage(NORTH, NORTH), 100, "Crawler pilot isn't fully covered from the front")
	TEST_ASSERT_EQUAL(body.get_pilot_coverage(EAST, NORTH), 45, "Side cover isn't 1.5x the base")
	TEST_ASSERT_EQUAL(body.get_pilot_coverage(SOUTH, NORTH), 0, "Crawler pilot is covered from behind")

	// Hits on the claws wreck them but never tear them off.
	for(var/i in 1 to 30)
		mech.pending_hit_zone = BODY_ZONE_L_ARM
		mech.take_damage(30, BRUTE, MELEE)
	TEST_ASSERT(claws.is_wrecked(), "Built-in claws never wrecked")
	TEST_ASSERT_EQUAL(claws.owner, mech, "Built-in claws were shot off")

	// Repairs go to the part aimed at: weld the claws, then the chassis.
	mech.body.take_part_damage(60, BRUTE)
	mech.construction_state = MECHA_OPEN_HATCH
	var/mob/living/carbon/human/mechanic = allocate_pilot()
	mechanic.forceMove(get_step(mech, EAST))
	var/obj/item/tool/weldingtool/experimental/welder = allocate(/obj/item/tool/weldingtool/experimental)
	mechanic.put_in_hands(welder)
	welder.attack_self(mechanic)
	mechanic.zone_selected = BODY_ZONE_R_ARM
	TEST_ASSERT_EQUAL(mech.get_repair_target(mechanic, BRUTE), claws, "Welding aimed at an arm doesn't go to the claws")
	var/claws_before = claws.brute_damage
	mech.welder_act(mechanic, welder)
	TEST_ASSERT(claws.brute_damage < claws_before, "Welding didn't repair the claws")
	TEST_ASSERT(!claws.is_wrecked(), "Welded claws are still wrecked")
	mechanic.zone_selected = BODY_ZONE_CHEST
	TEST_ASSERT_EQUAL(mech.get_repair_target(mechanic, BRUTE), mech.body, "Welding aimed at the chest doesn't go to the chassis")
	var/body_before = mech.body.brute_damage
	mech.welder_act(mechanic, welder)
	TEST_ASSERT(mech.body.brute_damage < body_before, "Welding didn't repair the chassis")
	mech.construction_state = MECHA_LOCKED

	// A fresh crawler chassis comes with its claws when it's set up.
	var/obj/item/mech_part/chassis/crawler/loose = allocate(/obj/item/mech_part/chassis/crawler)
	loose.prebuild()
	var/obj/vehicle/sealed/mecha/modular/bare = loose.deploy_chassis(run_loc_floor_bottom_left)
	TEST_ASSERT(istype(bare.left_arm, /obj/item/mech_part/arms/integrated/crawler), "A deployed crawler chassis has no claws")
	TEST_ASSERT_NOTNULL(loose.get_mech_image(), "Crawler chassis has no on-exosuit sprite")
	TEST_ASSERT_NOTNULL(get_modular_mech_mask(loose.get_mech_state(), loose.on_mech_icon, "[loose.icon_state]_mask"), "Crawler chassis can't be painted")
	qdel(bare)

/// The cubical chassis: a sealed box with shoulders and a back.
/datum/unit_test/modular_mech_cubical

/datum/unit_test/modular_mech_cubical/Run()
	var/obj/item/mech_part/chassis/cubical/body = allocate(/obj/item/mech_part/chassis/cubical)
	body.prebuild()
	var/obj/vehicle/sealed/mecha/modular/mech = body.deploy_chassis(run_loc_floor_bottom_left)
	TEST_ASSERT(mech.enclosed, "Cubical cockpit isn't sealed")
	TEST_ASSERT(HARDPOINT_LEFT_SHOULDER in mech.hardpoints, "Cubical chassis has no shoulders")
	TEST_ASSERT_NOTNULL(body.get_mech_image(), "Cubical chassis has no on-exosuit sprite")
	TEST_ASSERT_NOTNULL(body.get_broken_state(), "Cubical chassis has no broken sprite")
	TEST_ASSERT_NOTNULL(get_modular_mech_mask(body.get_mech_state(), body.on_mech_icon, "[body.icon_state]_mask"), "Cubical chassis can't be painted")
	TEST_ASSERT(mech.set_hatch(TRUE, null), "Couldn't close the cubical chassis's hatch")
	qdel(mech)

/// The crossbow: loaded with material, fires bolts that hit as hard as their material.
/datum/unit_test/modular_mech_crossbow

/datum/unit_test/modular_mech_crossbow/Run()
	var/mob/living/carbon/human/loader = allocate_pilot()
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/crossbow = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow)
	TEST_ASSERT_EQUAL(length(crossbow.bolts), 0, "Crossbow starts loaded")

	var/obj/item/stack/sheet/metal/iron = allocate(/obj/item/stack/sheet/metal, null, 12)
	crossbow.load_bolts(iron, loader)
	TEST_ASSERT_EQUAL(length(crossbow.bolts), 2, "12 metal sheets didn't make 2 bolts")
	TEST_ASSERT_EQUAL(iron.get_amount(), 2, "Loading used the wrong number of sheets")
	var/obj/item/stack/rods/rods = allocate(/obj/item/stack/rods, null, 5)
	crossbow.load_bolts(rods, loader)
	TEST_ASSERT_EQUAL(length(crossbow.bolts), 4, "5 rods didn't make 2 bolts")
	var/obj/item/stack/sheet/plasteel/plasteel = allocate(/obj/item/stack/sheet/plasteel, null, 50)
	crossbow.load_bolts(plasteel, loader)
	TEST_ASSERT_EQUAL(length(crossbow.bolts), 7, "Crossbow didn't fill to 7 bolts")
	TEST_ASSERT_EQUAL(plasteel.get_amount(), 35, "Filling with plasteel used the wrong amount")
	TEST_ASSERT(!crossbow.has_room(), "A full crossbow has room")

	// Almost anything makes bolts; stats come from the material's own values.
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/second = allocate(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow)
	for(var/sheet_type in list(/obj/item/stack/sheet/glass, /obj/item/stack/sheet/mineral/plastic, /obj/item/stack/sheet/cloth, /obj/item/stack/sheet/wood))
		var/obj/item/stack/sheet/sheet = allocate(sheet_type, null, 5)
		TEST_ASSERT(second.load_bolts(sheet, loader), "[sheet_type] wasn't taken as bolt material")
	TEST_ASSERT_EQUAL(length(second.bolts), 4, "Glass, plastic, cloth and wood didn't each make a bolt")
	var/obj/item/stack/cable_coil/cable = allocate(/obj/item/stack/cable_coil, null, 30)
	TEST_ASSERT_NULL(get_modular_mech_bolt_material(cable), "Cable was taken as bolt material")
	var/list/iron_stats = get_modular_mech_bolt_material(iron)
	var/list/plasteel_stats = get_modular_mech_bolt_material(plasteel)
	TEST_ASSERT_EQUAL(iron_stats[3], 30, "Metal bolts don't do 30 damage")
	TEST_ASSERT(plasteel_stats[3] > iron_stats[3] && plasteel_stats[4] > iron_stats[4], "Plasteel bolts aren't better than metal")
	var/list/cloth_bolt = second.bolts[3]
	TEST_ASSERT(cloth_bolt[2] < iron_stats[3], "Cloth bolts hit as hard as metal")

	// Mounted: sheets on the exosuit go into it, it fires the last bolt loaded, and its stats.
	var/obj/vehicle/sealed/mecha/modular/premade/crawler/mech = new(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/mounted = mech.hardpoints[HARDPOINT_LEFT_HAND]
	TEST_ASSERT(istype(mounted), "Crawler premade has no crossbow")
	TEST_ASSERT_EQUAL(length(mounted.bolts), 7, "Crawler premade's crossbow isn't loaded")
	mounted.bolts = list() // Empty it to test loading.
	mounted.projectiles = 0
	var/obj/item/stack/sheet/mineral/diamond/diamond = allocate(/obj/item/stack/sheet/mineral/diamond, null, 5)
	loader.forceMove(get_step(mech, EAST))
	loader.put_in_hands(diamond)
	mech.attackby(diamond, loader)
	TEST_ASSERT_EQUAL(length(mounted.bolts), 1, "Sheets on the exosuit didn't load its crossbow")
	TEST_ASSERT_EQUAL(mounted.get_hud_state_text(), "1/7", "Crossbow HUD count is wrong")

	var/atom/movable/projectile/bolt = new(get_turf(mech))
	bolt.generate_bullet(GLOB.ammo_list[/datum/ammo/bullet/exosuit_bolt])
	mounted.apply_weapon_modifiers(bolt, null)
	var/list/diamond_stats = GLOB.modular_mech_bolt_materials[/obj/item/stack/sheet/mineral/diamond]
	TEST_ASSERT_EQUAL(bolt.damage, diamond_stats[3], "Diamond bolt doesn't do diamond damage")
	TEST_ASSERT_EQUAL(bolt.penetration, diamond_stats[4], "Diamond bolt doesn't have diamond armour penetration")
	qdel(bolt)

	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.setDir(NORTH) // Mech weapons only fire into their front arc.
	mounted.action(pilot, locate(mech.x, mech.y + 4, mech.z), list())
	TEST_ASSERT_EQUAL(length(mounted.bolts), 0, "Firing didn't use a bolt")
	TIMER_COOLDOWN_END(mech, COOLDOWN_MECHA_EQUIPMENT(mounted.cooldown_key))
	TEST_ASSERT(!mounted.action(pilot, locate(mech.x, mech.y + 4, mech.z), list()), "Fired with no bolts")
	mech.remove_occupant(pilot)
	qdel(mech)

/// The stun baton: switched on with power, stuns what it hits, switches off with the power.
/datum/unit_test/modular_mech_stun_baton

/datum/unit_test/modular_mech_stun_baton/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/crawler/mech = new(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/stun_baton/baton = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT(istype(baton), "Crawler premade has no stun baton")
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.setDir(NORTH)
	var/mob/living/carbon/human/victim = allocate_pilot(get_step(mech, NORTH))

	TEST_ASSERT(!baton.set_active(TRUE), "Baton switched on with the power off")
	mech.power = MECH_POWER_ON
	TEST_ASSERT(!baton.action(pilot, victim, list()), "An inactive baton did something")
	// Clicking its hand's button arms the hand (it isn't a one-click switch), which lights the baton.
	TEST_ASSERT(!baton.hud_instant_toggle(), "Baton's button switches it instead of arming the hand")
	mech.build_hud()
	var/atom/movable/screen/modular_mech/hardpoint/hand_box = mech.hud_hardpoint_buttons[HARDPOINT_RIGHT_HAND]
	hand_box.on_click(pilot, list())
	TEST_ASSERT(mech.armed_hands[HARDPOINT_RIGHT_HAND], "Clicking the baton's hand didn't arm it")
	TEST_ASSERT(baton.baton_active, "Arming the baton's hand didn't switch it on")
	TEST_ASSERT_EQUAL(baton.mech_overlay_state, "mech_baton", "Lit baton isn't drawn lit")
	TEST_ASSERT(modular_mech_overlay_exists(baton.mech_overlay_icon, "mech_baton_right hand"), "No lit baton sprite for the right hand")

	// A real right click with the armed hand, on the victim's tile, zaps them.
	var/charge_before = mech.cell.charge
	pilot.next_click = 0
	modular_mech_test_click(pilot, get_turf(victim), "right=1;button=right")
	sleep(2)
	TEST_ASSERT(victim.getStaminaLoss() > 0 || victim.IsParalyzed(), "Right click with the armed baton hand didn't stun")
	TEST_ASSERT(mech.cell.charge < charge_before, "Baton zap was free")

	mech.power_down()
	TEST_ASSERT(!baton.baton_active, "Baton stayed on after the power went")
	// NTF mechs block their pilots' hands. The crawler's open seat mustn't tip a pilot out for that.
	sleep(1.5 SECONDS)
	TEST_ASSERT(pilot in mech.occupants, "The pilot fell out of the crawler's open seat")
	mech.power_up(pilot)
	TEST_ASSERT(baton.baton_active, "Baton in an armed hand didn't light up again at power-up")
	mech.set_hand_armed(HARDPOINT_RIGHT_HAND, FALSE, pilot)
	TEST_ASSERT(!baton.baton_active, "Making the hand safe didn't switch the baton off")
	mech.remove_occupant(pilot)
	qdel(mech)


#endif
