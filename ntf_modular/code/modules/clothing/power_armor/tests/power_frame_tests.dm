// Powered frame unit tests. Only compiled into unit test builds.
#if defined(UNIT_TESTS)

#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif
#ifndef TEST_ASSERT_EQUAL
#define TEST_ASSERT_EQUAL(a, b, message) do { \
	var/lhs = ##a; \
	var/rhs = ##b; \
	if (lhs != rhs) { \
		return Fail("Expected [isnull(lhs) ? "null" : lhs] to be equal to [isnull(rhs) ? "null" : rhs].[message ? " [message]" : ""]"); \
	} \
} while (FALSE)
#endif

/// A human with a HUD, as a player's mob has, in a marine uniform.
/datum/unit_test/proc/allocate_frame_wearer(atom/location)
	var/mob/living/carbon/human/wearer = location ? allocate(/mob/living/carbon/human, location) : allocate(/mob/living/carbon/human)
	if(!wearer.hud_used)
		wearer.hud_used = new /datum/hud(wearer)
	wearer.equip_to_slot_or_del(new /obj/item/clothing/under/marine, SLOT_W_UNIFORM)
	return wearer

/// Fits `plate_type` to `suit` the way a starting attachment is fitted.
/datum/unit_test/proc/fit_plate(obj/item/clothing/suit/modular/suit, plate_type)
	var/datum/component/attachment_handler/handler = suit.GetComponent(/datum/component/attachment_handler)
	var/obj/item/plate = new plate_type(get_turf(suit))
	handler.handle_attachment(plate, null, TRUE)
	return plate

/datum/unit_test/proc/wear_frame(mob/living/carbon/human/wearer, obj/item/clothing/suit/modular/suit)
	return wearer.equip_to_slot_if_possible(suit, SLOT_WEAR_SUIT, TRUE, FALSE, FALSE)

/// Exoskeletons are powered frames; other modular armor isn't.
/datum/unit_test/power_frame_types

/datum/unit_test/power_frame_types/Run()
	for(var/frame_type in list(/obj/item/clothing/suit/modular, /obj/item/clothing/suit/modular/hardsuit_exoskeleton, /obj/item/clothing/suit/modular/vsd_exoskeleton, /obj/item/clothing/suit/modular/vsd_exoskeleton/nt, /obj/item/clothing/suit/modular/goon, /obj/item/clothing/suit/modular/jaeger, /obj/item/clothing/suit/modular/jaeger/heavy))
		var/obj/item/clothing/suit/modular/suit = allocate(frame_type)
		TEST_ASSERT(suit.power, "[frame_type] isn't a powered frame")
		TEST_ASSERT(suit.power.cell, "[frame_type] has no cell")
		TEST_ASSERT_EQUAL(suit.equip_delay_self, POWER_ARMOR_SEAL_TIME, "[frame_type] doesn't take [POWER_ARMOR_SEAL_TIME / 10] seconds to put on")
	for(var/vest_type in list(/obj/item/clothing/suit/modular/xenonauten, /obj/item/clothing/suit/modular/som, /obj/item/clothing/suit/modular/tdf, /obj/item/clothing/suit/modular/rownin))
		var/obj/item/clothing/suit/modular/vest = allocate(vest_type)
		TEST_ASSERT(!vest.power, "[vest_type] became a powered frame")
	// The bare XM-02 frame has no plating; the Mk.II's is built in.
	var/obj/item/clothing/suit/modular/bare = allocate(/obj/item/clothing/suit/modular)
	for(var/name in POWER_ARMOR_SECTIONS)
		var/datum/power_section/section = bare.power.sections[name]
		TEST_ASSERT(!section.has_plating(), "A bare XM-02 frame has [name] plating")
	var/obj/item/clothing/suit/modular/jaeger/mk2 = allocate(/obj/item/clothing/suit/modular/jaeger)
	for(var/name in POWER_ARMOR_SECTIONS)
		var/datum/power_section/section = mk2.power.sections[name]
		TEST_ASSERT(section.has_plating(), "A Jaeger Mk.II has no built-in [name] plating")

/// Wearing: normal equip, frame armor on the limbs, HUD doll, your own backpack and helmet.
/datum/unit_test/power_frame_wear

/datum/unit_test/power_frame_wear/Run()
	var/mob/living/carbon/human/wearer = allocate_frame_wearer()
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular, get_turf(wearer))
	var/obj/item/storage/backpack/marine/pack = allocate(/obj/item/storage/backpack/marine)
	var/obj/item/clothing/head/modular/helmet = allocate(/obj/item/clothing/head/modular)
	var/datum/limb/chest = wearer.get_limb(BODY_ZONE_CHEST)
	var/bare_armor = chest.soft_armor.getRating(BULLET)

	TEST_ASSERT(wear_frame(wearer, suit), "Couldn't put on a bare XM-02 frame")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(pack, SLOT_BACK, TRUE, FALSE, FALSE), "Couldn't wear a backpack with the frame")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(helmet, SLOT_HEAD, TRUE, FALSE, FALSE), "Couldn't wear a helmet with the frame")
	TEST_ASSERT_EQUAL(suit.power.wearer, wearer, "The frame didn't start up when put on")
	TEST_ASSERT_EQUAL(wearer.get_power_frame(), suit.power, "get_power_frame() doesn't find it")
	TEST_ASSERT(chest.soft_armor.getRating(BULLET) > bare_armor, "The bare frame gives no armor")
	TEST_ASSERT(suit.power.hud_doll in wearer.hud_used.infodisplay, "No integrity doll on the HUD")
	TEST_ASSERT(findtext(suit.power.hud_doll.maptext, "PWR"), "The doll doesn't show power")
	var/list/doll_states = icon_states(suit.power.hud_doll.icon)
	TEST_ASSERT(("frame" in doll_states) && ("legs" in doll_states), "Doll icon states unreadable")

	var/atom/movable/screen/power_armor_doll/doll = suit.power.hud_doll
	wearer.temporarilyRemoveItemFromInventory(suit, TRUE)
	TEST_ASSERT_EQUAL(suit.power.wearer, null, "The frame stayed on after being taken off")
	TEST_ASSERT_EQUAL(chest.soft_armor.getRating(BULLET), bare_armor, "The frame left its armor on the chest")
	TEST_ASSERT(!(doll in wearer.hud_used.infodisplay), "The doll stayed on the HUD")
	TEST_ASSERT_EQUAL(wearer.back, pack, "Taking the frame off took the backpack too")

/// Handling starts at a baseline and gets heavier with the plates fitted.
/datum/unit_test/power_frame_handling

/datum/unit_test/power_frame_handling/Run()
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular)
	var/datum/power_frame/frame = suit.power
	var/bare_side = frame.side_knockdown_chance()
	var/bare_getup = frame.getup_multiplier()
	var/bare_drain = frame.idle_drain()
	var/bare_trip = frame.trip_multiplier()
	fit_plate(suit, /obj/item/armor_module/armor/chest/marine/assault)
	fit_plate(suit, /obj/item/armor_module/armor/arms/marine)
	fit_plate(suit, /obj/item/armor_module/armor/legs/marine)
	TEST_ASSERT(frame.get_weight() > 0.6, "Heavy plates didn't add weight ([frame.get_weight()])")
	TEST_ASSERT(frame.side_knockdown_chance() < bare_side, "Heavy plating didn't make the frame steadier")
	TEST_ASSERT(frame.getup_multiplier() > bare_getup, "Heavy plating didn't make getting up slower")
	TEST_ASSERT(frame.idle_drain() > bare_drain, "Heavy plating didn't draw more power")
	TEST_ASSERT(frame.trip_multiplier() > bare_trip, "Heavy plating didn't make the frame clumsier")
	for(var/name in POWER_ARMOR_SECTIONS)
		var/datum/power_section/section = frame.sections[name]
		TEST_ASSERT(section.has_plating(), "Fitting plates didn't plate the [name]")

/// Plating soaks hits and wears; worn plating protects less; plates keep their damage off the frame.
/datum/unit_test/power_frame_plating

/datum/unit_test/power_frame_plating/Run()
	var/mob/living/carbon/human/wearer = allocate_frame_wearer()
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular, get_turf(wearer))
	var/obj/item/armor_module/armor/chest/marine/assault/chest_plate = fit_plate(suit, /obj/item/armor_module/armor/chest/marine/assault)
	wear_frame(wearer, suit)
	var/datum/power_section/torso = suit.power.sections[POWER_ARMOR_TORSO]
	var/datum/power_section/arms = suit.power.sections[POWER_ARMOR_ARMS]

	// 60 bullet armor on the chest (plate 50, frame 10) leaves 6 of 15; the plate soaks 7.5.
	wearer.apply_damage(15, BRUTE, BODY_ZONE_CHEST, BULLET)
	TEST_ASSERT_EQUAL(wearer.getBruteLoss(), 0, "A rifle-grade hit got through assault chest plating")
	TEST_ASSERT(torso.integrity < torso.max_integrity, "The soaked hit didn't wear the chest plate")
	// Bare arms soak nothing.
	wearer.apply_damage(20, BRUTE, BODY_ZONE_L_ARM, BULLET)
	TEST_ASSERT(wearer.getBruteLoss() > 0, "A bare frame arm soaked a hit")
	TEST_ASSERT(!arms.has_plating(), "Bare arms count as plated")
	// Pre-armored damage (as projectiles pass it) still meets the threshold.
	var/brute_before = wearer.getBruteLoss()
	suit.power.pending_armor_type = BULLET
	wearer.apply_damage(6, BRUTE, BODY_ZONE_CHEST)
	suit.power.pending_armor_type = null
	TEST_ASSERT_EQUAL(wearer.getBruteLoss(), brute_before, "A small pre-armored hit got through")
	wearer.apply_damage(200, BRUTE, BODY_ZONE_CHEST, BULLET)
	TEST_ASSERT(wearer.getBruteLoss() > brute_before, "A huge hit didn't get through")

	// Wrecked plating protects less and soaks nothing; repairs restore it.
	torso.repair(torso.max_integrity)
	var/datum/limb/chest = wearer.get_limb(BODY_ZONE_CHEST)
	var/armor_whole = chest.soft_armor.getRating(BULLET)
	torso.take_damage(torso.max_integrity)
	TEST_ASSERT(torso.is_broken(), "Chest plating didn't break")
	TEST_ASSERT(chest.soft_armor.getRating(BULLET) < armor_whole, "Wrecked chest plating protects as well as whole")
	TEST_ASSERT_EQUAL(torso.get_threshold(BULLET), 0, "Wrecked plating still soaks")
	torso.repair(torso.max_integrity)
	TEST_ASSERT_EQUAL(chest.soft_armor.getRating(BULLET), armor_whole, "Repaired plating didn't restore the armor")

	// A plate keeps its damage when taken off, and brings it back when refitted.
	torso.take_damage(50)
	var/damaged_integrity = torso.integrity
	wearer.temporarilyRemoveItemFromInventory(suit, TRUE)
	var/datum/component/attachment_handler/handler = suit.GetComponent(/datum/component/attachment_handler)
	handler.finish_detach(chest_plate, handler.attachment_data_by_slot[ATTACHMENT_SLOT_CHESTPLATE], wearer)
	TEST_ASSERT(!torso.has_plating(), "The torso kept its plating with the plate off")
	TEST_ASSERT_EQUAL(chest_plate.pa_integrity, damaged_integrity, "The plate forgot its damage")
	handler.handle_attachment(chest_plate, null, TRUE)
	TEST_ASSERT_EQUAL(torso.integrity, damaged_integrity, "The refitted plate came back repaired")
	TEST_ASSERT_EQUAL(suit.power.section_for_zone(BODY_ZONE_HEAD), torso, "Nanopaste would go to an undamaged section")
	handler = null

/// The Jaeger Mk.II's built-in plating soaks hits too.
/datum/unit_test/power_frame_integrated

/datum/unit_test/power_frame_integrated/Run()
	var/mob/living/carbon/human/wearer = allocate_frame_wearer()
	var/obj/item/clothing/suit/modular/jaeger/suit = allocate(/obj/item/clothing/suit/modular/jaeger, get_turf(wearer))
	wear_frame(wearer, suit)
	var/datum/power_section/legs = suit.power.sections[POWER_ARMOR_LEGS]
	wearer.apply_damage(8, BRUTE, BODY_ZONE_L_LEG, BULLET)
	TEST_ASSERT(legs.integrity < legs.max_integrity, "A hit on the legs didn't wear the built-in plating")

/// Knockdowns: never from the front, sometimes from behind, always with no power or after an EMP.
/datum/unit_test/power_frame_knockdown

/datum/unit_test/power_frame_knockdown/Run()
	var/mob/living/carbon/human/wearer = allocate_frame_wearer()
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular, get_turf(wearer))
	wear_frame(wearer, suit)
	var/datum/power_frame/frame = suit.power
	wearer.setDir(NORTH)

	frame.record_hit(null, "melee", NORTH)
	wearer.Knockdown(2 SECONDS)
	TEST_ASSERT(!wearer.IsKnockdown(), "Knocked down from the front")
	frame.record_hit(null, "melee", NORTH)
	wearer.Paralyze(2 SECONDS)
	TEST_ASSERT(!wearer.IsParalyzed(), "Paralyzed from the front")
	TEST_ASSERT_EQUAL(frame.facing_side(EAST), POWER_ARMOR_FROM_SIDE, "East isn't the side of a north-facing wearer")

	// From behind, a knockdown that lands lasts longer than usual.
	var/landed = FALSE
	for(var/i in 1 to 40)
		frame.record_hit(null, "melee", SOUTH)
		wearer.Knockdown(2 SECONDS)
		if(wearer.IsKnockdown())
			landed = TRUE
			break
	TEST_ASSERT(landed, "40 knockdowns from behind at [frame.back_knockdown_chance()]% and none landed")
	TEST_ASSERT(wearer.AmountKnockdown() > 2 SECONDS, "Knockdown in a frame wasn't longer than usual")
	wearer.SetKnockdown(0)

	// EMP: stability control is gone, the wearer drops what they hold.
	var/obj/item/tool/wrench/held = allocate(/obj/item/tool/wrench)
	wearer.put_in_active_hand(held)
	suit.emp_act(EMP_HEAVY)
	TEST_ASSERT(frame.is_emped(), "EMP didn't affect the frame")
	TEST_ASSERT(held.loc != wearer, "EMP didn't make the wearer drop their item")
	frame.record_hit(null, "melee", NORTH)
	wearer.Knockdown(2 SECONDS)
	TEST_ASSERT(wearer.IsKnockdown(), "Knockdown from the front was resisted during an EMP")
	wearer.SetKnockdown(0)
	frame.end_emp()
	frame.emp_until = 0

	// No power, no gyros.
	frame.cell.charge = 0
	frame.check_power_state()
	frame.record_hit(null, "melee", NORTH)
	wearer.Knockdown(2 SECONDS)
	TEST_ASSERT(wearer.IsKnockdown(), "Knockdown from the front was resisted with no power")

/// Pulling works; aggressive grabs don't while powered.
/datum/unit_test/power_frame_grab

/datum/unit_test/power_frame_grab/Run()
	var/mob/living/carbon/human/wearer = allocate_frame_wearer()
	var/mob/living/carbon/human/grabber = allocate_frame_wearer()
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular, get_turf(wearer))
	wear_frame(wearer, suit)
	usr = grabber // start_pulling() wants a usr, as from a click.
	grabber.start_pulling(wearer)
	TEST_ASSERT_EQUAL(grabber.pulling, wearer, "Couldn't pull someone in a frame")
	grabber.setGrabState(GRAB_AGGRESSIVE)
	TEST_ASSERT_EQUAL(grabber.grab_state, GRAB_PASSIVE, "Got an aggressive grab on a powered frame")
	suit.power.cell.charge = 0
	suit.power.check_power_state()
	grabber.setGrabState(GRAB_AGGRESSIVE)
	TEST_ASSERT_EQUAL(grabber.grab_state, GRAB_AGGRESSIVE, "An unpowered frame still resisted a grab")
	grabber.stop_pulling()

/// Alarms watch the mounted backpack; cutting a wire silences one; no power, no alarms.
/datum/unit_test/power_frame_alarms

/datum/unit_test/power_frame_alarms/Run()
	var/mob/living/carbon/human/wearer = allocate_frame_wearer()
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular, get_turf(wearer))
	wear_frame(wearer, suit)
	var/datum/power_frame/frame = suit.power

	frame.check_alarms()
	TEST_ASSERT(findtext(frame.last_alarm, "No storage mounted"), "No alarm without a backpack (got [frame.last_alarm])")
	var/obj/item/storage/backpack/marine/pack = allocate(/obj/item/storage/backpack/marine)
	wearer.equip_to_slot_if_possible(pack, SLOT_BACK, TRUE, FALSE, FALSE)
	frame.alarm_cooldowns = list()
	frame.check_alarms()
	TEST_ASSERT(findtext(frame.last_alarm, "Storage empty"), "No alarm for an empty backpack (got [frame.last_alarm])")

	for(var/i in 1 to 3)
		var/obj/item/ammo_magazine/magazine = allocate(/obj/item/ammo_magazine/rifle)
		magazine.forceMove(pack)
	TEST_ASSERT_EQUAL(frame.count_backpack_stock()["ammo"], 3, "Backpack ammo miscounted")
	frame.alarm_cooldowns = list()
	frame.last_alarm = null
	frame.check_alarms()
	TEST_ASSERT(findtext(frame.last_alarm, "medical"), "No medical alarm with no meds (got [frame.last_alarm])")

	suit.wires.cut(WIRE_PA_MEDS)
	frame.alarm_cooldowns = list()
	frame.last_alarm = null
	frame.check_alarms()
	TEST_ASSERT_EQUAL(frame.last_alarm, null, "Alarm sounded with its wire cut")

	wearer.set_lying_angle(90)
	frame.alarm_cooldowns = list()
	frame.check_alarms()
	TEST_ASSERT(findtext(frame.last_alarm, "Wearer down"), "No alarm for a wearer lying down (got [frame.last_alarm])")
	wearer.set_lying_angle(0)

	frame.cell.charge = 0
	frame.check_power_state()
	frame.alarm_cooldowns = list()
	frame.last_alarm = null
	frame.check_alarms()
	TEST_ASSERT_EQUAL(frame.last_alarm, null, "Unpowered frame sounded an alarm")

/// The shoulder lamp needs power and goes out in an EMP.
/datum/unit_test/power_frame_lamp

/datum/unit_test/power_frame_lamp/Run()
	var/mob/living/carbon/human/wearer = allocate_frame_wearer()
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular, get_turf(wearer))
	wear_frame(wearer, suit)
	var/datum/power_frame/frame = suit.power
	suit.turn_light(wearer, TRUE)
	TEST_ASSERT(suit.light_on, "Lamp didn't turn on")
	suit.emp_act(EMP_LIGHT)
	TEST_ASSERT(!suit.light_on, "Lamp survived an EMP")
	frame.end_emp()
	frame.emp_until = 0
	frame.cell.charge = 0
	frame.check_power_state()
	sleep(1.1 SECONDS) // turn_light() cooldown.
	TEST_ASSERT_EQUAL(suit.turn_light(wearer, TRUE), NO_LIGHT_STATE_CHANGE, "Lamp lit with no power")
	TEST_ASSERT(!suit.light_on, "Lamp turned on with no power")

/// Damaged legs trip on stairs, clutter and water; face down in water, the wearer can't breathe.
/datum/unit_test/power_frame_terrain

/datum/unit_test/power_frame_terrain/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/east = get_step(start, EAST)
	var/turf/far_east = get_step(east, EAST)
	var/mob/living/carbon/human/wearer = allocate_frame_wearer(start)
	var/obj/item/clothing/suit/modular/suit = allocate(/obj/item/clothing/suit/modular, start)
	fit_plate(suit, /obj/item/armor_module/armor/legs/marine)
	wear_frame(wearer, suit)
	var/datum/power_frame/frame = suit.power
	var/datum/power_section/legs = frame.sections[POWER_ARMOR_LEGS]

	TEST_ASSERT_EQUAL(frame.footing_risk(), 0, "Sound legs have a trip risk")
	var/obj/structure/stairs/stairs = allocate(/obj/structure/stairs, east)
	wearer.Move(east, EAST)
	TEST_ASSERT(!wearer.IsKnockdown(), "Sound legs tripped on the stairs")
	wearer.forceMove(start)

	legs.take_damage(legs.max_integrity)
	TEST_ASSERT(frame.trip_chance("stairs") > frame.trip_chance("clutter"), "Stairs aren't the riskiest footing")
	// A huge trip chance: rig it by making the frame very heavy.
	suit.slowdown += 100
	wearer.setDir(EAST)
	wearer.Move(east, EAST)
	TEST_ASSERT_EQUAL(frame.last_trip_cause, "stairs", "Wrecked legs didn't trip on the stairs")
	TEST_ASSERT(wearer.IsKnockdown(), "Tripping on the stairs didn't knock the wearer down")
	wearer.SetKnockdown(0)
	wearer.set_lying_angle(0)
	qdel(stairs)

	wearer.forceMove(start)
	frame.last_trip_cause = null
	allocate(/obj/item/tool/screwdriver, east)
	wearer.Move(east, EAST)
	TEST_ASSERT_EQUAL(frame.last_trip_cause, null, "Tripped over a small item")
	wearer.forceMove(start)
	var/obj/item/clutter = allocate(/obj/item/storage/backpack/marine, east)
	wearer.Move(east, EAST)
	TEST_ASSERT_EQUAL(frame.last_trip_cause, "clutter", "Didn't trip over a backpack on the floor")
	wearer.SetKnockdown(0)
	wearer.set_lying_angle(0)
	qdel(clutter)

	var/original_type = far_east.type
	var/original_baseturfs = islist(far_east.baseturfs) ? far_east.baseturfs.Copy() : far_east.baseturfs
	far_east.ChangeTurf(/turf/open/liquid/water)
	wearer.forceMove(east)
	wearer.losebreath = 0
	wearer.Move(far_east, EAST)
	TEST_ASSERT_EQUAL(frame.last_trip_cause, "water", "Didn't trip in the water")
	frame.check_drowning()
	TEST_ASSERT(frame.drowning, "Face down in water isn't drowning")
	TEST_ASSERT(wearer.losebreath > 0, "Face down in water can still breathe")
	wearer.SetKnockdown(0)
	wearer.set_lying_angle(0)
	frame.check_drowning()
	TEST_ASSERT(!frame.drowning, "Standing up in the water still counts as drowning")
	suit.slowdown -= 100
	wearer.forceMove(start)
	far_east.ChangeTurf(original_type, original_baseturfs)

/**
 * Nothing in a frame holds on to a reference after deletion: frames deleted unworn, while worn, and
 * with their wearer deleted. Slow (waits on the garbage collector), so it only runs in a focused
 * build; create_and_destroy covers the full run.
 */
/datum/unit_test/power_frame_gc

/datum/unit_test/power_frame_gc/Run()
	if(!POWER_ARMOR_FOCUS)
		return
	var/turf/spawn_at = run_loc_floor_bottom_left
	for(var/frame_type in list(/obj/item/clothing/suit/modular, /obj/item/clothing/suit/modular/jaeger, /obj/item/clothing/suit/modular/vsd_exoskeleton))
		qdel(new frame_type(spawn_at))
		// Deleted while worn, plated, lit and after an EMP (so a timer is pending).
		var/mob/living/carbon/human/wearer = new(spawn_at)
		wearer.equip_to_slot_or_del(new /obj/item/clothing/under/marine, SLOT_W_UNIFORM)
		var/obj/item/clothing/suit/modular/suit = new frame_type(spawn_at)
		var/datum/component/attachment_handler/handler = suit.GetComponent(/datum/component/attachment_handler)
		handler.handle_attachment(new /obj/item/armor_module/armor/chest/marine(spawn_at), null, TRUE)
		handler.handle_attachment(new /obj/item/armor_module/module/valkyrie_autodoc(spawn_at), null, TRUE)
		// Don't keep it in a local: this proc sleeps while waiting on the collector, and a sleeping
		// proc's locals count as references.
		handler = null
		wearer.equip_to_slot_if_possible(suit, SLOT_WEAR_SUIT, TRUE, FALSE, FALSE)
		suit.turn_light(wearer, TRUE)
		suit.emp_act(EMP_HEAVY)
		qdel(suit)
		qdel(wearer)
		// Wearer deleted while wearing it, then the frame.
		wearer = new(spawn_at)
		wearer.equip_to_slot_or_del(new /obj/item/clothing/under/marine, SLOT_W_UNIFORM)
		suit = new frame_type(spawn_at)
		wearer.equip_to_slot_if_possible(suit, SLOT_WEAR_SUIT, TRUE, FALSE, FALSE)
		qdel(wearer)
		qdel(suit)
		wearer = null
		suit = null

	SSgarbage.collection_timeout[GC_QUEUE_CHECK] = 10 SECONDS
	var/start_time = world.time
	sleep(2 SECONDS + SSgarbage.collection_timeout[GC_QUEUE_FILTER] + SSgarbage.collection_timeout[GC_QUEUE_CHECK])
	for(var/attempt in 1 to 30)
		var/oldest = INFINITY
		for(var/index in 1 to GC_QUEUE_HARDDELETE)
			var/list/queue = SSgarbage.queues[index]
			if(length(queue))
				var/list/packet = queue[1]
				oldest = min(oldest, packet[GC_QUEUE_ITEM_GCD_DESTROYED])
		if(oldest > start_time && !length(SSgarbage.queues[GC_QUEUE_HARDDELETE]))
			break
		SSgarbage.next_fire = 1
		sleep(5 SECONDS)

	var/checked = 0
	for(var/path in SSgarbage.items)
		if(!findtext("[path]", "/suit/modular") && !findtext("[path]", "power_"))
			continue
		var/datum/qdel_item/item = SSgarbage.items[path]
		checked += item.qdels
		if(item.failures)
			Fail("[item.name] hard deleted [item.failures] times out of [item.qdels]")
	TEST_ASSERT(checked >= 9, "Only [checked] frame deletions were tracked")
	log_test("power_frame_gc: [checked] frame objects deleted cleanly")

/**
 * Runs every powered frame test. NTF's test runner runs only the first focused test it finds, so
 * building with -DPOWER_ARMOR_TEST_FOCUS focuses this one, which runs the rest.
 */
/datum/unit_test/power_frame_all
	// Normal priority: after create_and_destroy (TEST_DEL_WORLD) the test area is gone, and the runner
	// would fail this before Run() even when it isn't focused and does nothing.
#ifdef POWER_ARMOR_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/power_frame_all/Run()
	if(!focus)
		return
	var/passed = 0
	var/failed = 0
	for(var/test_type in subtypesof(/datum/unit_test) - type)
		if(!findtext("[test_type]", "/datum/unit_test/power_frame_"))
			continue
		var/datum/unit_test/test = new test_type
		GLOB.current_test = test
		test.Run()
		GLOB.current_test = src
		var/list/entry = list("[test.succeeded ? "PASS" : "FAIL"]: [test_type]")
		for(var/i in 1 to LAZYLEN(test.fail_reasons))
			entry += "\tREASON #[i]: [test.fail_reasons[i]]"
			Fail("[test_type]: [test.fail_reasons[i]]")
		log_test(entry.Join("\n"))
		if(test.succeeded)
			passed++
		else
			failed++
		qdel(test)
	log_test("POWER FRAME TESTS: [passed] passed, [failed] failed.")

#endif
