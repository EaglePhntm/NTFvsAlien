/// The cell is done with a faction once this share of its people is dead, captured or has changed sides at the same time.
#define CLF_DRIVE_OUT_SHARE 0.6
/// How often it counts them.
#define CLF_COUNT_INTERVAL (10 SECONDS)

GLOBAL_DATUM_INIT(clf_cell, /datum/clf_cell, new)

/*
 * What the Liberation Force gets done this round, whoever in it does it.
 * Its goal is to drive every faction out: make it withdraw, or kill, capture or recruit most of its people.
 * It is beaten once all of its original members are dead or captured. Agents and recruits don't count for that.
 */
/datum/clf_cell
	/// Minds of everybody who joined the round as part of the cell.
	var/list/datum/mind/members = list()
	/// Minds of everybody who came to it later.
	var/list/datum/mind/recruits = list()
	var/machines_wrecked = 0
	/// People in charge they killed, as names.
	var/list/officials_killed = list()
	var/sleepers_woken = 0
	/// The people of each faction, by key: faction -> list(ckey = /datum/clf_enemy).
	var/list/enemies = list()
	/// The factions that are out right now, to tell members when that changes.
	var/list/factions_out = list()

/datum/clf_cell/New()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))

/datum/clf_cell/proc/is_original(datum/mind/person)
	return person in members

/datum/clf_cell/proc/goals_text()
	return "Drive every faction out of here. A faction is done for once it withdraws, or once [CLF_DRIVE_OUT_SHARE * 100]% of its people are dead, captured or on your side at the same time."

/datum/clf_cell/proc/machine_wrecked()
	machines_wrecked++
	tell_members("A machine is wrecked. That makes [machines_wrecked].")

/datum/clf_cell/proc/on_death(datum/source, mob/living/carbon/human/dead)
	SIGNAL_HANDLER
	if(!ishuman(dead))
		return
	for(var/faction in enemies)
		for(var/player in enemies[faction])
			var/datum/clf_enemy/enemy = enemies[faction][player]
			if(enemy.body?.resolve() == dead)
				enemy.dead = TRUE // The body may be gone before the next count.
	if((dead.real_name in officials_killed) || !is_colony_authority(dead))
		return
	var/mob/living/killer = dead.get_killer()
	if(!killer || !HAS_TRAIT(killer, TRAIT_CLF))
		return
	officials_killed += dead.real_name
	tell_members("[dead.real_name], the [dead.job.title], is dead.")

/datum/clf_cell/proc/tell_members(message)
	for(var/datum/mind/member AS in members | recruits)
		if(member.current && member.current.stat != DEAD)
			to_chat(member.current, span_notice("<b>Cell:</b> [message]"))

// ---- Driving factions out ----

/// A player the cell has to deal with.
/datum/clf_enemy
	var/datum/weakref/body
	var/dead = FALSE

/// Starts counting, in rounds with a CLF.
/datum/clf_cell/proc/start_counting()
	count_enemies()
	addtimer(CALLBACK(src, PROC_REF(count_enemies)), CLF_COUNT_INTERVAL, TIMER_LOOP|TIMER_UNIQUE)

/// Whether they fight for their faction. Colonists live under the militia, but aren't part of it.
/proc/is_faction_fighter(mob/living/carbon/human/person)
	return person.job && (!istype(person.job, /datum/job/survivor) || is_police_job(person.job))

/// Tied up, in a nest, or behind bars going by the records.
/proc/is_captive(mob/living/carbon/person)
	if(person.handcuffed || istype(person.buckled, /obj/structure/bed/nest))
		return TRUE
	for(var/datum/data/record/file AS in GLOB.datacore.security)
		if(file.fields["name"] == person.real_name && file.fields["criminal"] == "Incarcerated")
			return TRUE
	return FALSE

/datum/clf_cell/proc/count_enemies()
	for(var/mob/living/carbon/human/person AS in GLOB.alive_human_list)
		var/true_faction = person.get_true_faction()
		if(!person.ckey || !is_faction_fighter(person) || true_faction == FACTION_CLF || !(true_faction in SSticker.mode?.human_factions))
			continue
		LAZYINITLIST(enemies[true_faction])
		var/datum/clf_enemy/enemy = enemies[true_faction][person.ckey]
		if(!enemy)
			enemy = new
			enemies[true_faction][person.ckey] = enemy
		enemy.body = WEAKREF(person)
		enemy.dead = FALSE
	for(var/faction in enemies)
		var/out = is_driven_out(faction)
		if(out == !!factions_out[faction])
			continue
		factions_out[faction] = out
		tell_members(out ? "[faction] is finished here, as long as it stays that way." : "[faction] is back on its feet.")

/// How many of a faction's people are out of the way, and how many there are: list(out, total).
/datum/clf_cell/proc/faction_losses(faction)
	var/out = 0
	var/total = 0
	for(var/player in enemies[faction])
		var/datum/clf_enemy/enemy = enemies[faction][player]
		var/mob/living/carbon/human/person = enemy.body?.resolve()
		if(!enemy.dead && (!person || (!person.client && person.afk_status == MOB_DISCONNECTED)))
			continue // They left the round.
		total++
		if(enemy.dead || person.stat == DEAD || person.get_true_faction() != faction || HAS_TRAIT(person, TRAIT_CLF) || is_captive(person))
			out++
	return list(out, total)

/datum/clf_cell/proc/is_driven_out(faction)
	if(faction_has_withdrawn(faction))
		return TRUE
	var/list/losses = faction_losses(faction)
	return losses[2] > 0 && losses[1] >= losses[2] * CLF_DRIVE_OUT_SHARE

/// Every faction that has or had people here. One that nobody plays doesn't matter.
/datum/clf_cell/proc/factions_present()
	. = list()
	for(var/faction in enemies)
		if(faction_has_withdrawn(faction) || faction_losses(faction)[2])
			. += faction

/datum/clf_cell/proc/has_won()
	var/list/present = factions_present()
	for(var/faction in present)
		if(!is_driven_out(faction))
			return FALSE
	return length(present) > 0

/// Whether there were original members, and every one of them is dead or captured.
/datum/clf_cell/proc/is_beaten()
	if(faction_has_withdrawn(FACTION_CLF))
		return TRUE
	var/beaten = FALSE
	for(var/datum/mind/member AS in members)
		var/mob/living/carbon/human/body = member.current
		if(QDELETED(body) || body.stat == DEAD || (ishuman(body) && is_captive(body)))
			beaten = TRUE
			continue
		if(isobserver(body) || isnewplayer(body))
			beaten = TRUE
			continue
		if(!body.client && body.afk_status == MOB_DISCONNECTED)
			continue // They left. That beats nobody.
		return FALSE
	return beaten

/// Its part of the report at the end of the round. Null if there was no cell.
/datum/clf_cell/proc/report()
	if(!length(members))
		return null
	var/list/lines = list("<span class='header'>The Colonial Liberation Force cell was:</span>")
	for(var/datum/mind/member AS in members)
		lines += printplayer(member)
	if(length(recruits))
		lines += "<b>Its recruits were:</b>"
		for(var/datum/mind/recruit AS in recruits)
			lines += printplayer(recruit)
	for(var/faction in factions_present())
		var/list/losses = faction_losses(faction)
		var/fate = faction_has_withdrawn(faction) ? "withdrew" : "[losses[1]] of [losses[2]] dead, captured or turned"
		lines += "<b>Drive out [faction]</b>: [fate]. [is_driven_out(faction) ? span_greentext("Success!") : span_redtext("Fail.")]"
	if(length(officials_killed))
		lines += "<b>People in charge killed</b>: [english_list(officials_killed)]"
	if(machines_wrecked)
		lines += "<b>Machines wrecked</b>: [machines_wrecked]"
	if(sleepers_woken)
		lines += "<b>Sleeper agents woken</b>: [sleepers_woken]"
	if(has_won())
		lines += "<span class='greentext big'>The cell succeeded!</span>"
	else if(is_beaten())
		lines += "<span class='redtext big'>The cell was wiped out!</span>"
	else
		lines += "<span class='redtext big'>The cell has failed!</span>"
	return "<div class='panel redborder'>[lines.Join("<br>")]</div>"

#undef CLF_DRIVE_OUT_SHARE
#undef CLF_COUNT_INTERVAL

// ---- Their base ----

/obj/machinery/computer/communications/clf_cell
	name = "patched-up transmitter"
	desc = "A communications console with half its panels missing."
	req_access = list(ACCESS_CLF)
	basic_comms = TRUE
	faction = FACTION_CLF

/// Sells the cell weapons and supplies. Only members can open it.
/obj/machinery/vending/black_market/clf_market
	name = "back-door trader"
	desc = "A freight locker with a card reader wired to it."
	wrenchable = FALSE
	isshared = TRUE
	products = list(
		"Weapons" = list(
			/obj/item/weapon/gun/pistol/holdout = 4,
			/obj/item/weapon/gun/revolver/small = 3,
			/obj/item/weapon/gun/shotgun/double/sawn = 2,
			/obj/item/weapon/gun/shotgun/pump/bolt = 2,
			/obj/item/weapon/sword/machete = 3,
			/obj/item/weapon/gun/rifle/som_carbine = 8,
			/obj/item/weapon/gun/rifle/mpi_km = 10,
			/obj/item/weapon/gun/rifle/garand = 5,
			/obj/item/weapon/gun/rifle/m16 = 10,
			/obj/item/weapon/gun/smg/m25 = 15,
		),
		"Ammunition" = list(
			/obj/item/ammo_magazine/pistol/holdout = 12,
			/obj/item/ammo_magazine/revolver/small = 12,
			/obj/item/ammo_magazine/handful/buckshot = 12,
			/obj/item/ammo_magazine/rifle/bolt = 8,
			/obj/item/ammo_magazine/smg/skorpion = 6,
			/obj/item/ammo_magazine/rifle/mpi_km = 20,
			/obj/item/ammo_magazine/rifle/mpi_km/carbine = 20,
			/obj/item/ammo_magazine/rifle/mpi_km/rubber = 10,
			/obj/item/ammo_magazine/rifle/boltclip = 50,
			/obj/item/ammo_magazine/smg/m25 = 50,
			/obj/item/ammo_magazine/rifle/m16 = 40,
			/obj/item/ammo_magazine/rifle/m16_quadstack = 20,
			/obj/item/ammo_magazine/rifle/m16_cmag = 10,
			/obj/item/ammo_magazine/packet/pnato = 15,
			/obj/item/ammo_magazine/packet/pwarsaw = 15,
		),
		"Trouble" = list(
			/obj/item/sabotage_charge = 6,
			/obj/item/explosive/grenade/incendiary/molotov = 6,
			/obj/item/explosive/grenade/pipe_bomb = 4,
			/obj/item/explosive/grenade/smokebomb = 4,
			/obj/item/restraints/handcuffs/zip = 6,
			/obj/item/clothing/head/head_sack = 6,
			/obj/item/clothing/head/head_sack/light = 6,
			/obj/item/forged_id_kit = 1,
			/obj/item/explosive/grenade/flashbang = 10,
		),
		"Supplies" = list(
			/obj/item/storage/firstaid/regular = 6,
			/obj/item/stack/medical/heal_pack/gauze = 30,
			/obj/item/clothing/mask/balaclava = 15,
			/obj/item/tool/multitool = 2,
			/obj/item/encryptionkey/clf = 5,
			/obj/item/clothing/suit/armor/bulletproof = 15,
			/obj/item/clothing/head/helmet/marine/stolen = 15,
			/obj/item/clothing/head/modular/m10x/stolen/clf = 15,
			/obj/item/clothing/suit/modular/xenonauten/ablative/vest = 3,
			/obj/item/clothing/suit/modular/xenonauten/ablative/bikini = 3,
			/obj/item/clothing/suit/modular/xenonauten/bulletresistant/vest = 3,
			/obj/item/clothing/suit/modular/xenonauten/bulletresistant/bikini = 3,
			/obj/item/attachable/angledgrip = 3,
			/obj/item/attachable/reddot = 3,
			/obj/item/attachable/compensator = 2,
			/obj/item/attachable/extended_barrel = 3,
			/obj/item/attachable/verticalgrip = 2,
			/obj/item/attachable/suppressor = 1,
			/obj/item/attachable/scope/mini = 3,
			/obj/item/attachable/heavy_barrel = 1,
			/obj/item/tool/pickaxe = 5,
		),
	)
	prices = list(
		/obj/item/weapon/gun/pistol/holdout = 10,
		/obj/item/weapon/gun/revolver/small = 25,
		/obj/item/weapon/gun/shotgun/double/sawn = 50,
		/obj/item/weapon/gun/shotgun/pump/bolt = 100,
		/obj/item/weapon/sword/machete = 10,
		/obj/item/ammo_magazine/pistol/holdout = 1,
		/obj/item/ammo_magazine/revolver/small = 1,
		/obj/item/ammo_magazine/handful/buckshot = 1,
		/obj/item/ammo_magazine/rifle/bolt = 5,
		/obj/item/ammo_magazine/rifle/boltclip = 1,
		/obj/item/ammo_magazine/smg/skorpion = 1,
		/obj/item/sabotage_charge = 50,
		/obj/item/explosive/grenade/incendiary/molotov = 40,
		/obj/item/explosive/grenade/pipe_bomb = 70,
		/obj/item/explosive/grenade/smokebomb = 30,
		/obj/item/restraints/handcuffs/zip = 1,
		/obj/item/forged_id_kit = 50,
		/obj/item/storage/firstaid/regular = 15,
		/obj/item/stack/medical/heal_pack/gauze = 5,
		/obj/item/clothing/mask/balaclava = 1,
		/obj/item/tool/multitool = 5,
		/obj/item/encryptionkey/clf = 5,
		/obj/item/clothing/head/head_sack = 1,
		/obj/item/clothing/head/head_sack/light = 1,
		/obj/item/ammo_magazine/rifle/mpi_km = 8,
		/obj/item/ammo_magazine/rifle/mpi_km/carbine = 5,
		/obj/item/ammo_magazine/rifle/mpi_km/rubber = 3,
		/obj/item/weapon/gun/rifle/som_carbine = 100,
		/obj/item/weapon/gun/rifle/mpi_km = 75,
		/obj/item/weapon/gun/rifle/garand = 75,
		/obj/item/weapon/gun/rifle/m16 = 100,
		/obj/item/explosive/grenade/flashbang = 20,
		/obj/item/clothing/suit/armor/bulletproof = 40,
		/obj/item/clothing/head/helmet/marine/stolen = 30,
		/obj/item/clothing/suit/modular/xenonauten/ablative/vest = 100,
		/obj/item/clothing/suit/modular/xenonauten/ablative/bikini = 100,
		/obj/item/clothing/suit/modular/xenonauten/bulletresistant/vest = 100,
		/obj/item/clothing/suit/modular/xenonauten/bulletresistant/bikini = 100,
		/obj/item/attachable/angledgrip = 10,
		/obj/item/attachable/reddot = 10,
		/obj/item/attachable/compensator = 10,
		/obj/item/attachable/extended_barrel = 10,
		/obj/item/attachable/verticalgrip = 20,
		/obj/item/attachable/suppressor = 20,
		/obj/item/attachable/scope/mini = 20,
		/obj/item/attachable/heavy_barrel = 40,
		/obj/item/tool/pickaxe = 10,
		/obj/item/weapon/gun/smg/m25 = 40,
		/obj/item/ammo_magazine/smg/m25 = 2,
		/obj/item/ammo_magazine/rifle/m16 = 5,
		/obj/item/ammo_magazine/rifle/m16_quadstack = 12,
		/obj/item/ammo_magazine/rifle/m16_cmag = 25,
		/obj/item/ammo_magazine/packet/pnato = 30,
		/obj/item/ammo_magazine/packet/pwarsaw = 30,
		/obj/item/clothing/head/modular/m10x/stolen/clf = 30,
	)

/obj/machinery/vending/black_market/clf_market/is_customer(mob/user)
	return HAS_TRAIT(user, TRAIT_CLF)

/obj/structure/closet/crate/clf_stolen_freight
	name = "stolen freight"
	desc = "A crate with the shipping label torn off."

/obj/structure/closet/crate/clf_stolen_freight/PopulateContents()
	new /obj/item/sabotage_charge(src)
	new /obj/item/sabotage_charge(src)
	new /obj/item/storage/toolbox/mechanical(src)
	new /obj/item/storage/firstaid/regular(src)
	new /obj/item/stack/sheet/metal/medium_stack(src)
	new /obj/item/storage/box/zipcuffs(src)
	for(var/i in 1 to 4)
		new /obj/item/reagent_containers/food/drinks/cans/waterbottle(src)
		new /obj/item/flashlight(src)

/// How far from the hideout's ladder its way out can be.
#define HIDEOUT_EXIT_RANGE 12

/obj/structure/ladder/id_linked/LateInitialize()
	if(!id && !up && !down && istype(get_area(src), /area/antag_ship/clf_base))
		make_way_out()
	else if(id && !up && !down)
		sort_by_level()
	return ..()

/// Two ladders with the same id whose map doesn't say which one is higher would never connect. The one on the upper level is.
/obj/structure/ladder/id_linked/proc/sort_by_level()
	for(var/obj/structure/ladder/id_linked/other in GLOB.ladder_list)
		if(other == src || other.id != id || other.height != height || other.z == z)
			continue
		if(other.z > z)
			other.height++
		else
			height++
		return

/// A hideout whose ladder leads nowhere would trap the whole cell, so this puts the other end on the closest open ground above.
/obj/structure/ladder/id_linked/proc/make_way_out()
	var/turf/here = get_turf(src)
	var/turf/above = GET_TURF_ABOVE(here)
	if(!above)
		return
	var/turf/closest
	for(var/turf/open/spot in RANGE_TURFS(HIDEOUT_EXIT_RANGE, above))
		if(!istype(spot.loc, /area/outerlands) || !SSouterlands_seam.walkable(spot) || is_blocked_turf(spot))
			continue
		if(!closest || get_dist(spot, above) < get_dist(closest, above))
			closest = spot
	if(!closest)
		return
	var/obj/structure/ladder/id_linked/way_out = new(closest)
	id = "clf_hideout"
	way_out.id = id
	way_out.height = height + 1
	link_up(way_out)

#undef HIDEOUT_EXIT_RANGE

/// The cell can open every door of its hideout, whoever that kind of door is usually for. Some of them start behind one.
/obj/machinery/door/airlock/Initialize(mapload)
	. = ..()
	if((length(req_access) || length(req_one_access)) && istype(get_area(src), /area/antag_ship/clf_base))
		req_access = list(ACCESS_CLF)
		req_one_access = null
