/**
 * Royal resin and the boons it buys, for a while or for good, for a whole hive.
 * Follows CM-SS13's hive buffs, from its hivebuff.dm. Costs, durations and required pylons are the same.
 */
/// Share of the hosts that have to be on the ground with our pylons before a hive can ask for boons
#define BOON_REQUIRED_DANGER 0.25
/// How often fortified resin walls repair themselves, and by how much
#define FORTIFIED_WALL_INTERVAL (10 SECONDS)
#define FORTIFIED_WALL_REPAIR 15
/// Trait for xenos that fire can't hurt
#define TRAIT_BOON_FIREPROOF "boon_fireproof"
/// Source of the traits that boons give
#define BOON_TRAIT "royal_boon"

// ***************************************
// *********** Hive side
// ***************************************
/datum/hive_status
	/// What the ruler buys boons with
	var/royal_resin = 0
	/// Pylons that hold a comms tower
	var/list/obj/structure/xeno/cm/pylon/relay/relay_pylons = list()
	/// Boons that are active right now
	var/list/datum/hive_boon/active_boons = list()
	/// Types of the one-time boons we've had
	var/list/used_boons = list()

/datum/hive_status/proc/gain_royal_resin(amount = 1)
	royal_resin = min(royal_resin + amount, ROYAL_RESIN_MAX)
	if(living_xeno_ruler)
		to_chat(living_xeno_ruler, span_xenonotice("The hive has [royal_resin] of [ROYAL_RESIN_MAX] royal resin. We can spend it on boons in the blessings menu."))

/datum/hive_status/proc/has_hive_core()
	for(var/obj/structure/xeno/cm/pylon/core/core in GLOB.xeno_structures_by_hive[hivenumber])
		return TRUE
	return FALSE

/// Returns our active boon of this type or a subtype of it
/datum/hive_status/proc/get_boon(boon_type)
	return locate(boon_type) in active_boons

/datum/hive_status/add_xeno(mob/living/carbon/xenomorph/X)
	. = ..()
	if(X.stat == DEAD)
		return
	for(var/datum/hive_boon/boon AS in active_boons)
		boon.add_xeno(X)

/datum/hive_status/remove_xeno(mob/living/carbon/xenomorph/X)
	for(var/datum/hive_boon/boon AS in active_boons)
		boon.remove_xeno(X)
	return ..()

/datum/hive_status/on_xeno_death(mob/living/carbon/xenomorph/dead_xeno)
	for(var/datum/hive_boon/boon AS in active_boons)
		boon.remove_xeno(dead_xeno)
	return ..()

/datum/hive_status/on_xeno_revive(mob/living/carbon/xenomorph/X)
	. = ..()
	for(var/datum/hive_boon/boon AS in active_boons)
		boon.add_xeno(X)

/datum/hive_status/normal/check_ruler()
	return ..() || !!get_boon(/datum/hive_boon/evolution/major)

/// Share of the hosts that are on the same level as one of our pylons
/datum/hive_status/proc/get_boon_danger()
	var/total = 0
	var/near_pylons = 0
	for(var/mob/living/carbon/human/host AS in GLOB.alive_human_list)
		if(!host.job || factions_are_allied(faction, host.get_true_faction()))
			continue
		total++
		for(var/pylon in relay_pylons)
			if(is_on_connected_level(pylon, host))
				near_pylons++
				break
	return total ? near_pylons / total : 0

/// Returns why this xeno can't get this boon for the hive right now, or null if they can
/datum/hive_status/proc/get_boon_refusal(mob/living/carbon/xenomorph/buyer, datum/hive_boon/boon_type)
	if(QDELETED(buyer) || buyer.stat != CONSCIOUS || buyer.get_hive() != src || living_xeno_ruler != buyer)
		return "Only the hive's ruler can ask for boons!"
	if(!length(relay_pylons))
		return "We have to take a comms tower with a hive cluster first!"
	if(length(relay_pylons) < initial(boon_type.pylons_needed))
		return "We need to hold [initial(boon_type.pylons_needed)] comms towers for this!"
	if(royal_resin < initial(boon_type.cost))
		return "We have [royal_resin] royal resin, and this needs [initial(boon_type.cost)]!"
	if(initial(boon_type.one_time) && (boon_type in used_boons))
		return "We can only have this once!"
	for(var/datum/hive_boon/active AS in active_boons)
		// A boon and its major version don't go together
		if(istype(active, boon_type) || ispath(boon_type, active.type))
			return "[active.name] is still active!"
	if(get_boon_danger() < BOON_REQUIRED_DANGER)
		return "There aren't enough hosts here to be worth it!"

/// For the radial menu, which closes once this is FALSE
/datum/hive_status/proc/is_choosing_boon(mob/living/carbon/xenomorph/buyer)
	return !QDELETED(buyer) && buyer.stat == CONSCIOUS && living_xeno_ruler == buyer

/// Lets the ruler choose and buy a boon. Returns TRUE if they got one.
/datum/hive_status/proc/choose_boon(mob/living/carbon/xenomorph/buyer)
	var/list/choices = list()
	var/list/types_by_name = list()
	var/refusal
	for(var/datum/hive_boon/boon_type AS in subtypesof(/datum/hive_boon))
		var/boon_refusal = get_boon_refusal(buyer, boon_type)
		if(boon_refusal)
			refusal ||= boon_refusal
			continue
		var/choice = "[initial(boon_type.name)] ([initial(boon_type.cost)] royal resin)"
		choices[choice] = image('ntf_modular/icons/cmss13/hive_boons.dmi', icon_state = initial(boon_type.icon_state))
		types_by_name[choice] = boon_type
	if(!length(choices))
		to_chat(buyer, span_xenowarning("No boons are available. [refusal]"))
		return FALSE

	SStgui.close_user_uis(buyer, purchases)
	var/chosen = show_radial_menu(buyer, buyer, choices, radius = 48, custom_check = CALLBACK(src, PROC_REF(is_choosing_boon), buyer), tooltips = TRUE)
	if(!chosen)
		return FALSE
	var/datum/hive_boon/chosen_type = types_by_name[chosen]
	if(tgui_alert(buyer, "[initial(chosen_type.desc)] It costs [initial(chosen_type.cost)] of our [royal_resin] royal resin.", initial(chosen_type.name), list("Yes", "No"), 20 SECONDS) != "Yes")
		return FALSE

	// A lot can change while the ruler makes up their mind
	refusal = get_boon_refusal(buyer, chosen_type)
	if(refusal)
		to_chat(buyer, span_xenowarning(refusal))
		return FALSE
	log_game("[key_name(buyer)] bought [initial(chosen_type.name)] for the [name] hive with [initial(chosen_type.cost)] royal resin.")
	message_admins("[ADMIN_TPMONTY(buyer)] bought [initial(chosen_type.name)] for the [name] hive.")
	royal_resin -= initial(chosen_type.cost)
	start_boon(chosen_type)
	return TRUE

/datum/hive_status/proc/start_boon(boon_type)
	var/datum/hive_boon/boon = new boon_type(src)
	if(boon.one_time)
		used_boons += boon_type
	xeno_message(boon.start_message, "xenoannounce", 5, TRUE)
	if(!boon.duration)
		boon.on_start()
		qdel(boon)
		return
	active_boons += boon
	boon.on_start()
	for(var/mob/living/carbon/xenomorph/xeno AS in get_all_xenos())
		boon.add_xeno(xeno)
	boon.end_timer = addtimer(CALLBACK(boon, TYPE_PROC_REF(/datum/hive_boon, expire)), boon.duration, TIMER_STOPPABLE|TIMER_DELETE_ME)
	return boon

/mob/living/carbon/xenomorph/get_status_tab_items()
	. = ..()
	if(!hive)
		return
	if(hive.royal_resin || length(hive.relay_pylons))
		. += "Royal Resin: [hive.royal_resin]/[ROYAL_RESIN_MAX]"
	for(var/datum/hive_boon/boon AS in hive.active_boons)
		. += "[boon.name]: [DisplayTimeText(timeleft(boon.end_timer), 1)]"

// ***************************************
// *********** Blessings menu
// ***************************************
/datum/hive_upgrade/royal_boon
	name = "Royal Boons"
	desc = "Spend royal resin on a boon for the whole hive. Royal resin grows from relay pylons, which hive clusters turn into next to broken comms towers. Costs no psy points."
	category = "Xenos"
	psypoint_cost = 0
	icon = "cm_royal"
	upgrade_flags = UPGRADE_FLAG_MUST_BE_HIVE_RULER

/datum/hive_upgrade/royal_boon/New()
	. = ..()
	if(!is_cm_hive_allowed())
		gamemode_flags = NONE

/datum/hive_upgrade/royal_boon/on_buy(mob/living/carbon/xenomorph/buyer)
	if(!buyer.get_hive()?.choose_boon(buyer))
		return FALSE
	return ..()

/datum/asset/spritesheet/blessingmenu/create_spritesheets()
	. = ..()
	Insert("cm_royal", 'ntf_modular/icons/cmss13/hive_boons.dmi', "cm_royal")

// ***************************************
// *********** Boons
// ***************************************
/// Something good for every xeno of a hive. None of them change a xeno's stats, so there is nothing to put back wrong.
/datum/hive_boon
	var/name = "boon"
	var/desc = ""
	/// In hive_boons.dmi
	var/icon_state = "health"
	/// In royal resin
	var/cost = 1
	/// How many comms towers the hive has to hold to buy it
	var/pylons_needed = 1
	/// 0 for boons that do their work at once
	var/duration = 0
	/// Whether the hive can only have it once a round
	var/one_time = FALSE
	/// What the hive hears when it starts
	var/start_message = ""
	var/datum/hive_status/hive
	/// Xenos that have the boon right now
	var/list/mob/living/carbon/xenomorph/blessed = list()
	var/end_timer

/datum/hive_boon/New(datum/hive_status/new_hive)
	. = ..()
	hive = new_hive

/datum/hive_boon/Destroy()
	for(var/xeno in blessed.Copy())
		remove_xeno(xeno)
	hive?.active_boons -= src
	hive = null
	return ..()

/// Effects on the hive as a whole
/datum/hive_boon/proc/on_start()
	return

/datum/hive_boon/proc/expire()
	hive.xeno_message("[name] has faded.", "xenoannounce", 3, TRUE)
	qdel(src)

/datum/hive_boon/proc/add_xeno(mob/living/carbon/xenomorph/xeno)
	if(xeno in blessed)
		return
	blessed += xeno
	bless(xeno)

/datum/hive_boon/proc/remove_xeno(mob/living/carbon/xenomorph/xeno)
	if(!(xeno in blessed))
		return
	blessed -= xeno
	unbless(xeno)

/// Effects on each xeno
/datum/hive_boon/proc/bless(mob/living/carbon/xenomorph/xeno)
	return

/// Has to undo everything that bless() does
/datum/hive_boon/proc/unbless(mob/living/carbon/xenomorph/xeno)
	return

/datum/hive_boon/larva
	name = "Surge of Larva"
	desc = "Gives the hive 5 burrowed larvae at once. Only once a round."
	icon_state = "larba"
	cost = 5
	one_time = TRUE
	start_message = "Our ruler has called 5 more larvae to join the hive!"

/datum/hive_boon/larva/on_start()
	var/datum/job/xeno_job = SSjob.GetJobType(GLOB.hivenumber_to_job_type[hive.hivenumber])
	xeno_job?.add_job_positions(5)
	hive.update_tier_limits()

/datum/hive_boon/evolution
	name = "Boon of Evolution"
	desc = "Doubles how fast we evolve for 5 minutes."
	duration = 5 MINUTES
	start_message = "Our ruler has blessed us with faster evolution."

/datum/hive_boon/evolution/major
	name = "Major Boon of Evolution"
	desc = "Doubles how fast we evolve for 10 minutes. We keep evolving even if we lose our ruler."
	icon_state = "health_m"
	cost = 2
	pylons_needed = 2
	duration = 10 MINUTES
	start_message = "Our ruler has blessed us with faster evolution, with or without a ruler."

/mob/living/carbon/xenomorph/update_evolving(seconds_per_tick)
	return ..(hive?.get_boon(/datum/hive_boon/evolution) ? seconds_per_tick * 2 : seconds_per_tick)

/datum/hive_boon/fire
	name = "Boon of Fire Resistance"
	desc = "Makes us immune to fire for 5 minutes. Lava still burns."
	icon_state = "shield"
	cost = 2
	duration = 5 MINUTES
	start_message = "Our ruler has covered us in flame-resistant chitin."

/datum/hive_boon/fire/bless(mob/living/carbon/xenomorph/xeno)
	ADD_TRAIT(xeno, TRAIT_NON_FLAMMABLE, BOON_TRAIT)
	ADD_TRAIT(xeno, TRAIT_BOON_FIREPROOF, BOON_TRAIT)
	xeno.extinguish_mob()

/datum/hive_boon/fire/unbless(mob/living/carbon/xenomorph/xeno)
	REMOVE_TRAIT(xeno, TRAIT_NON_FLAMMABLE, BOON_TRAIT)
	REMOVE_TRAIT(xeno, TRAIT_BOON_FIREPROOF, BOON_TRAIT)

/// Fire armor wouldn't do, as sunder wears it down
/mob/living/carbon/xenomorph/modify_by_armor(damage_amount, armor_type, penetration, def_zone, attack_dir)
	if(armor_type == FIRE && HAS_TRAIT(src, TRAIT_BOON_FIREPROOF))
		return 0
	return ..()

/mob/living/carbon/xenomorph/fire_act(burn_level)
	if(HAS_TRAIT(src, TRAIT_BOON_FIREPROOF))
		return
	return ..()

/datum/hive_boon/aggression
	name = "Boon of Aggression"
	desc = "Our slashes do 5 more damage to living things for 5 minutes."
	icon_state = "slash"
	duration = 5 MINUTES
	start_message = "Our ruler has blessed us with sharp claws."
	var/extra_damage = 5

/datum/hive_boon/aggression/major
	name = "Major Boon of Aggression"
	desc = "Our slashes do 10 more damage to living things for 10 minutes."
	icon_state = "slash_m"
	cost = 2
	pylons_needed = 2
	duration = 10 MINUTES
	start_message = "Our ruler has blessed us with razor-sharp claws."
	extra_damage = 10

// Added to each slash. The ravager's rage sets the melee modifier back to 1 when it ends, which would leave a bonus
// that was added to that modifier in the negative.
/datum/hive_boon/aggression/bless(mob/living/carbon/xenomorph/xeno)
	RegisterSignal(xeno, COMSIG_XENOMORPH_ATTACK_LIVING, PROC_REF(on_slash))

/datum/hive_boon/aggression/unbless(mob/living/carbon/xenomorph/xeno)
	UnregisterSignal(xeno, COMSIG_XENOMORPH_ATTACK_LIVING)

/datum/hive_boon/aggression/proc/on_slash(datum/source, mob/living/target, damage, list/damage_mod, list/armor_mod)
	SIGNAL_HANDLER
	damage_mod += extra_damage

/datum/hive_boon/fortification
	name = "Boon of Fortification"
	desc = "For 5 minutes our clusters, recovery nodes and plasma trees repair themselves, the nodes and trees work twice as fast, egg morphers grow huggers faster, and resin walls that get damaged grow back."
	icon_state = "building"
	duration = 5 MINUTES
	start_message = "The resin around us starts moving and shifting..."
	/// Resin walls that were damaged since we started
	var/list/turf/closed/wall/resin/damaged_walls = list()

/datum/hive_boon/fortification/on_start()
	addtimer(CALLBACK(src, PROC_REF(repair_walls)), FORTIFIED_WALL_INTERVAL, TIMER_LOOP|TIMER_DELETE_ME)

/datum/hive_boon/fortification/proc/repair_walls()
	for(var/turf/wall_turf AS in damaged_walls.Copy())
		var/turf/closed/wall/resin/wall = wall_turf
		if(!istype(wall) || wall.hivenumber != hive.hivenumber || wall.wall_integrity >= wall.max_integrity)
			damaged_walls -= wall_turf
			continue
		wall.repair_damage(FORTIFIED_WALL_REPAIR)

/turf/closed/wall/resin/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, armour_penetration = 0, mob/living/blame_mob)
	// If this destroys us we're another turf afterwards
	var/datum/hive_status/hive = GLOB.hive_datums[hivenumber]
	. = ..()
	var/datum/hive_boon/fortification/boon = hive?.get_boon(/datum/hive_boon/fortification)
	if(boon)
		boon.damaged_walls |= src

/obj/structure/xeno/cm/proc/is_fortified()
	return !!GLOB.hive_datums[hivenumber]?.get_boon(/datum/hive_boon/fortification)

/obj/structure/xeno/cm/cluster
	COOLDOWN_DECLARE(fortified_repair)

/obj/structure/xeno/cm/cluster/process()
	. = ..()
	if(!is_fortified() || obj_integrity >= max_integrity || !COOLDOWN_FINISHED(src, fortified_repair))
		return
	COOLDOWN_START(src, fortified_repair, 20 SECONDS)
	repair_damage(max_integrity)

/obj/structure/xeno/cm/recovery_node/process()
	. = ..()
	if(is_fortified() && obj_integrity < max_integrity)
		repair_damage(25)

/obj/structure/xeno/cm/recovery_node/help(mob/living/carbon/xenomorph/sister)
	. = ..()
	if(is_fortified())
		..()

/obj/structure/xeno/cm/recovery_node/plasma_tree/help(mob/living/carbon/xenomorph/sister)
	. = ..()
	if(is_fortified())
		..()

/obj/structure/xeno/cm/egg_morpher/process()
	. = ..()
	if(is_fortified() && COOLDOWN_TIMELEFT(src, hugger_growth) > 30 SECONDS)
		COOLDOWN_START(src, hugger_growth, 30 SECONDS)

#undef BOON_REQUIRED_DANGER
#undef FORTIFIED_WALL_INTERVAL
#undef FORTIFIED_WALL_REPAIR
