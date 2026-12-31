/**
 * Comms tower takeover. A hive cluster near a broken static comms tower turns into a relay pylon, which grows royal
 * resin for as long as the hive holds it. The hive's ruler spends that on the boons in royal_resin.dm.
 * Follows CM-SS13's behaviour and numbers, from its telecomms presets and pylon_core.dm.
 */
/// How long a relay pylon takes to grow one royal resin
#define ROYAL_RESIN_INTERVAL (5 MINUTES)
/// Most royal resin a hive can have
#define ROYAL_RESIN_MAX 10
/// How far a cluster can be from the tower
#define TOWER_CAPTURE_RANGE 5

// ***************************************
// *********** Relay pylon
// ***************************************
/// What a hive cluster turns into when it takes a comms tower
/obj/structure/xeno/cm/pylon/relay
	name = "relay pylon"
	desc = "A towering spike of resin, humming with the signals it draws out of the comms tower next to it."
	icon_state = "pylon_active"
	/// Whether we hold a tower. Only then do we grow royal resin.
	var/active = FALSE

/obj/structure/xeno/cm/pylon/relay/shelter_range()
	return 7

/obj/structure/xeno/cm/pylon/relay/Destroy()
	if(active)
		active = FALSE
		var/datum/hive_status/hive = GLOB.hive_datums[hivenumber]
		hive.relay_pylons -= src
		if(SSticker.current_state != GAME_STATE_FINISHED)
			announce_loss()
	return ..()

/obj/structure/xeno/cm/pylon/relay/examine(mob/user)
	. = ..()
	if(!active || (!isxeno(user) && !isobserver(user)))
		return
	var/datum/hive_status/hive = GLOB.hive_datums[hivenumber]
	. += span_notice("It grows one royal resin every [DisplayTimeText(ROYAL_RESIN_INTERVAL)] while the hive has a ruler and a hive core. The hive has <b>[hive.royal_resin]</b> of [ROYAL_RESIN_MAX].")

/// Starts drawing on the tower
/obj/structure/xeno/cm/pylon/relay/proc/activate()
	active = TRUE
	var/datum/hive_status/hive = GLOB.hive_datums[hivenumber]
	hive.relay_pylons += src
	addtimer(CALLBACK(src, PROC_REF(grow_royal_resin)), ROYAL_RESIN_INTERVAL, TIMER_LOOP|TIMER_DELETE_ME)
	priority_announce("Irregular build up of energy around the communications tower at [get_area(src)], biological hazard detected. The hazard is strengthening xenomorphs. Advise its urgent termination by ground forces.", "Biological Scanner")
	announce_to_hives("We have harnessed the tallhosts' comms tower at [get_area(src)]. Royal resin will grow from this pylon. Hold it!", "Another hive has harnessed the tallhosts' comms tower at [get_area(src)].", " Stop them!")

/obj/structure/xeno/cm/pylon/relay/proc/announce_loss()
	priority_announce("The energy build up around the communications tower at [get_area(src)] has been halted.", "Biological Scanner")
	announce_to_hives("We have lost our hold on the tallhosts' comms tower at [get_area(src)].", "Another hive has lost its hold on the tallhosts' comms tower at [get_area(src)].")

/// Tells our hive one thing and all others another. The enemy_suffix is only for hives that aren't our allies.
/obj/structure/xeno/cm/pylon/relay/proc/announce_to_hives(own_message, other_message, enemy_suffix = "")
	for(var/other_number in GLOB.hive_datums)
		if(other_number == hivenumber)
			xeno_message(own_message, "xenoannounce", 5, hivenumber, TRUE, src)
			continue
		var/allied = factions_are_allied(GLOB.hives_to_factions[other_number], GLOB.hives_to_factions[hivenumber])
		xeno_message("[other_message][allied ? "" : enemy_suffix]", "xenoannounce", 5, other_number, TRUE)

/obj/structure/xeno/cm/pylon/relay/proc/grow_royal_resin()
	var/datum/hive_status/hive = GLOB.hive_datums[hivenumber]
	if(!active || !hive.living_xeno_ruler || !hive.has_hive_core())
		return
	hive.gain_royal_resin()

// ***************************************
// *********** The tower
// ***************************************
/obj/machinery/telecomms/relay/preset/tower/mapcomms
	/// The pylon that holds us
	var/obj/structure/xeno/cm/pylon/relay/relay_pylon
	/// The first hive to take us gets a royal resin right away
	var/gave_royal_resin = FALSE

/obj/machinery/telecomms/relay/preset/tower/mapcomms/Destroy()
	if(relay_pylon)
		qdel(relay_pylon)
	return ..()

/obj/machinery/telecomms/relay/preset/tower/mapcomms/examine(mob/user)
	. = ..()
	if(isxeno(user) && !corrupted && is_cm_hive_allowed())
		. += span_xenonotice("Once it's broken and our weeds reach it, a hive cluster within [TOWER_CAPTURE_RANGE] tiles can take it over, starting [DisplayTimeText(XENO_COMM_ACQUISITION_TIME)] into the operation.")

/// A cluster gets the tower before plain weeds do, and can also grow over a recovery pylon that its own hive's weeds made
/obj/machinery/telecomms/relay/preset/tower/mapcomms/handle_xeno_acquisition(turf/weeded_turf)
	var/obj/structure/xeno/cm/cluster/cluster = find_capturing_cluster()
	if(!cluster)
		return ..()
	capture_with(cluster)

/// Returns a cluster that can take us over right now
/obj/machinery/telecomms/relay/preset/tower/mapcomms/proc/find_capturing_cluster()
	if(!is_cm_hive_allowed() || relay_pylon || is_operational() || world.time < XENO_COMM_ACQUISITION_TIME || !COOLDOWN_FINISHED(src, corruption_delay))
		return
	// As in CM, towers can't be taken any more once the fight has moved to the ship
	if(SSticker.current_state == GAME_STATE_FINISHED || SSmonitor.gamestate == SHIPSIDE)
		return
	var/obj/alien/weeds/weeds = locate() in get_turf(src)
	var/weeds_hive = weeds?.get_xeno_hivenumber()
	if(!weeds_hive || weeds_hive == XENO_HIVE_CORRUPTED)
		return
	if(corrupted && attached_pylon?.hivenumber != weeds_hive)
		return
	for(var/obj/structure/xeno/cm/cluster/cluster in GLOB.xeno_structures_by_hive[weeds_hive])
		if(QDELETED(cluster) || cluster.z != z || get_dist(cluster, src) > TOWER_CAPTURE_RANGE)
			continue
		// CM leaves out the corners of the square
		if(abs(cluster.x - x) == TOWER_CAPTURE_RANGE && abs(cluster.y - y) == TOWER_CAPTURE_RANGE)
			continue
		return cluster

/// Turns the cluster into a relay pylon that holds us
/obj/machinery/telecomms/relay/preset/tower/mapcomms/proc/capture_with(obj/structure/xeno/cm/cluster/cluster)
	if(corrupted)
		// Stays corrupted, it only changes hands from one pylon to the other
		UnregisterSignal(attached_pylon, COMSIG_PREQDELETED)
		QDEL_NULL(attached_pylon)
	else
		corrupted = TRUE
		flick_overlay_view(image(icon, src, "resin_growing"), src, 2 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(switch_to_idle_corruption)), 2 SECONDS)

	// The pylon's node has to replace the cluster's while that is still there, or the weeds around it start to decay
	relay_pylon = new(cluster.loc, cluster.hivenumber)
	qdel(cluster)
	RegisterSignal(relay_pylon, COMSIG_QDELETING, PROC_REF(on_relay_pylon_lost))

	if(!gave_royal_resin)
		gave_royal_resin = TRUE
		var/datum/hive_status/hive = GLOB.hive_datums[relay_pylon.hivenumber]
		hive.gain_royal_resin()
	relay_pylon.activate()
	log_game("[relay_pylon] captured the comms tower at [AREACOORD(src)].")

/// Gives the tower back. It can be repaired and switched on again from here.
/obj/machinery/telecomms/relay/preset/tower/mapcomms/proc/on_relay_pylon_lost(datum/source)
	SIGNAL_HANDLER
	relay_pylon = null
	uncorrupt(source)
