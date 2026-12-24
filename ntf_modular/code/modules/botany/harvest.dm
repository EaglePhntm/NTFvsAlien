// What a plant with genes does to its fruit

/// The plant that something was picked from, or null
/obj/item/proc/get_plant_seed()
	return

/obj/item/reagent_containers/food/snacks/grown/get_plant_seed()
	return GLOB.seed_types[plantname]

/obj/item/grown/get_plant_seed()
	return GLOB.seed_types[plantname]

/// Food is eaten when it is used in hand, unless the plant does something else with that
/obj/item/reagent_containers/food/snacks/grown/attack_self(mob/user)
	if(SEND_SIGNAL(src, COMSIG_ITEM_ATTACK_SELF, user) & COMPONENT_PLANT_USED)
		return
	return ..()

/// Called for everything that is harvested, see /datum/seed/proc/harvest()
/datum/seed/proc/prepare_product(obj/item/product)
	if(istype(product, /obj/item/seeds))
		return
	if(!istype(product, /obj/item/grown) && !istype(product, /obj/item/reagent_containers/food/snacks/grown))
		// Things like cloth can't be put in a seed extractor, so there have to be some seeds between them
		if(prob(40))
			var/obj/item/seeds/packet = new(product.drop_location(), FALSE)
			packet.seed_type = name
			packet.update_seed()
		return
	if(!roundstart)
		fill_product(product)
	else if(get_gene_datum(/datum/plant_gene/trait/maxchem) || get_gene_datum(/datum/plant_gene/trait/juicing) || get_gene_datum(/datum/plant_gene/trait/brewing))
		fill_product(product)
	if(needs_soil(harvest_tray)) // Not a happy plant
		product.reagents?.remove_all(product.reagents.total_volume * rand(20, 50) * 0.01)
	if(!length(genes))
		return
	for(var/datum/plant_gene/trait/gene AS in genes)
		gene.on_new_plant(product, src)
	RegisterSignal(product, COMSIG_MOVABLE_IMPACT, PROC_REF(plant_impact))
	RegisterSignal(product, COMSIG_ATOM_EXAMINE, PROC_REF(plant_examined))
	RegisterSignal(product, COMSIG_ATOM_ATTACKBY, PROC_REF(plant_attackby))

/// Fruit starts out with what its kind normally has in it, this puts in what our plant has
/datum/seed/proc/fill_product(obj/item/product)
	var/datum/reagents/contents = product.reagents
	if(!contents)
		return
	var/datum/plant_gene/trait/maxchem/densified = get_gene_datum(/datum/plant_gene/trait/maxchem)
	var/multiplier = densified ? densified.rate : 1
	contents.clear_reagents()
	contents.maximum_volume = get_capacity() * multiplier
	for(var/chemical in chems)
		var/list/amounts = chems[chemical]
		var/amount = amounts[1]
		if(length(amounts) > 1 && amounts[2] && potency > 0)
			amount += round(potency / amounts[2])
		contents.add_reagent(chemical, max(1, amount) * multiplier, no_react = TRUE)

	var/obj/item/reagent_containers/food/snacks/grown/fruit = product
	if(!istype(fruit))
		var/obj/item/grown/other = product
		other.potency = potency
		return
	fruit.potency = potency
	var/converted
	if(get_gene_datum(/datum/plant_gene/trait/juicing))
		converted = fruit.juice_typepath()
	else if(get_gene_datum(/datum/plant_gene/trait/brewing))
		converted = fruit.ferment_typepath()
	if(converted)
		convert_nutrients(contents, converted)
	fruit.refresh_taste()
	fruit.bitesize = 1 + round(contents.total_volume / 2, 1)

/// Turns everything nutritious into half as much of something else
/proc/convert_nutrients(datum/reagents/contents, result)
	var/total = 0
	for(var/datum/reagent/nutrient AS in contents.reagent_list.Copy())
		if(!istype(nutrient, /datum/reagent/consumable/nutriment))
			continue
		total += nutrient.volume
		contents.remove_reagent(nutrient.type, nutrient.volume)
	if(total)
		contents.add_reagent(result, total * 0.5, no_react = TRUE)

/// What this turns into when it is left in a barrel
/obj/item/reagent_containers/food/snacks/grown/proc/ferment_typepath()
	var/static/list/results = zebra_typecacheof(list(
		/obj/item/food/grown/aloe = /datum/reagent/consumable/ethanol/tequila,
		/obj/item/food/grown/banana = /datum/reagent/consumable/ethanol/bananahonk,
		/obj/item/food/grown/banana/mime = /datum/reagent/consumable/ethanol/silencer,
		/obj/item/food/grown/butterbeans = /datum/reagent/consumable/yoghurt,
		/obj/item/food/grown/cahnroot = /datum/reagent/consumable/rootbeer,
		/obj/item/food/grown/coffee = /datum/reagent/consumable/ethanol/kahlua,
		/obj/item/food/grown/eggy = /datum/reagent/consumable/ethanol/eggnog,
		/obj/item/food/grown/herbs = /datum/reagent/consumable/ethanol/fernet,
		/obj/item/food/grown/korta_nut = /datum/reagent/consumable/ethanol/kortara,
		/obj/item/food/grown/korta_nut/sweet = /datum/reagent/consumable/ethanol/kortara,
		/obj/item/food/grown/lanternfruit = /datum/reagent/consumable/ethanol/wine_voltaic,
		/obj/item/food/grown/moonflower = /datum/reagent/consumable/ethanol/absinthe,
		/obj/item/food/grown/oat = /datum/reagent/consumable/ethanol/ale,
		/obj/item/food/grown/plum = /datum/reagent/consumable/ethanol/plumwine,
		/obj/item/food/grown/poppy = /datum/reagent/consumable/ethanol/vermouth,
		/obj/item/food/grown/potato = /datum/reagent/consumable/ethanol/vodka,
		/obj/item/food/grown/potato/sweet = /datum/reagent/consumable/ethanol/sbiten,
		/obj/item/food/grown/sugarcane = /datum/reagent/consumable/ethanol/rum,
		/obj/item/food/grown/tobacco = /datum/reagent/consumable/ethanol/creme_de_menthe,
		/obj/item/food/grown/vanillapod = /datum/reagent/consumable/vanilla,
		/obj/item/reagent_containers/food/snacks/grown/apple = /datum/reagent/consumable/ethanol/hcider,
		/obj/item/reagent_containers/food/snacks/grown/banana = /datum/reagent/consumable/ethanol/bananahonk,
		/obj/item/reagent_containers/food/snacks/grown/berries = /datum/reagent/consumable/ethanol/gin,
		/obj/item/reagent_containers/food/snacks/grown/bloodtomato = /datum/reagent/consumable/ethanol/bloody_mary,
		/obj/item/reagent_containers/food/snacks/grown/bluetomato = /datum/reagent/consumable/laughter,
		/obj/item/reagent_containers/food/snacks/grown/cocoapod = /datum/reagent/consumable/ethanol/creme_de_cacao,
		/obj/item/reagent_containers/food/snacks/grown/corn = /datum/reagent/consumable/ethanol/whiskey,
		/obj/item/reagent_containers/food/snacks/grown/grapes = /datum/reagent/consumable/ethanol/wine,
		/obj/item/reagent_containers/food/snacks/grown/greengrapes = /datum/reagent/consumable/ethanol/cognac,
		/obj/item/reagent_containers/food/snacks/grown/harebell = /datum/reagent/consumable/ethanol/vermouth,
		/obj/item/reagent_containers/food/snacks/grown/killertomato = /datum/reagent/consumable/ethanol/demonsblood,
		/obj/item/reagent_containers/food/snacks/grown/mushroom/plumphelmet = /datum/reagent/consumable/ethanol/manly_dorf,
		/obj/item/reagent_containers/food/snacks/grown/orange = /datum/reagent/consumable/ethanol/triple_sec,
		/obj/item/reagent_containers/food/snacks/grown/poppy = /datum/reagent/consumable/ethanol/vermouth,
		/obj/item/reagent_containers/food/snacks/grown/potato = /datum/reagent/consumable/ethanol/vodka,
		/obj/item/reagent_containers/food/snacks/grown/soybeans = /datum/reagent/consumable/soysauce,
		/obj/item/reagent_containers/food/snacks/grown/sugarcane = /datum/reagent/consumable/ethanol/rum,
		/obj/item/reagent_containers/food/snacks/grown/tomato = /datum/reagent/consumable/enzyme,
		/obj/item/reagent_containers/food/snacks/grown/wheat = /datum/reagent/consumable/ethanol/beer,
	))
	return results[type] || /datum/reagent/consumable/ethanol/fruit_wine

/datum/seed/proc/plant_examined(obj/item/plant, mob/user, list/examine_list)
	SIGNAL_HANDLER
	for(var/datum/plant_gene/trait/gene AS in genes)
		if(gene.shown_on_examine)
			examine_list += span_info(gene.description)

/datum/seed/proc/plant_attackby(obj/item/plant, obj/item/tool, mob/user)
	SIGNAL_HANDLER
	for(var/datum/plant_gene/trait/gene AS in genes)
		if(gene.on_attackby(plant, tool, user, src))
			return COMPONENT_NO_AFTERATTACK

/// Called by the slippery component
/datum/seed/proc/plant_slipped(obj/item/plant, mob/living/target)
	if(get_gene_datum(/datum/plant_gene/trait/squash))
		squash_plant(plant, target)
		return
	for(var/datum/plant_gene/trait/gene AS in genes)
		if(QDELETED(plant))
			return
		gene.on_slip(plant, target, src)

/datum/seed/proc/plant_impact(obj/item/plant, atom/target)
	SIGNAL_HANDLER
	if(get_gene_datum(/datum/plant_gene/trait/squash))
		squash_plant(plant, target)
		return
	for(var/datum/plant_gene/trait/gene AS in genes)
		if(QDELETED(plant))
			return
		gene.on_impact(plant, target, src)

/// Bursts open all over somebody
/datum/seed/proc/squash_plant(obj/item/plant, atom/target)
	for(var/datum/plant_gene/trait/gene AS in genes)
		gene.on_squash(plant, target, src)
	if(is_type_in_typecache(plant, GLOB.naturally_squashing_plants) && plant.throwing)
		return
	var/turf/splash_zone = get_turf(target)
	var/obj/effect/decal/cleanable/plant_smudge/smudge = new(splash_zone)
	smudge.name = "[plant.name] smudge"
	var/obj/item/reagent_containers/food/snacks/fruit = plant
	if(istype(fruit) && fruit.filling_color != "#FFFFFF")
		smudge.color = fruit.filling_color
	plant.visible_message(span_notice("[plant] is squashed."), span_notice("You hear a smack."))
	if(plant.reagents?.total_volume)
		plant.reagents.reaction(splash_zone)
		for(var/atom/thing AS in splash_zone)
			plant.reagents.reaction(thing)
	qdel(plant)

/obj/effect/decal/cleanable/plant_smudge
	name = "plant smudge"
	desc = "It's been squashed."
	gender = NEUTER
	density = FALSE
	anchored = TRUE
	layer = ABOVE_OPEN_TURF_LAYER
	icon = 'ntf_modular/icons/obj/botany.dmi'
	icon_state = "smashed_plant"
	color = "#82b900"

/obj/item/reagent_containers/food/snacks/grown/On_Consume(mob/consumer, mob/feeder)
	if(bitecount == 1)
		var/datum/seed/seed = get_plant_seed()
		for(var/datum/plant_gene/trait/gene AS in seed?.genes)
			gene.on_eaten(src, consumer, seed)
	return ..()
