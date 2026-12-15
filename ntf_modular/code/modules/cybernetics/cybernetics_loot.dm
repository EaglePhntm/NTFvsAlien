/*
 * Cybernetics as loot: excavation sites can turn up a cache of them, and the random organ spawner
 * mappers use in medical areas sometimes leaves one.
 */

/// Excavation reward: one or two cybernetic implanters.
/datum/excavation_rewards/cybernetics
	rewards_min = 1
	rewards_max = 2
	map_icon = "excav_money"

/datum/excavation_rewards/cybernetics/New()
	rewards = subtypesof(/obj/item/implanter/cybernetic)

/obj/effect/landmark/excavation_site_spawner/Initialize(mapload)
	rewards_datums |= /datum/excavation_rewards/cybernetics
	return ..()

/// One random cybernetic implanter. For mappers, and used by the organ spawner below.
/obj/effect/spawner/random/medical/cybernetic
	name = "Random cybernetic implanter spawner"
	icon_state = "random_organ"
	loot = list()
	loot_subtype_path = /obj/item/implanter/cybernetic

/// The organ spawner leaves a cybernetic implanter now and then (one entry among its props).
/obj/effect/spawner/random/medical/organ/Initialize(mapload)
	loot |= /obj/effect/spawner/random/medical/cybernetic
	return ..()
