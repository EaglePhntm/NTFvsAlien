/**
 * CM-SS13's special hive structures, bought through the blessings menu like our own buildings.
 * Ported from CM-SS13, code/modules/cm_aliens/structures/special/ and XenoStructures.dm (AGPL v3).
 */
/obj/structure/xeno/cm
	density = TRUE
	xeno_structure_flags = IGNORE_WEED_REMOVAL
	resistance_flags = UNACIDABLE|DROPSHIP_IMMUNE|XENO_DAMAGEABLE
	/// Name of our icon on the xeno minimap
	var/blip_state
	/// Weed node we keep growing under us
	var/obj/alien/weeds/node/node_type
	var/obj/alien/weeds/node/node
	/// Plasma a builder has to feed us for a repair, 0 if we can't be repaired
	var/repair_plasma = 0
	/// How much of it we've been given
	var/repair_plasma_stored = 0

/obj/structure/xeno/cm/Initialize(mapload, _hivenumber)
	. = ..()
	if(node_type)
		node = new node_type(loc, hivenumber)
	update_minimap_icon()
	START_PROCESSING(SSslowprocess, src)

/obj/structure/xeno/cm/Destroy()
	STOP_PROCESSING(SSslowprocess, src)
	SSminimaps.remove_marker(src)
	QDEL_NULL(node)
	return ..()

/obj/structure/xeno/cm/update_minimap_icon()
	if(!blip_state)
		return
	SSminimaps.remove_marker(src)
	SSminimaps.add_marker(src, GLOB.hivenumber_to_minimap_flag[hivenumber], image('ntf_modular/icons/cmss13/map_blips.dmi', null, blip_state, MINIMAP_BLIPS_LAYER))

/obj/structure/xeno/cm/process()
	if(node_type && QDELETED(node) && isturf(loc))
		node = new node_type(loc, hivenumber)

/obj/structure/xeno/cm/examine(mob/user)
	. = ..()
	if(repair_plasma && obj_integrity < max_integrity && isxeno(user))
		. += span_notice("Builders can feed it <b>[repair_plasma - repair_plasma_stored]</b> plasma with an open hand to repair it.")

/obj/structure/xeno/cm/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(!issamexenohive(xeno_attacker) || (xeno_attacker.status_flags & INCORPOREAL))
		return ..()
	if(xeno_attacker.a_intent == INTENT_HARM)
		if(!(xeno_attacker.xeno_flags & XENO_DESTROY_OWN_STRUCTURES))
			return ..()
		balloon_alert(xeno_attacker, "removing...")
		if(do_after(xeno_attacker, 5 SECONDS, NONE, src, BUSY_ICON_HOSTILE))
			deconstruct(FALSE, xeno_attacker)
		return
	if(repair_plasma && (xeno_attacker.xeno_caste.caste_flags & CASTE_IS_BUILDER) && obj_integrity < max_integrity)
		repair(xeno_attacker)
		return
	return on_use(xeno_attacker)

/// What happens when a sister touches us with an open hand
/obj/structure/xeno/cm/proc/on_use(mob/living/carbon/xenomorph/user)
	return

/obj/structure/xeno/cm/proc/repair(mob/living/carbon/xenomorph/user)
	balloon_alert(user, "repairing...")
	if(!do_after(user, 4 SECONDS, NONE, src, BUSY_ICON_BUILD) || obj_integrity >= max_integrity)
		return
	var/amount = min(user.plasma_stored, repair_plasma - repair_plasma_stored)
	repair_plasma_stored += amount
	user.use_plasma(amount)
	if(repair_plasma_stored < repair_plasma)
		balloon_alert(user, "needs [repair_plasma - repair_plasma_stored] more plasma")
		return
	repair_plasma_stored = 0
	repair_damage(max_integrity)
	balloon_alert(user, "repaired")
	playsound(src, SFX_ALIEN_RESIN_BUILD, 25)

/obj/alien/weeds/node/cm_cluster
	node_range = 3

/obj/alien/weeds/node/cm_pylon
	node_range = 5

/obj/alien/weeds/node/cm_core
	node_range = 7

// ***************************************
// *********** Hive cluster
// ***************************************
/// Spreads weeds, and hides the hive from air support once two hosts are nested or burst nearby
/obj/structure/xeno/cm/cluster
	name = "hive cluster"
	desc = "A large clump of gooey mass. It rhythmically pulses, as if its pumping something into the weeds below..."
	icon = 'ntf_modular/icons/cmss13/structures48x48.dmi'
	icon_state = "hive_cluster_idle"
	pixel_x = -8
	pixel_y = -8
	density = FALSE
	max_integrity = 600
	repair_plasma = 300
	blip_state = "cluster"
	node_type = /obj/alien/weeds/node/cm_cluster
	/// Weakrefs to hosts that burst near us
	var/list/burst_hosts = list()
	/// Whether the hive around us is hidden
	var/sheltering = FALSE

/obj/structure/xeno/cm/cluster/process()
	. = ..()
	var/hosts = length(burst_hosts)
	for(var/mob/living/carbon/human/host in range(3, src))
		var/host_ref = WEAKREF(host)
		if(host_ref in burst_hosts)
			continue
		if(host.chestburst)
			burst_hosts += host_ref
			hosts++
		else if(istype(host.buckled, /obj/structure/bed/nest))
			hosts++
	sheltering = hosts >= 2
	icon_state = sheltering ? "hive_cluster" : "hive_cluster_idle"

/obj/structure/xeno/cm/cluster/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("It hides the hive around it from air support while two hosts are nested or have burst nearby. It [sheltering ? "does" : "doesn't"] right now.")

/obj/structure/xeno/cm/cluster/shelters_from_cas()
	return sheltering

/// Whether we keep close air support from finding what's around us
/obj/structure/xeno/cm/proc/shelters_from_cas()
	return FALSE

/// How far from us we do that
/obj/structure/xeno/cm/proc/shelter_range()
	return 3

/// Returns a hive structure that hides this turf from air support
/proc/get_cas_shelter(turf/target)
	for(var/hivenumber in GLOB.xeno_structures_by_hive)
		for(var/obj/structure/xeno/cm/shelter in GLOB.xeno_structures_by_hive[hivenumber])
			if(shelter.z == target.z && get_dist(shelter, target) <= shelter.shelter_range() && shelter.shelters_from_cas())
				return shelter

/obj/docking_port/mobile/marine_dropship/casplane/fire_weapons_at(datum/source, atom/target, turf/location, control, params)
	var/turf/target_turf = get_turf(target)
	if(target_turf && get_cas_shelter(target_turf))
		to_chat(source, span_warning("Something in the resin down there keeps us from locking on!"))
		return
	return ..()

/// Whether we're strong enough to stop an orbital strike
/obj/structure/xeno/cm/proc/shelters_from_orbit()
	return FALSE

/// Returns a hive structure that keeps orbital strikes off this turf
/proc/get_orbital_shelter(turf/target)
	for(var/hivenumber in GLOB.xeno_structures_by_hive)
		for(var/obj/structure/xeno/cm/shelter in GLOB.xeno_structures_by_hive[hivenumber])
			if(shelter.z == target.z && get_dist(shelter, target) <= shelter.shelter_range() && shelter.shelters_from_orbit())
				return shelter

// The warhead stays in the cannon, there's nothing to gain from sending it
/obj/structure/orbital_cannon/fire_ob_cannon(turf/T, mob/user)
	if(!ob_cannon_busy && istype(T) && get_orbital_shelter(T))
		if(user)
			to_chat(user, span_warning("The target zone has strong biological protection. The orbital strike cannot reach here."))
		return
	return ..()

// Aimed next to a core, the bomblets still can't get through to what it covers
/obj/structure/ob_ammo/warhead/cluster/warhead_impact(turf/target, inaccuracy_amt = 0, mob/firer)
	set waitfor = FALSE
	var/list/covered = list()
	for(var/turf/spot AS in RANGE_TURFS(9, target))
		if(get_orbital_shelter(spot))
			covered[spot] = TRUE
	if(!length(covered))
		return ..()
	var/list/turf_list = RANGE_TURFS(max(9 - inaccuracy_amt, 6), target)
	for(var/i in 1 to max(25 - inaccuracy_amt, 20))
		var/turf/spot = pick_n_take(turf_list)
		if(!spot || covered[spot])
			continue
		explosion(spot, 2, 4, 6, 0, 6, throw_range = 0, explosion_cause = src, blame_mob = firer)
		sleep(0.1 SECONDS)

// ***************************************
// *********** Hive pylon
// ***************************************
/// Spreads weeds far, hides the hive from air support, and lets ghosts join as lesser xenos
/obj/structure/xeno/cm/pylon
	name = "hive pylon"
	desc = "A towering spike of resin. Its base pulsates with large tendrils."
	icon = 'ntf_modular/icons/cmss13/structures64x64.dmi'
	icon_state = "pylon"
	pixel_x = -16
	pixel_y = -16
	max_integrity = 900
	repair_plasma = 1000
	xeno_structure_flags = IGNORE_WEED_REMOVAL|XENO_STRUCT_WARNING_RADIUS|XENO_STRUCT_DAMAGE_ALERT
	blip_state = "cluster"
	node_type = /obj/alien/weeds/node/cm_pylon
	/// Lesser xenos ready to come out. Grows over time.
	var/lesser_spawns = 0
	var/lesser_spawn_limit = 5
	/// How many of them we grow a minute
	var/lesser_spawns_per_minute = 0.5
	/// What ghosts come out as. CM has a lesser drone, our closest is the nymph.
	var/lesser_type = /mob/living/carbon/xenomorph/nymph

/obj/structure/xeno/cm/pylon/Initialize(mapload, _hivenumber)
	. = ..()
	set_light(2, 2, LIGHT_COLOR_PURPLE)

/obj/structure/xeno/cm/pylon/shelters_from_cas()
	return TRUE

/obj/structure/xeno/cm/pylon/shelter_range()
	return 5

/obj/structure/xeno/cm/pylon/process(seconds_per_tick)
	. = ..()
	lesser_spawns = min(lesser_spawns + lesser_spawns_per_minute * SSslowprocess.wait / (1 MINUTES), lesser_spawn_limit)

/obj/structure/xeno/cm/pylon/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("It holds <b>[floor(lesser_spawns)]</b> of [lesser_spawn_limit] lesser sisters. Ghosts can click it to become one.")

/obj/structure/xeno/cm/pylon/attack_ghost(mob/dead/observer/user)
	. = ..()
	if(!can_join_as_lesser(user))
		return
	if(tgui_alert(user, "Are you sure you want to become a lesser xeno?", "Confirmation", list("Yes", "No")) != "Yes" || !can_join_as_lesser(user))
		return
	lesser_spawns--
	var/mob/living/carbon/xenomorph/lesser = new lesser_type(loc, FALSE, hivenumber)
	lesser.visible_message(span_xenodanger("[lesser] emerges out of [src]!"), span_xenodanger("We emerge out of [src] and awaken from our slumber. For the Hive!"))
	playsound(lesser, 'sound/effects/alien/new_larva.ogg', 25, TRUE)
	log_game("[key_name(user)] joined as a lesser xeno at [AREACOORD(src)].")
	lesser.transfer_mob(user)

/obj/structure/xeno/cm/pylon/proc/can_join_as_lesser(mob/dead/observer/user)
	if(QDELETED(src) || QDELETED(user) || !user.client)
		return FALSE
	if(is_banned_from(user.ckey, ROLE_XENOMORPH))
		to_chat(user, span_warning("You are banned from playing xenomorphs."))
		return FALSE
	if(lesser_spawns < 1)
		to_chat(user, span_warning("[src] has no lesser xenos to inhabit yet."))
		return FALSE
	return TRUE

// ***************************************
// *********** Hive core
// ***************************************
/// Like a pylon but bigger. Heals itself, and takes in lost larvae.
/obj/structure/xeno/cm/pylon/core
	name = "hive core"
	desc = "A giant pulsating mound of mass. It looks very much alive."
	icon_state = "core"
	max_integrity = 1200
	xeno_structure_flags = IGNORE_WEED_REMOVAL|CRITICAL_STRUCTURE|XENO_STRUCT_WARNING_RADIUS|XENO_STRUCT_DAMAGE_ALERT
	blip_state = "core"
	node_type = /obj/alien/weeds/node/cm_core
	lesser_spawn_limit = 10
	lesser_spawns_per_minute = 1

/obj/structure/xeno/cm/pylon/core/shelter_range()
	return 7

/obj/structure/xeno/cm/pylon/core/shelters_from_orbit()
	return TRUE

/obj/structure/xeno/cm/pylon/core/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("Not even an orbital strike gets through to the hive around it.")

/obj/structure/xeno/cm/pylon/core/process(seconds_per_tick)
	. = ..()
	if(obj_integrity < max_integrity)
		repair_damage(25)
	for(var/mob/living/carbon/xenomorph/larva/lost_larva in range(2, src))
		if(lost_larva.key || lost_larva.mind || lost_larva.stat == DEAD || !issamexenohive(lost_larva))
			continue
		visible_message(span_xenodanger("[lost_larva] quickly burrows into \the [src]."))
		lost_larva.burrow()

// ***************************************
// *********** Egg morpher
// ***************************************
/// A big reusable egg. Grows huggers by itself and throws them at hosts.
/obj/structure/xeno/cm/egg_morpher
	name = "egg morpher"
	desc = "A disgusting biomass generator that reeks of rotting flesh. Capable of producing facehuggers on its own."
	icon = 'ntf_modular/icons/cmss13/structures64x64.dmi'
	icon_state = "eggmorph"
	pixel_x = -16
	pixel_y = -16
	max_integrity = 400
	density = FALSE
	blip_state = "morpher"
	var/stored_huggers = 0
	var/max_huggers = 12
	/// How many it grows on its own. More have to be put in.
	var/max_grown_huggers = 6
	COOLDOWN_DECLARE(hugger_growth)
	COOLDOWN_DECLARE(hugger_launch)

/obj/structure/xeno/cm/egg_morpher/Initialize(mapload, _hivenumber)
	. = ..()
	underlays += mutable_appearance(icon, "eggmorph_underlay")
	COOLDOWN_START(src, hugger_growth, 2 MINUTES)
	AddComponent(/datum/component/connect_range, src, list(COMSIG_ATOM_ENTERED = PROC_REF(on_host_entered)), 2)

/obj/structure/xeno/cm/egg_morpher/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	if(stored_huggers)
		visible_message(span_xenowarning("The chittering mass of tiny aliens is trying to escape [src]!"))
	for(var/i in 1 to stored_huggers)
		if(prob(60))
			var/obj/item/clothing/mask/facehugger/larval/escaped = new(loc, hivenumber)
			step_away(escaped, src, 1)
	stored_huggers = 0
	return ..()

/obj/structure/xeno/cm/egg_morpher/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("It holds <b>[stored_huggers]</b> of [max_huggers] facehuggers, and grows up to [max_grown_huggers] by itself.")

/obj/structure/xeno/cm/egg_morpher/process()
	. = ..()
	if(stored_huggers >= max_grown_huggers || !COOLDOWN_FINISHED(src, hugger_growth))
		return
	COOLDOWN_START(src, hugger_growth, GLOB.hive_datums[hivenumber].ruler_on_ovipositor() ? 1 MINUTES : 2 MINUTES)
	stored_huggers++

/obj/structure/xeno/cm/egg_morpher/proc/on_host_entered(datum/source, atom/movable/entered)
	SIGNAL_HANDLER
	if(!stored_huggers || !COOLDOWN_FINISHED(src, hugger_launch) || !iscarbon(entered) || issamexenohive(entered) || is_carried_by_sister(entered))
		return
	COOLDOWN_START(src, hugger_launch, 2 SECONDS)
	INVOKE_ASYNC(src, PROC_REF(launch_hugger), entered)

/obj/structure/xeno/cm/egg_morpher/proc/launch_hugger(mob/living/carbon/host)
	var/obj/item/clothing/mask/facehugger/larval/hugger = new(loc, hivenumber)
	if(!host.can_be_facehugged(hugger))
		qdel(hugger)
		return
	stored_huggers--
	hugger.go_active()
	hugger.leap_at_nearest_target()

/obj/structure/xeno/cm/egg_morpher/on_use(mob/living/carbon/xenomorph/user)
	if(!stored_huggers)
		balloon_alert(user, "empty")
		return
	if(user.get_active_held_item())
		return
	stored_huggers--
	var/obj/item/clothing/mask/facehugger/larval/hugger = new(loc, hivenumber, user)
	if(!user.put_in_active_hand(hugger))
		hugger.go_idle()
	balloon_alert(user, "[stored_huggers] left")

/// Takes the hugger out of an egg somebody brought. Returns FALSE if there's no room for it.
/obj/structure/xeno/cm/egg_morpher/proc/store_egg(mob/living/carbon/xenomorph/user)
	if(!issamexenohive(user))
		return FALSE
	if(stored_huggers >= max_huggers)
		balloon_alert(user, "full")
		return FALSE
	stored_huggers++
	playsound(src, 'sound/effects/alien/egg_move.ogg', 20, TRUE)
	balloon_alert(user, "[stored_huggers] stored")
	return TRUE

/obj/structure/xeno/cm/egg_morpher/attackby(obj/item/attacking_item, mob/user, params)
	if(isxeno(user) && istype(attacking_item, /obj/item/xeno_egg))
		if(store_egg(user))
			qdel(attacking_item)
		return TRUE
	if(!isxeno(user) || !istype(attacking_item, /obj/item/clothing/mask/facehugger))
		return ..()
	var/obj/item/clothing/mask/facehugger/hugger = attacking_item
	if(hugger.stat == DEAD || hugger.combat_hugger)
		balloon_alert(user, "no use for this one")
		return TRUE
	if(stored_huggers >= max_huggers)
		balloon_alert(user, "full")
		return TRUE
	user.temporarilyRemoveItemFromInventory(hugger)
	qdel(hugger)
	stored_huggers++
	balloon_alert(user, "[stored_huggers] stored")
	return TRUE

// ***************************************
// *********** Recovery node and plasma tree
// ***************************************
/// Heals one resting sister next to it at a time
/obj/structure/xeno/cm/recovery_node
	name = "recovery node"
	desc = "A warm, soothing light source that pulsates with a faint hum."
	icon = 'ntf_modular/icons/cmss13/structures64x64.dmi'
	icon_state = "recovery"
	pixel_x = -16
	pixel_y = -16
	max_integrity = 400
	blip_state = "recovery_node"
	var/amount = 25
	var/glow_color = "#00B800"

/obj/structure/xeno/cm/recovery_node/process()
	. = ..()
	var/list/candidates = list()
	for(var/mob/living/carbon/xenomorph/sister in orange(1, src))
		if(sister.stat != DEAD && issamexenohive(sister) && can_help(sister))
			candidates += sister
	if(!length(candidates))
		return
	var/mob/living/carbon/xenomorph/picked = pick(candidates)
	picked.visible_message(span_notice("\The [picked] glows as a warm aura envelops them."), span_notice("We feel a warm aura envelop us."))
	picked.add_filter("cm_recovery", 2, outline_filter(1, glow_color))
	addtimer(CALLBACK(picked, TYPE_PROC_REF(/datum, remove_filter), "cm_recovery"), 2 SECONDS)
	help(picked)

/obj/structure/xeno/cm/recovery_node/proc/can_help(mob/living/carbon/xenomorph/sister)
	return sister.health < sister.maxHealth && (sister.resting || sister.health <= 0)

/obj/structure/xeno/cm/recovery_node/proc/help(mob/living/carbon/xenomorph/sister)
	var/heal_amount = amount
	HEAL_XENO_DAMAGE(sister, heal_amount, FALSE)
	sister.updatehealth()

/obj/structure/xeno/cm/recovery_node/plasma_tree
	name = "plasma tree"
	desc = "A tree shaped node that has liquid plasma dripping around it."
	icon_state = "recovery_plasma"
	amount = 75
	glow_color = "#0e6faf"

/obj/structure/xeno/cm/recovery_node/plasma_tree/can_help(mob/living/carbon/xenomorph/sister)
	return sister.resting && sister.plasma_stored < sister.xeno_caste.plasma_max

/obj/structure/xeno/cm/recovery_node/plasma_tree/help(mob/living/carbon/xenomorph/sister)
	sister.gain_plasma(amount)

// ***************************************
// *********** King cocoon
// ***************************************
#define KING_STAGE_WAITING 0
#define KING_STAGE_GROWING 1
#define KING_STAGE_HALFWAY 2
#define KING_STAGE_VOTE 3
#define KING_STAGE_PICK 4
#define KING_STAGE_HATCHED 5

/// Grows a King over ten minutes while the hive keeps two pylons. The hive votes on who it will be.
/obj/structure/xeno/cm/king_cocoon
	name = "alien cocoon"
	desc = "A large pulsating cocoon."
	icon = 'ntf_modular/icons/cmss13/king_hatchery.dmi'
	icon_state = "static"
	pixel_x = -48
	pixel_y = -64
	max_integrity = 2000
	xeno_structure_flags = IGNORE_WEED_REMOVAL|CRITICAL_STRUCTURE|XENO_STRUCT_DAMAGE_ALERT
	blip_state = "core"
	var/stage = KING_STAGE_WAITING
	var/time_to_hatch = 10 MINUTES
	/// Announced that it stopped growing
	var/announced_paused = FALSE
	/// Votes as REF(xeno) = amount, so that we don't hold on to xenos who die or evolve
	var/list/votes = list()
	/// Who will be the King
	var/client/chosen_client

/obj/structure/xeno/cm/king_cocoon/Initialize(mapload, _hivenumber)
	. = ..()
	announce("The King is growing at [get_area(src)]. Protect it, as well as our pylons, at all costs!", "Unusual energy buildup detected in [get_area(src)]. Estimated time until completion: 10 minutes. Recommend termination of the xenomorph structure at that location.")

/obj/structure/xeno/cm/king_cocoon/Destroy()
	if(stage != KING_STAGE_HATCHED)
		announce("THE HATCHERY WAS DESTROYED! VENGEANCE!", "The unusual energy buildup in [get_area(src)] has been stopped.")
	chosen_client = null
	votes = null
	return ..()

/obj/structure/xeno/cm/king_cocoon/proc/announce(hive_message, marine_message)
	xeno_message(hive_message, "xenoannounce", 5, hivenumber, FALSE, src)
	priority_announce(marine_message, "Biological Scanner")

/obj/structure/xeno/cm/king_cocoon/proc/count_pylons()
	. = 0
	for(var/obj/structure/xeno/cm/pylon/pylon in GLOB.xeno_structures_by_hive[hivenumber])
		.++

/obj/structure/xeno/cm/king_cocoon/process()
	. = ..()
	if(stage == KING_STAGE_HATCHED)
		return
	if(count_pylons() < 2)
		icon_state = "static"
		if(!announced_paused)
			announced_paused = TRUE
			announce("The hatchery needs two pylons and has paused its progress!", "The unusual energy buildup in [get_area(src)] has been paused.")
		return
	if(announced_paused)
		announced_paused = FALSE
		announce("The hatchery's progress has resumed!", "The unusual energy buildup in [get_area(src)] has resumed.")
	icon_state = "growing"
	time_to_hatch -= SSslowprocess.wait
	if(stage < KING_STAGE_GROWING)
		stage = KING_STAGE_GROWING
	else if(stage == KING_STAGE_GROWING && time_to_hatch <= 5 MINUTES)
		stage = KING_STAGE_HALFWAY
		announce("The King will hatch in five minutes.", "Estimated time until completion of the energy buildup in [get_area(src)]: 5 minutes.")
	else if(stage == KING_STAGE_HALFWAY && time_to_hatch <= 1 MINUTES)
		stage = KING_STAGE_VOTE
		start_vote()
	else if(stage == KING_STAGE_VOTE && time_to_hatch <= 30 SECONDS)
		stage = KING_STAGE_PICK
		pick_king()
	else if(stage == KING_STAGE_PICK && time_to_hatch <= 0)
		stage = KING_STAGE_HATCHED
		flick("hatching", src)
		addtimer(CALLBACK(src, PROC_REF(hatch)), 2 SECONDS)

/// Everyone who could become the King
/obj/structure/xeno/cm/king_cocoon/proc/get_candidates()
	. = list()
	for(var/mob/living/carbon/xenomorph/sister AS in GLOB.hive_datums[hivenumber].get_all_xenos())
		if(sister.client && sister.stat != DEAD && !isxenoqueen(sister) && !isxenoking(sister) && !isxenohivemind(sister))
			. += sister

/obj/structure/xeno/cm/king_cocoon/proc/start_vote()
	var/list/candidates = get_candidates()
	if(!length(candidates))
		return
	for(var/mob/living/carbon/xenomorph/voter AS in GLOB.hive_datums[hivenumber].get_all_xenos())
		if(voter.client)
			INVOKE_ASYNC(src, PROC_REF(cast_vote), voter, candidates)

/obj/structure/xeno/cm/king_cocoon/proc/cast_vote(mob/living/carbon/xenomorph/voter, list/candidates)
	var/mob/living/carbon/xenomorph/choice = tgui_input_list(voter, "Vote for a sister you wish to become the King.", "Choose a xeno", candidates, timeout = 20 SECONDS)
	if(choice && !QDELETED(src) && stage == KING_STAGE_VOTE)
		votes[REF(choice)]++

/// Asks candidates in order of votes until one accepts
/obj/structure/xeno/cm/king_cocoon/proc/pick_king()
	set waitfor = FALSE
	var/list/candidates = shuffle(get_candidates())
	while(length(candidates) && !chosen_client && !QDELETED(src) && stage == KING_STAGE_PICK)
		var/mob/living/carbon/xenomorph/best = candidates[1]
		for(var/mob/living/carbon/xenomorph/candidate AS in candidates)
			if(votes[REF(candidate)] > votes[REF(best)])
				best = candidate
		candidates -= best
		if(QDELETED(best) || !best.client)
			continue
		if(tgui_alert(best, "The hive wants you to become the King. You will leave your current body. Do you accept?", "King", list("Yes", "No"), 8 SECONDS) == "Yes")
			chosen_client = best.client

/obj/structure/xeno/cm/king_cocoon/proc/hatch()
	icon_state = "hatched"
	density = FALSE
	announce("All hail the King.", "Extreme energy influx detected in [get_area(src)]. Caution is advised.")
	var/mob/living/carbon/xenomorph/king/new_king = new(get_turf(src), FALSE, hivenumber)
	playsound(src, 'sound/voice/alien/queen_command.ogg', 75, FALSE)
	var/mob/living/old_mob = chosen_client?.mob
	chosen_client = null
	if(!old_mob?.mind)
		new_king.offer_mob()
		return
	log_game("[key_name(old_mob)] hatched as the King at [AREACOORD(src)].")
	old_mob.mind.transfer_to(new_king, TRUE)
	if(isxeno(old_mob) && old_mob.stat != DEAD)
		old_mob.offer_mob()

#undef KING_STAGE_WAITING
#undef KING_STAGE_GROWING
#undef KING_STAGE_HALFWAY
#undef KING_STAGE_VOTE
#undef KING_STAGE_PICK
#undef KING_STAGE_HATCHED

// ***************************************
// *********** Blessings menu
// ***************************************
/datum/hive_upgrade/building/cm
	gamemode_flags = ABILITY_ALL_GAMEMODE
	upgrade_flags = UPGRADE_FLAG_USES_TACTICAL
	/// Most the hive can have at once, 0 for no limit
	var/hive_limit = 0

/datum/hive_upgrade/building/cm/New()
	. = ..()
	if(!is_cm_hive_allowed())
		gamemode_flags = NONE

/datum/hive_upgrade/building/cm/can_buy(mob/living/carbon/xenomorph/buyer, silent = TRUE)
	. = ..()
	if(!. || !hive_limit)
		return
	var/amount = 0
	for(var/obj/structure/xeno/built AS in GLOB.xeno_structures_by_hive[buyer.get_xeno_hivenumber()])
		if(built.type == building_type)
			amount++
	if(amount < hive_limit)
		return
	if(!silent)
		to_chat(buyer, span_xenowarning("The hive can't support more of those!"))
	return FALSE

/datum/hive_upgrade/building/cm/cluster
	name = "Hive Cluster"
	desc = "Spreads weeds. Hides the hive around it from air support while two hosts are nested or have burst nearby."
	psypoint_cost = 100
	icon = "cm_cluster"
	building_type = /obj/structure/xeno/cm/cluster
	hive_limit = 8

/datum/hive_upgrade/building/cm/pylon
	name = "Hive Pylon"
	desc = "Spreads weeds far, hides the hive around it from air support and lets ghosts join as lesser xenos."
	psypoint_cost = 300
	icon = "cm_pylon"
	building_type = /obj/structure/xeno/cm/pylon
	hive_limit = 2

/datum/hive_upgrade/building/cm/core
	name = "Hive Core"
	desc = "The heart of the hive. A larger pylon that heals itself and takes in lost larvae."
	psypoint_cost = 500
	icon = "cm_core"
	building_type = /obj/structure/xeno/cm/pylon/core
	hive_limit = 1

/datum/hive_upgrade/building/cm/egg_morpher
	name = "Egg Morpher"
	desc = "Grows facehuggers, stores them, and throws them at hosts that come close."
	psypoint_cost = 200
	icon = "cm_eggmorph"
	building_type = /obj/structure/xeno/cm/egg_morpher
	hive_limit = 6

/datum/hive_upgrade/building/cm/recovery_node
	name = "Recovery Node"
	desc = "Heals xenos that rest next to it, one at a time."
	psypoint_cost = 100
	icon = "cm_recovery"
	building_type = /obj/structure/xeno/cm/recovery_node
	hive_limit = 6

/datum/hive_upgrade/building/cm/plasma_tree
	name = "Plasma Tree"
	desc = "Restores plasma of xenos that rest next to it, one at a time."
	psypoint_cost = 100
	icon = "cm_plasma"
	building_type = /obj/structure/xeno/cm/recovery_node/plasma_tree
	hive_limit = 6

/datum/hive_upgrade/building/cm/resin_pillar
	name = "Resin Pillar"
	desc = "A massive pillar that nothing gets through. Turns brittle after 45 seconds and collapses 45 seconds later."
	psypoint_cost = 50
	icon = "cm_pillar"
	building_type = /obj/structure/xeno/resin_pillar
	building_time = 3 SECONDS

/datum/hive_upgrade/building/cm/strong_acid_pillar
	name = "Strong Acid Pillar"
	desc = "Sprays strong acid at enemies up to five tiles away."
	psypoint_cost = 150
	icon = "cm_acid_pillar"
	building_type = /obj/structure/xeno/acid_pillar/strong
	hive_limit = 4

// Not for sale: Kings evolve here like any other caste. Admins can still spawn a hatchery.
/datum/hive_upgrade/building/cm/king_cocoon
	name = "King Hatchery"
	gamemode_flags = NONE
	desc = "Grows a King over ten minutes, as long as the hive holds two pylons. Everyone will know where it is."
	psypoint_cost = 1200
	icon = "cm_king"
	upgrade_flags = UPGRADE_FLAG_ONETIME|UPGRADE_FLAG_MUST_BE_HIVE_RULER
	building_type = /obj/structure/xeno/cm/king_cocoon
	hive_limit = 1

/datum/asset/spritesheet/blessingmenu/create_spritesheets()
	. = ..()
	InsertAll("", 'ntf_modular/icons/cmss13/buyable_icons.dmi')
