/**
 * Structures from the blessings menu have to be built: paying the points puts down a site, and the hive feeds it
 * as much plasma as the structure costs points. Once it has enough, the structure grows out of it.
 */
/obj/structure/xeno/blessing_site
	name = "unfinished structure"
	desc = "A throbbing mound of resin that is waiting to grow into something."
	icon = 'ntf_modular/icons/cmss13/effects.dmi'
	icon_state = "static_constructnode"
	density = FALSE
	anchored = TRUE
	max_integrity = 150
	xeno_structure_flags = IGNORE_WEED_REMOVAL
	/// The blessing that was bought
	var/datum/hive_upgrade/blessing
	/// What grows here
	var/structure_type
	/// How long it takes to grow once it's fed
	var/growth_time = 10 SECONDS
	/// Plasma that was put in, out of what it needs
	var/plasma_fed = 0
	var/plasma_needed = 0
	/// Whether it has all it needs
	var/growing = FALSE
	/// Who bought it
	var/datum/weakref/buyer_ref

/obj/structure/xeno/blessing_site/Initialize(mapload, _hivenumber, datum/hive_upgrade/new_blessing, new_structure_type, new_growth_time, mob/living/carbon/xenomorph/buyer)
	. = ..()
	blessing = new_blessing
	structure_type = new_structure_type
	growth_time = new_growth_time
	plasma_needed = blessing?.psypoint_cost
	buyer_ref = WEAKREF(buyer)

/obj/structure/xeno/blessing_site/Destroy()
	blessing = null
	return ..()

/obj/structure/xeno/blessing_site/examine(mob/user)
	. = ..()
	if(!isobserver(user) && !(isxeno(user) && issamexenohive(user)))
		return
	. += span_notice("It will be \a <b>[lowertext(blessing?.name)]</b>.")
	if(growing)
		. += span_notice("It's growing.")
		return
	. += span_notice("It needs <b>[plasma_needed - plasma_fed]</b> more plasma. Click it to put in what we have, or disarm it to take it down and get the points back.")

/obj/structure/xeno/blessing_site/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(!issamexenohive(xeno_attacker))
		return ..()
	if(growing || xeno_attacker.do_actions || xeno_attacker.incapacitated() || (xeno_attacker.status_flags & INCORPOREAL))
		return
	if(xeno_attacker.a_intent == INTENT_DISARM)
		if(do_after(xeno_attacker, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC) && !growing)
			refund(xeno_attacker)
		return
	feed(xeno_attacker)

/// Puts in all the plasma they have
/obj/structure/xeno/blessing_site/proc/feed(mob/living/carbon/xenomorph/feeder)
	if(feeder.plasma_stored < 1)
		balloon_alert(feeder, "no plasma")
		return
	if(!do_after(feeder, 2 SECONDS, NONE, src, BUSY_ICON_BUILD) || growing)
		return
	var/given = min(round(feeder.plasma_stored), plasma_needed - plasma_fed)
	feeder.use_plasma(given)
	plasma_fed += given
	playsound(src, SFX_ALIEN_RESIN_BUILD, 15)
	if(plasma_fed < plasma_needed)
		balloon_alert(feeder, "[plasma_needed - plasma_fed] more plasma")
		return
	growing = TRUE
	visible_message(span_xenowarning("\The [src] starts to grow!"))
	balloon_alert(feeder, "growing")
	feeder.record_structures_built()
	Shake(duration = growth_time)
	addtimer(CALLBACK(src, PROC_REF(finish)), growth_time)

/// Grows into what was bought
/obj/structure/xeno/blessing_site/proc/finish()
	var/turf/spot = get_turf(src)
	if(!spot || !structure_type || spot.density)
		refund()
		return
	var/mob/living/carbon/xenomorph/buyer = buyer_ref?.resolve()
	var/blessing_name = blessing?.name
	var/for_hive = hivenumber
	var/grown_type = structure_type
	qdel(src) // First, so it isn't in the way.
	var/atom/built = new grown_type(spot, for_hive, buyer)
	playsound(spot, SFX_ALIEN_RESIN_BUILD, 25, FALSE, MEDIUM_SOUND_RANGE)
	log_game("\A [blessing_name] bought by [buyer ? key_name(buyer) : "somebody"] was finished in [AREACOORD(spot)].")
	xeno_message("\A [built] has grown at [get_area(spot)]!", "xenoannounce", 3, for_hive)

/// Gives the points back, and goes away. The plasma is lost.
/obj/structure/xeno/blessing_site/proc/refund(mob/living/carbon/xenomorph/user)
	if(blessing)
		if(blessing.upgrade_flags & UPGRADE_FLAG_USES_TACTICAL)
			SSpoints.xeno_tactical_points_by_hive[hivenumber] += blessing.psypoint_cost
		else
			SSpoints.xeno_strategic_points_by_hive[hivenumber] += blessing.psypoint_cost
		blessing.times_bought--
		log_game("[user ? key_name(user) : "The game"] took down an unfinished [blessing.name] in [AREACOORD(src)]. The points went back to the hive.")
	qdel(src)

/// Puts down a site for what was bought where the buyer stands. Returns FALSE if that can't be done.
/datum/hive_upgrade/proc/start_blessing_site(mob/living/carbon/xenomorph/buyer, structure_type, growth_time)
	var/hivenumber = buyer.get_xeno_hivenumber()
	// Limits and distances only look at finished structures, so unfinished ones are kept apart here.
	for(var/obj/structure/xeno/blessing_site/other in GLOB.xeno_structures_by_hive[hivenumber])
		if(other.blessing != src)
			continue
		if(category == "Buildings" && structure_type != /obj/structure/xeno/tunnel)
			to_chat(buyer, span_xenowarning("The hive is still building \a [lowertext(name)] at [get_area(other)]. Finish that one first!"))
			return FALSE
		if(other.z == buyer.z && get_dist(other, buyer) < XENO_TURRET_EXCLUSION_RANGE)
			to_chat(buyer, span_xenowarning("An unfinished [lowertext(name)] is too close!"))
			return FALSE
	new /obj/structure/xeno/blessing_site(get_turf(buyer), hivenumber, src, structure_type, growth_time, buyer)
	playsound(buyer, SFX_ALIEN_RESIN_BUILD, 25, FALSE, MEDIUM_SOUND_RANGE)
	to_chat(buyer, span_xenonotice("We start \a [lowertext(name)] for [psypoint_cost] psy points. It needs [psypoint_cost] plasma to grow."))
	log_game("[key_name(buyer)] started \a [name] in [AREACOORD(buyer)], spending [psypoint_cost] psy points in the process.")
	xeno_message("[buyer] has started \a [lowertext(name)] at [get_area(buyer)]. It needs [psypoint_cost] plasma!", "xenoannounce", 3, hivenumber)
	return TRUE
