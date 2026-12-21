// Adult targets for map content that was previously applied as a map-variable
// patch. Their base counterparts live in map_spawner_safe_patches.dm and keep
// the safe in-game names.

/obj/item/clothing/mask/cigarette/bica/flavored/aphrotoxin
	list_reagents = list(/datum/reagent/toxin/xeno_aphrotoxin = 10)

/obj/item/trash/snack_bowl/flower/aphrotoxin
	desc = "A basin usually filled with Aphrotoxin to soak and taint flowers in. Looks like it needs refilling, but that's not your job."

/obj/item/reagent_containers/food/snacks/grown/poppy/sinful/aphrotoxin
	desc = "Long-used as a symbol of rest, peace, and death. This one has been soaking in a bowl of Aphrotoxin"
	list_reagents = list(/datum/reagent/toxin/xeno_aphrotoxin = 10)

/obj/item/reagent_containers/cup/glass/bottle/wine/vintage/aphrotoxin
	desc = "A vintage bottle of wine containing trace amounts of Aphrotoxin due to the grapes being grown in a Hivelord-tended vineyard. Sip carefully, lest you succumb to the yearning of a bigger sip."
	list_reagents = list(/datum/reagent/consumable/ethanol/wine = 90, /datum/reagent/toxin/xeno_aphrotoxin = 10)

/obj/machinery/vending/weapon/crash/ehrmans_rack/aphrotoxin

/obj/machinery/vending/weapon/crash/ehrmans_rack/aphrotoxin/Initialize(mapload, ...)
	// The base rack stores its categories in a type-level list. Copy the
	// categories before the parent builds the inventory, then add the adult
	// product in the same slot as the original map patch without changing the
	// safe rack's stock.
	var/list/base_products = products
	products = list()
	for(var/category in base_products)
		var/list/category_products = base_products[category]
		products[category] = islist(category_products) ? category_products.Copy() : category_products
	var/list/old_grenades = products["Grenades"]
	if(islist(old_grenades))
		var/list/new_grenades = list()
		var/inserted = FALSE
		for(var/entry in old_grenades)
			if(!inserted && entry == /obj/item/explosive/grenade/flashbang/stun)
				new_grenades[/obj/item/explosive/grenade/smokebomb/aphrotoxin] = 15
				inserted = TRUE
			new_grenades[entry] = old_grenades[entry]
		if(!inserted)
			new_grenades[/obj/item/explosive/grenade/smokebomb/aphrotoxin] = 15
		products["Grenades"] = new_grenades
	return ..()

/obj/effect/decal/cleanable/blood/drip/human_fluid/nsfw
	desc = "Some small drips of cum."
