/*
 * Hostile gunners, one for each weight of gun, mostly to test vehicle armour with. They shoot at anybody who isn't also
 * hostile, whether they're in a vehicle or not.
 */
/mob/living/carbon/human/realspace_gunner
	faction = FACTION_HOSTILE
	var/datum/outfit/realspace_gunner/gunner_outfit = /datum/outfit/realspace_gunner

/mob/living/carbon/human/realspace_gunner/Initialize(mapload)
	. = ..()
	set_skills(getSkillsType(/datum/skills/combat_engineer))
	INVOKE_ASYNC(src, PROC_REF(equipOutfit), gunner_outfit)
	name = initial(gunner_outfit.name)
	real_name = name
	AddComponent(/datum/component/ai_controller, /datum/ai_behavior/human)
	faction = FACTION_HOSTILE

/mob/living/carbon/human/realspace_gunner/rifle
	gunner_outfit = /datum/outfit/realspace_gunner/rifle

/mob/living/carbon/human/realspace_gunner/heavy
	gunner_outfit = /datum/outfit/realspace_gunner/heavy

/mob/living/carbon/human/realspace_gunner/autocannon
	gunner_outfit = /datum/outfit/realspace_gunner/autocannon

/datum/outfit/realspace_gunner
	name = "9mm gunner"
	w_uniform = /obj/item/clothing/under/colonist
	shoes = /obj/item/clothing/shoes/marine
	head = /obj/item/clothing/head/militia
	back = /obj/item/storage/backpack/marine/satchel
	r_hand = /obj/item/weapon/gun/smg/uzi
	backpack_contents = list(/obj/item/ammo_magazine/smg/uzi = 6)

/datum/outfit/realspace_gunner/rifle
	name = "7.62 gunner"
	r_hand = /obj/item/weapon/gun/rifle/mpi_km
	backpack_contents = list(/obj/item/ammo_magazine/rifle/mpi_km = 4)

/datum/outfit/realspace_gunner/heavy
	name = ".50 cal gunner"
	r_hand = /obj/item/weapon/gun/rifle/lmg_d/realspace_fifty
	backpack_contents = list(/obj/item/ammo_magazine/rifle/realspace_fifty = 4)

/datum/outfit/realspace_gunner/autocannon
	name = "autocannon gunner"
	r_hand = /obj/item/weapon/gun/minigun/vsd_autocannon
	backpack_contents = list(/obj/item/ammo_magazine/rifle/vsd_autocannon = 4)

/obj/item/weapon/gun/rifle/lmg_d/realspace_fifty
	name = "\improper .50 machine gun"
	desc = "A light machine gun rebuilt to fire 12.7mm rounds. It hits hard and slowly."
	caliber = CALIBER_12x7
	max_shells = 50
	fire_delay = 0.35 SECONDS
	default_ammo_type = /obj/item/ammo_magazine/rifle/realspace_fifty
	allowed_ammo_types = list(/obj/item/ammo_magazine/rifle/realspace_fifty)

/obj/item/ammo_magazine/rifle/realspace_fifty
	name = "\improper .50 drum magazine"
	desc = "A drum of 12.7mm rounds."
	caliber = CALIBER_12x7
	icon = 'icons/obj/items/ammo/machinegun.dmi'
	icon_state = "at32"
	default_ammo = /datum/ammo/bullet/realspace_fifty
	max_rounds = 50

/datum/ammo/bullet/realspace_fifty
	name = ".50 bullet"
	icon_state = "bullet_large"
	hud_state = "rifle_heavy"
	damage = 45
	penetration = 30
	sundering = 4
	accurate_range = 14
	max_range = 24
