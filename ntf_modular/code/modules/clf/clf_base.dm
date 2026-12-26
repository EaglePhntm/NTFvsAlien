/// What the cell sets out to do in a round. Machines wrecked with sabotage charges, and people in charge killed.
#define CLF_MACHINE_GOAL 4
#define CLF_OFFICIAL_GOAL 2

GLOBAL_DATUM_INIT(clf_cell, /datum/clf_cell, new)

/*
 * What the Liberation Force got done this round, whoever in it did it: the cell itself, or its agents among the colonists.
 * Keeps members up to date, and reports when the round ends.
 */
/datum/clf_cell
	/// Minds of everybody who spawned as part of the cell. Agents have a report of their own.
	var/list/datum/mind/members = list()
	var/machines_wrecked = 0
	/// People in charge they killed, as names.
	var/list/officials_killed = list()
	var/sleepers_woken = 0

/datum/clf_cell/New()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))

/datum/clf_cell/proc/goals_text()
	return "Wreck [CLF_MACHINE_GOAL] machines with sabotage charges, and kill [CLF_OFFICIAL_GOAL] of the people in charge: NTC command, militia leaders or a marshal."

/datum/clf_cell/proc/machine_wrecked()
	machines_wrecked++
	tell_members("[machines_wrecked] of [CLF_MACHINE_GOAL] machines wrecked.")

/datum/clf_cell/proc/on_death(datum/source, mob/living/carbon/human/dead)
	SIGNAL_HANDLER
	if(!ishuman(dead) || (dead.real_name in officials_killed) || !is_colony_authority(dead))
		return
	var/mob/living/killer = dead.get_killer()
	if(!killer || !HAS_TRAIT(killer, TRAIT_CLF))
		return
	officials_killed += dead.real_name
	tell_members("[dead.real_name], the [dead.job.title], is dead. That makes [length(officials_killed)] of [CLF_OFFICIAL_GOAL].")

/datum/clf_cell/proc/tell_members(message)
	for(var/datum/mind/member AS in members)
		if(member.current && member.current.stat != DEAD)
			to_chat(member.current, span_notice("<b>Cell:</b> [message]"))

/// Its part of the report at the end of the round. Null if there was no cell.
/datum/clf_cell/proc/report()
	if(!length(members))
		return null
	var/list/lines = list("<span class='header'>The Colonial Liberation Force cell was:</span>")
	for(var/datum/mind/member AS in members)
		lines += printplayer(member)
	var/machines_done = machines_wrecked >= CLF_MACHINE_GOAL
	var/officials_done = length(officials_killed) >= CLF_OFFICIAL_GOAL
	lines += "<b>Machines wrecked</b>: [machines_wrecked] of [CLF_MACHINE_GOAL] [machines_done ? span_greentext("Success!") : span_redtext("Fail.")]"
	lines += "<b>People in charge killed</b>: [length(officials_killed)] of [CLF_OFFICIAL_GOAL][length(officials_killed) ? " ([english_list(officials_killed)])" : ""] [officials_done ? span_greentext("Success!") : span_redtext("Fail.")]"
	if(sleepers_woken)
		lines += "<b>Sleeper agents woken</b>: [sleepers_woken]"
	if(machines_done && officials_done)
		lines += "<span class='greentext big'>The cell succeeded!</span>"
	else
		lines += "<span class='redtext big'>The cell has failed!</span>"
	return "<div class='panel redborder'>[lines.Join("<br>")]</div>"

#undef CLF_MACHINE_GOAL
#undef CLF_OFFICIAL_GOAL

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
			/obj/item/ammo_magazine/rifle/mpi_km/plum = 15,
			/obj/item/ammo_magazine/rifle/mpi_km/carbine/plum = 15,
			/obj/item/ammo_magazine/rifle/mpi_km/rubber = 10,
			/obj/item/ammo_magazine/rifle/boltclip = 50,
			/obj/item/ammo_magazine/smg/m25 = 50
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
		/obj/item/ammo_magazine/rifle/mpi_km/plum = 8,
		/obj/item/ammo_magazine/rifle/mpi_km/carbine/plum = 5,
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
		/obj/item/ammo_magazine/smg/m25 = 2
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
