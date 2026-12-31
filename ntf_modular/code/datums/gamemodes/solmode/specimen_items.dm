// The specimens themselves, and everything that can happen to one. When and where they appear is in specimens.dm.

/// How long one keeps. As long as an intel disk, so nobody can block the next waves by hoarding.
#define SPECIMEN_LIFETIME (1 HOURS)
/// On top of what they wear.
#define SPECIMEN_SLOWDOWN SLOWDOWN_ARMOR_HEAVY
#define SPECIMEN_LOCATE_DISTANCE 7
/// How close to a silo it has to be dragged, and how long it takes to feed it in.
#define SPECIMEN_SILO_DISTANCE 2
#define SPECIMEN_CLAIM_TIME (3 SECONDS)
#define SPECIMEN_HIVE_FLAGS (MINIMAP_FLAG_XENO|MINIMAP_FLAG_ALPHA_HIVE|MINIMAP_FLAG_BETA_HIVE|MINIMAP_FLAG_ZETA_HIVE|MINIMAP_FLAG_ADMEME_HIVE)
#define MOVESPEED_ID_SPECIMEN "CARRYING_SPECIMEN"

/obj/item/specimen
	name = "specimen"
	desc = "A heavy container with something worth studying in it."
	icon = 'icons/obj/alien_autopsy.dmi'
	icon_state = "tank_alien"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/items/containers_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/items/containers_right.dmi',
	)
	worn_icon_state = "secure"
	w_class = WEIGHT_CLASS_GIGANTIC // Fits in no bag.
	resistance_flags = XENO_DAMAGEABLE
	max_integrity = 200
	throw_range = 1
	drag_delay = 1
	/// What it sells for, before the requisitions multiplier. An intel disk is 350.
	var/value = 100
	/// TRUE once it was sold or fed to a silo, so that it never pays twice.
	var/claimed = FALSE
	/// Who has it in their hands.
	var/mob/living/carbon/human/carrier
	/// What keeps the carrier's other hand full.
	var/obj/item/weapon/twohanded/offhand/specimen/second_grip
	/// Follows it from turf to turf, and has its marker on the map.
	var/obj/effect/specimen_tracker/tracker
	/// The maps of everybody who has found it.
	var/located_flags = NONE
	/// What the marker looks like now: whose maps it is on, and whether as a carried one.
	var/shown_flags = NONE
	var/shown_carried = FALSE

/obj/item/specimen/tissue
	name = "alien tissue tank"
	desc = "A growth of alien tissue, still twitching in its tank."
	value = 80

/obj/item/specimen/egg
	name = "alien egg tank"
	desc = "The contents of an alien egg, afloat in a tank. It's best not to tap on the glass."
	icon_state = "tank_hugger"
	value = 100

/obj/item/specimen/larva
	name = "cryogenic larva tank"
	desc = "Something worm-like, frozen before it could grow up."
	icon_state = "tank_larva"
	value = 100

/obj/item/specimen/fossil
	name = "fossil case"
	desc = "Alien bones that are older than the colony, packed in a padded case."
	icon = 'icons/obj/structures/crates.dmi'
	icon_state = "case"
	value = 120

/obj/item/specimen/Initialize(mapload)
	. = ..()
	SSspecimens.specimens += src
	tracker = new(get_turf(src))
	START_PROCESSING(SSprocessing, src)
	addtimer(CALLBACK(src, PROC_REF(spoil)), SPECIMEN_LIFETIME)

/obj/item/specimen/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	SSspecimens.specimens -= src
	set_carrier(null)
	QDEL_NULL(tracker) // Takes its marker with it.
	return ..()

/obj/item/specimen/examine(mob/user)
	. = ..()
	if(isxeno(user))
		. += span_notice("We can tear it apart, or drag it next to a silo and touch it there to feed the hive [value / 2] psy points.")
		return
	. += span_notice("It would sell for about [value * REQUISITION_COST_MULTIPLIER] credits, before tax, on an export pad or a supply elevator. It takes both hands to carry.")

/obj/item/specimen/proc/spoil()
	visible_message(span_warning("[src] has gone bad, and falls apart."))
	qdel(src)

// ---- Carrying ----

/obj/item/specimen/attack_hand(mob/living/user)
	if(ishuman(user) && loc != user && (user.l_hand || user.r_hand))
		balloon_alert(user, "needs both hands!")
		return TRUE
	return ..()

/obj/item/specimen/equipped(mob/user, slot)
	. = ..()
	if(ishuman(user) && (slot == SLOT_L_HAND || slot == SLOT_R_HAND))
		set_carrier(user)
		if(take_second_grip())
			return
		balloon_alert(user, "needs both hands!")
	user.dropItemToGround(src, TRUE)

/obj/item/specimen/dropped(mob/user)
	. = ..()
	set_carrier(null)

/obj/item/specimen/Moved(atom/old_loc, movement_dir, forced, list/old_locs)
	. = ..()
	if(carrier && loc != carrier)
		set_carrier(null)

/// Everything about being carried starts and ends here, however it changes hands.
/obj/item/specimen/proc/set_carrier(mob/living/carbon/human/new_carrier)
	if(carrier == new_carrier)
		return
	if(carrier)
		UnregisterSignal(carrier, list(COMSIG_QDELETING, COMSIG_MOB_DEATH))
		carrier.remove_movespeed_modifier(MOVESPEED_ID_SPECIMEN)
	carrier = new_carrier
	if(second_grip)
		var/obj/item/weapon/twohanded/offhand/specimen/old_grip = second_grip
		second_grip = null
		old_grip.specimen = null
		qdel(old_grip)
	if(carrier)
		RegisterSignal(carrier, COMSIG_QDELETING, PROC_REF(on_carrier_deleted))
		RegisterSignal(carrier, COMSIG_MOB_DEATH, PROC_REF(on_carrier_death))
		carrier.add_movespeed_modifier(MOVESPEED_ID_SPECIMEN, TRUE, 0, NONE, TRUE, SPECIMEN_SLOWDOWN)
		located_flags |= map_flags_of(carrier)
	update_marker()

/obj/item/specimen/proc/on_carrier_deleted(datum/source)
	SIGNAL_HANDLER
	set_carrier(null)

/obj/item/specimen/proc/on_carrier_death(datum/source)
	SIGNAL_HANDLER
	carrier.dropItemToGround(src, TRUE)

/obj/item/specimen/proc/take_second_grip()
	var/obj/item/weapon/twohanded/offhand/specimen/grip = new(carrier)
	grip.name = "[name] - offhand"
	grip.desc = "Your second grip on [src]."
	if(!(carrier.l_hand == src ? carrier.put_in_r_hand(grip) : carrier.put_in_l_hand(grip)))
		qdel(grip)
		return FALSE
	second_grip = grip
	grip.specimen = src
	return TRUE

/// The other hand let go, so the whole thing falls.
/obj/item/specimen/proc/lose_grip()
	second_grip = null
	carrier?.dropItemToGround(src, TRUE)

/obj/item/weapon/twohanded/offhand/specimen
	var/obj/item/specimen/specimen

/obj/item/weapon/twohanded/offhand/specimen/Destroy()
	var/obj/item/specimen/held = specimen
	specimen = null
	. = ..()
	held?.lose_grip()

/// People have to carry it. Dragging it would leave them a hand free.
/obj/item/specimen/can_be_pulled(user, force)
	if(ishuman(user))
		balloon_alert(user, "carry it!")
		return FALSE
	return ..()

/obj/item/specimen/closet_insertion_allowed(obj/structure/closet/destination)
	return FALSE

// ---- The map ----

/obj/effect/specimen_tracker
	name = "specimen"
	invisibility = INVISIBILITY_ABSTRACT
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	resistance_flags = RESIST_ALL

/obj/item/specimen/process()
	var/turf/here = get_turf(src)
	if(!here)
		return
	if(QDELETED(tracker)) // Something swept the turf clean.
		tracker = new(here)
		shown_flags = NONE
	else if(tracker.loc != here)
		tracker.forceMove(here)
	if(carrier || !isturf(loc))
		update_marker()
		return
	for(var/mob/living/carbon/human/finder AS in cheap_get_humans_near(src, SPECIMEN_LOCATE_DISTANCE))
		var/finder_flags = map_flags_of(finder)
		if((located_flags & finder_flags) == finder_flags || !finder.client || finder.stat != CONSCIOUS || !line_of_sight(finder, src, SPECIMEN_LOCATE_DISTANCE))
			continue
		located_flags |= finder_flags
		to_chat(finder, span_notice("You spot \a [src]. It is on your faction's map now."))
	update_marker()

/// Whose maps somebody's finds go on.
/obj/item/specimen/proc/map_flags_of(mob/living/finder)
	return GLOB.faction_to_minimap_flag[finder.faction] || MINIMAP_FLAG_SURVIVOR

/// Everybody who found it sees where it is. While it is carried, so does every hive.
/obj/item/specimen/proc/update_marker()
	if(QDELETED(tracker) || QDELETED(src))
		return
	var/carried = !!carrier
	var/flags = located_flags | (carried ? SPECIMEN_HIVE_FLAGS : NONE)
	if(flags == shown_flags && carried == shown_carried)
		return
	shown_flags = flags
	shown_carried = carried
	SSminimaps.remove_marker(tracker)
	if(!flags || !SSminimaps.minimaps_by_z["[tracker.z]"])
		return
	var/image/blip = image('ntf_modular/icons/UI_icons/map_blips.dmi', null, "sample", MINIMAP_BLIPS_LAYER_HIGH)
	blip.color = carried ? COLOR_RED : COLOR_LIME // Excavated samples have the same icon, without a colour.
	SSminimaps.add_marker(tracker, flags, blip)

// ---- Selling ----

/obj/item/specimen/get_export_value()
	return list(claimed ? 0 : value, 0)

/obj/item/specimen/supply_export(faction_selling, mob/user)
	. = ..()
	if(!.)
		return FALSE
	claimed = TRUE
	var/datum/export_report/report = .[1]
	SSspecimens.on_sold(src, faction_selling, report.points)

/obj/machinery/exportpad/proc/sell_specimen(obj/item/specimen/specimen, mob/living/user)
	var/list/datum/export_report/reports = specimen.supply_export(user.faction, user)
	if(!reports)
		return
	SSpoints.export_history += reports
	visible_message(span_notice("[src] buzzes: The [specimen.name] has been sold for [reports[1].points] credits."))
	do_sparks(5, TRUE, src)
	playsound(loc, 'sound/effects/phasein.ogg', 50, FALSE)
	qdel(specimen)

/obj/machinery/exportpad/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/specimen))
		return ..()
	if(is_trade_stopped(user))
		return TRUE
	if(!anchored || !powered())
		balloon_alert(user, anchored ? "no power!" : "bolt it down first!")
		return TRUE
	sell_specimen(I, user)
	return TRUE

/// Ones that were put down on the pad sell along with everything else on it.
/obj/machinery/exportpad/attack_hand(mob/living/user)
	if(ishuman(user) && anchored && powered() && COOLDOWN_FINISHED(src, selling_cooldown))
		for(var/obj/item/specimen/specimen in get_turf(src))
			sell_specimen(specimen, user)
	return ..()

/// A linked pack would skip the whole way home.
/obj/item/fulton_extraction_pack/adminbus/preattack(atom/target, mob/user)
	if(istype(target, /obj/item/specimen))
		balloon_alert(user, "too fragile to fulton!")
		return TRUE
	return ..()

// ---- The hive ----

/obj/item/specimen/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	if((xeno_attacker.status_flags & INCORPOREAL) || xeno_attacker.handcuffed || isxenohivemind(xeno_attacker) || !isturf(loc))
		return FALSE
	if(xeno_attacker.a_intent != INTENT_HARM)
		feed_to_silo(xeno_attacker)
		return FALSE
	xeno_attacker.visible_message(span_danger("[xeno_attacker] slashes [src]!"), span_danger("We slash [src]!"), null, 5)
	playsound(loc, SFX_ALIEN_CLAW_METAL, 25, TRUE, MEDIUM_SOUND_RANGE)
	attack_generic(xeno_attacker, xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, BRUTE, MELEE, TRUE, xeno_attacker.xeno_caste.melee_ap)
	if(QDELETED(src))
		SSspecimens.on_torn_apart(xeno_attacker)
	return TRUE

/// Whether one of the hive's silos is close enough.
/obj/item/specimen/proc/is_at_silo(hivenumber)
	for(var/obj/structure/xeno/silo/silo AS in GLOB.xeno_resin_silos_by_hive[hivenumber])
		if(silo.z == z && get_dist(silo, src) <= SPECIMEN_SILO_DISTANCE)
			return TRUE
	return FALSE

/obj/item/specimen/proc/feed_to_silo(mob/living/carbon/xenomorph/claimer)
	if(!is_at_silo(claimer.get_xeno_hivenumber()))
		balloon_alert(claimer, "drag it to a silo!")
		return
	if(claimer.do_actions || !do_after(claimer, SPECIMEN_CLAIM_TIME, NONE, src, BUSY_ICON_GENERIC))
		return
	if(QDELETED(src) || !isturf(loc) || !is_at_silo(claimer.get_xeno_hivenumber()))
		return
	claim_for_hive(claimer)

/// Pays the hive what it would for an intel disk of the same value, without the ambrosia and larvae.
/obj/item/specimen/proc/claim_for_hive(mob/living/carbon/xenomorph/claimer)
	if(claimed)
		return FALSE
	claimed = TRUE
	var/psy_points = value / 2
	SSpoints.add_strategic_psy_points(claimer.get_xeno_hivenumber(), psy_points)
	SSpoints.add_tactical_psy_points(claimer.get_xeno_hivenumber(), psy_points / 2)
	SSspecimens.on_claimed(src, claimer, psy_points)
	xeno_message("[claimer] has fed [src] to a silo, for [psy_points] psy points.", size = 2, hivenumber = claimer.get_xeno_hivenumber())
	qdel(src)
	return TRUE

#undef SPECIMEN_LIFETIME
#undef SPECIMEN_LOCATE_DISTANCE
#undef SPECIMEN_SILO_DISTANCE
#undef SPECIMEN_CLAIM_TIME
#undef SPECIMEN_HIVE_FLAGS
