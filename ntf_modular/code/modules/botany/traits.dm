/// Tomatoes and such already burst by themselves, these don't need our help
GLOBAL_LIST_INIT(naturally_squashing_plants, typecacheof(list(
	/obj/item/reagent_containers/food/snacks/grown/tomato,
	/obj/item/reagent_containers/food/snacks/grown/bloodtomato,
	/obj/item/reagent_containers/food/snacks/grown/bluetomato,
	/obj/item/reagent_containers/food/snacks/grown/bluespacetomato,
)))

/datum/plant_gene/trait/squash
	name = "Liquid Contents"
	description = "It bursts open when it hits something, splashing what is in it."
	trait_ids = THROW_IMPACT_ID|REAGENT_TRANSFER_ID

/datum/plant_gene/trait/slip
	name = "Slippery Skin"
	description = "Watch your step around this."
	/// Stun time for every point of potency
	rate = 0.5

/datum/plant_gene/trait/slip/on_new_plant(obj/item/plant, datum/seed/seed)
	var/obj/item/reagent_containers/food/snacks/fruit = plant
	if(istype(fruit) && fruit.trash == /obj/item/bananapeel) // Here it's the peel that you slip on
		return
	if(seed.roundstart && plant.GetComponent(/datum/component/slippery))
		return
	var/stun_time = clamp(seed.potency * rate, 0.5 SECONDS, 4 SECONDS)
	plant.AddComponent(/datum/component/slippery, stun_time, stun_time * 0.5, CALLBACK(seed, TYPE_PROC_REF(/datum/seed, plant_slipped), plant))

/datum/plant_gene/trait/cell_charge
	name = "Electrical Activity"
	description = "It can shock whoever touches it the wrong way, and recharges the batteries you carry when eaten."
	rate = 0.2

/datum/plant_gene/trait/cell_charge/on_slip(obj/item/plant, mob/living/target, datum/seed/seed)
	zap(plant, target, seed)

/datum/plant_gene/trait/cell_charge/on_squash(obj/item/plant, atom/target, datum/seed/seed)
	zap(plant, target, seed)

/datum/plant_gene/trait/cell_charge/proc/zap(obj/item/plant, mob/living/target, datum/seed/seed)
	var/power = min(seed.potency, MAX_PLANT_POTENCY) * rate
	if(isliving(target) && prob(power))
		target.electrocute_act(round(power), plant)

/datum/plant_gene/trait/cell_charge/on_eaten(obj/item/plant, mob/living/eater, datum/seed/seed)
	to_chat(eater, span_notice("You feel energized as you bite into [plant]."))
	var/recharged = FALSE
	for(var/obj/item/cell/battery in eater.GetAllContents())
		if(istype(battery, /obj/item/cell/lasgun)) // This is lunch, not ammunition
			continue
		var/new_charge = min(seed.potency / MAX_PLANT_POTENCY, 1) * battery.maxcharge
		if(battery.charge >= new_charge)
			continue
		battery.charge = new_charge
		battery.update_appearance()
		recharged = TRUE
	if(recharged)
		to_chat(eater, span_notice("Your batteries are recharged!"))

/datum/plant_gene/trait/glow
	name = "Bioluminescence"
	description = "It emits a soft glow."
	trait_ids = GLOW_ID
	shown_on_examine = TRUE
	rate = 0.03
	var/glow_color = "#c3e381"

/datum/plant_gene/trait/glow/on_added(datum/seed/seed)
	seed.biolum = TRUE
	if(type != /datum/plant_gene/trait/glow || !seed.biolum_colour)
		seed.biolum_colour = glow_color

/datum/plant_gene/trait/glow/on_removed(datum/seed/seed)
	seed.biolum = FALSE
	seed.biolum_colour = null

/datum/plant_gene/trait/glow/proc/get_power(datum/seed/seed)
	return max(seed.potency * (rate + 0.01), 0.1)

/datum/plant_gene/trait/glow/on_new_plant(obj/item/plant, datum/seed/seed)
	plant.set_light(1.4 + seed.potency * rate, get_power(seed), seed.biolum_colour || glow_color)

/datum/plant_gene/trait/glow/white
	name = "White Bioluminescence"
	glow_color = "#ffffff"

/datum/plant_gene/trait/glow/red
	name = "Red Bioluminescence"
	glow_color = "#ff3333"

/datum/plant_gene/trait/glow/yellow
	name = "Yellow Bioluminescence"
	glow_color = "#ffff66"

/datum/plant_gene/trait/glow/green
	name = "Green Bioluminescence"
	glow_color = "#99ff99"

/datum/plant_gene/trait/glow/blue
	name = "Blue Bioluminescence"
	glow_color = "#6699ff"

/datum/plant_gene/trait/glow/purple
	name = "Purple Bioluminescence"
	glow_color = "#d966ff"

/datum/plant_gene/trait/glow/pink
	name = "Pink Bioluminescence"
	glow_color = "#ffb3da"

/datum/plant_gene/trait/glow/shadow
	name = "Shadow Emission"
	description = "It absorbs light around it."
	rate = 0.04
	glow_color = "#aad84b"

/datum/plant_gene/trait/glow/shadow/get_power(datum/seed/seed)
	return -max(seed.potency * rate * 0.2, 0.2)

/datum/plant_gene/trait/teleport
	name = "Bluespace Activity"
	description = "It teleports whoever slips on it or gets hit by it."
	rate = 0.1

/datum/plant_gene/trait/teleport/on_slip(obj/item/plant, mob/living/target, datum/seed/seed)
	to_chat(target, span_warning("You slip through spacetime!"))
	teleport(target, seed)
	if(prob(50))
		teleport(plant, seed)
	else
		new /obj/effect/decal/cleanable/molten_item(get_turf(plant))
		qdel(plant)

/datum/plant_gene/trait/teleport/on_squash(obj/item/plant, atom/target, datum/seed/seed)
	if(!isliving(target) || (plant.throwing && istype(plant, /obj/item/reagent_containers/food/snacks/grown/bluespacetomato))) // Those do that by themselves when thrown
		return
	teleport(target, seed)

/// Moves somebody to a random free spot nearby
/datum/plant_gene/trait/teleport/proc/teleport(atom/movable/target, datum/seed/seed)
	var/turf/origin = get_turf(target)
	var/list/destinations = list()
	for(var/turf/open/spot in RANGE_TURFS(clamp(round(seed.potency * rate), 1, 10), origin))
		if(spot == origin || isspaceturf(spot) || is_blocked_turf(spot))
			continue
		destinations += spot
	if(!length(destinations))
		return
	var/datum/effect_system/spark_spread/sparks = new
	sparks.set_up(3, TRUE, origin)
	sparks.start()
	target.forceMove(pick(destinations))

/datum/plant_gene/trait/maxchem
	name = "Densified Chemicals"
	description = "It holds twice as much, but the plant bears at most half as many fruits."
	halves_yield = TRUE
	rate = 2

/datum/plant_gene/trait/repeated_harvest
	name = "Perennial Growth"
	description = "It may be harvested multiple times from the same plant."

/datum/plant_gene/trait/repeated_harvest/on_added(datum/seed/seed)
	seed.harvest_repeat = TRUE

/datum/plant_gene/trait/repeated_harvest/on_removed(datum/seed/seed)
	seed.harvest_repeat = FALSE

/datum/plant_gene/trait/battery
	name = "Capacitive Cell Production"
	description = "It can work like a power cell when wired properly."

/datum/plant_gene/trait/battery/on_attackby(obj/item/plant, obj/item/tool, mob/user, datum/seed/seed)
	if(!iscablecoil(tool) || istype(plant, /obj/item/reagent_containers/food/snacks/grown/potato)) // Potatoes know how to do this
		return
	. = TRUE
	var/obj/item/stack/cable_coil/cable = tool
	if(!cable.use(5))
		to_chat(user, span_warning("You need five lengths of cable to make a [plant.name] battery!"))
		return
	to_chat(user, span_notice("You add some cable to [plant] and slide it inside the battery encasing."))
	var/obj/item/cell/potato/battery = new(user.loc)
	battery.icon = plant.icon
	battery.icon_state = plant.icon_state
	battery.name = "[plant.name] battery"
	battery.desc = "A rechargeable plant based power cell."
	battery.maxcharge = seed.potency * 10
	var/datum/plant_gene/trait/cell_charge/electricity = seed.get_gene_datum(/datum/plant_gene/trait/cell_charge)
	if(electricity) // The secret of potato supercells!
		battery.maxcharge *= electricity.rate * 100
	battery.charge = battery.maxcharge
	qdel(plant)

/datum/plant_gene/trait/stinging
	name = "Hypodermic Prickles"
	description = "It stings, passing some of its chemicals in the process."
	trait_ids = REAGENT_TRANSFER_ID
	shown_on_examine = TRUE
	rate = 0.2

/datum/plant_gene/trait/stinging/on_slip(obj/item/plant, mob/living/target, datum/seed/seed)
	sting(plant, target, seed)

/datum/plant_gene/trait/stinging/on_impact(obj/item/plant, atom/target, datum/seed/seed)
	sting(plant, target, seed)

/datum/plant_gene/trait/stinging/proc/sting(obj/item/plant, mob/living/target, datum/seed/seed)
	if(!isliving(target) || !target.reagents || !plant.reagents?.total_volume)
		return
	var/injected = clamp(seed.potency * rate, 1, 20)
	log_combat(usr, target, "pricked", plant, "(REAGENTS: [plant.reagents.log_list()])")
	plant.reagents.trans_to(target, injected)
	to_chat(target, span_danger("You are pricked by [plant]!"))

/datum/plant_gene/trait/smoke
	name = "Gaseous Decomposition"
	description = "When it bursts open its contents turn into smoke. Needs liquid contents."

/datum/plant_gene/trait/smoke/on_squash(obj/item/plant, atom/target, datum/seed/seed)
	if(!plant.reagents?.total_volume)
		return
	var/datum/effect_system/smoke_spread/chem/smoke = new
	smoke.set_up(plant.reagents, max(round(sqrt(seed.potency * 0.1)), 1), get_turf(target))
	smoke.start()
	plant.reagents.clear_reagents()

/datum/plant_gene/trait/fire_resistance
	name = "Fire Resistance"
	description = "The plant, its seeds and its fruit don't burn."

/datum/plant_gene/trait/fire_resistance/on_new_plant(obj/item/plant, datum/seed/seed)
	plant.soft_armor = getArmor(fire = 100, acid = 100)

/datum/plant_gene/trait/invasive
	name = "Invasive Spreading"
	description = "It spreads to the trays around it, taking over what grows there."

/datum/plant_gene/trait/invasive/on_grow(obj/machinery/hydroponics/tray, datum/seed/seed)
	if(!prob(5 * max(11 - seed.production, 1)))
		return
	for(var/obj/machinery/hydroponics/target in orange(1, tray))
		if(!prob(15) || !tray.Adjacent(target) || target.seed?.seed_name == seed.seed_name)
			continue
		if(target.seed)
			target.visible_message(span_warning("[target.seed.display_name] is overtaken by [seed.display_name]!"))
		else
			target.visible_message(span_warning("[seed.display_name] spreads to [target]!"))
		seed.register_line()
		target.plant_seed(seed)
		target.weedlevel = 0
		target.pestlevel = 0

/datum/plant_gene/trait/brewing
	name = "Auto-Distilling Composition"
	description = "Its nutrients ferment into alcohol."
	trait_ids = CONTENTS_CHANGE_ID

/datum/plant_gene/trait/juicing
	name = "Auto-Juicing Composition"
	description = "Its nutrients turn into juice."
	trait_ids = CONTENTS_CHANGE_ID

/datum/plant_gene/trait/plant_laughter
	name = "Hallucinatory Feedback"
	description = "Finds it very funny when people slip on it."

/datum/plant_gene/trait/plant_laughter/on_slip(obj/item/plant, mob/living/target, datum/seed/seed)
	plant.audible_message(span_notice("[plant] lets out a burst of laughter."))
	playsound(plant, pick(
		'ntf_modular/sound/items/sitcom_laugh/SitcomLaugh1.ogg',
		'ntf_modular/sound/items/sitcom_laugh/SitcomLaugh2.ogg',
		'ntf_modular/sound/items/sitcom_laugh/SitcomLaugh3.ogg',
	), 60, FALSE)

/datum/plant_gene/trait/eyes
	name = "Oculary Mimicry"
	description = "It watches after you."
	shown_on_examine = TRUE

/datum/plant_gene/trait/eyes/on_new_plant(obj/item/plant, datum/seed/seed)
	plant.add_overlay(mutable_appearance('ntf_modular/icons/obj/service/hydroponics/harvest.dmi', "eyes", appearance_flags = RESET_COLOR|KEEP_APART))

/datum/plant_gene/trait/sticky
	name = "Prickly Adhesion"
	description = "It sticks to people when thrown, also passing chemicals if it has prickles."
	trait_ids = THROW_IMPACT_ID
	shown_on_examine = TRUE

/datum/plant_gene/trait/sticky/on_new_plant(obj/item/plant, datum/seed/seed)
	plant.throwforce = seed.potency / 20
	if(!seed.get_gene_datum(/datum/plant_gene/trait/stinging)) // Without prickles it's only annoying
		plant.embedding = getEmbeddingBehavior(embed_limb_damage = 0, embed_body_damage = 0, embedded_unsafe_removal_dmg_multiplier = 0, embedded_fall_dmg_multiplier = 0)

/datum/plant_gene/trait/sticky/on_impact(obj/item/plant, atom/target, datum/seed/seed)
	if(ishuman(target) && !plant.embedded_into)
		plant.embed_into(target)

/datum/plant_gene/trait/chem_heating
	name = "Exothermic Activity"
	description = "It burns its nutrients to heat up everything else in it, halving the yield."
	trait_ids = TEMP_CHANGE_ID
	halves_yield = TRUE
	/// Degrees per unit of nutriment
	rate = 25

/datum/plant_gene/trait/chem_heating/on_new_plant(obj/item/plant, datum/seed/seed)
	var/fuel = plant.reagents?.get_reagent_amount(/datum/reagent/consumable/nutriment)
	if(!fuel)
		return
	plant.reagents.remove_reagent(/datum/reagent/consumable/nutriment, fuel)
	plant.reagents.chem_temp = clamp(plant.reagents.chem_temp + fuel * rate, 3, 1000)
	plant.reagents.handle_reactions()

/datum/plant_gene/trait/chem_heating/cooling
	name = "Endothermic Activity"
	description = "It uses its nutrients to cool down everything else in it, halving the yield."
	rate = -5

/datum/plant_gene/trait/never_mutate
	name = "Prosophobic Inclination"
	description = "It never turns into another plant by itself."

/datum/plant_gene/trait/stable_stats
	name = "Symbiotic Resilience"
	description = "Being unstable does not affect its stats."

/datum/plant_gene/trait/tox_resistance
	name = "Toxin Resistance"
	description = "It is immune to toxins in its water."

/datum/plant_gene/trait/tox_resistance/on_added(datum/seed/seed)
	seed.toxins_tolerance = 100

/datum/plant_gene/trait/tox_resistance/on_removed(datum/seed/seed)
	seed.toxins_tolerance = initial(seed.toxins_tolerance)

/datum/plant_gene/trait/carnivory
	name = "Obligate Carnivory"
	description = "It feeds on the pests in its tray."

/datum/plant_gene/trait/carnivory/on_added(datum/seed/seed)
	seed.carnivorous = max(seed.carnivorous, 1)

/datum/plant_gene/trait/carnivory/on_removed(datum/seed/seed)
	seed.carnivorous = 0

/// What kind of plant it is. Can be passed on by grafting, but never removed
/datum/plant_gene/trait/plant_type
	trait_ids = PLANT_TYPE_ID
	mutability_flags = NONE

/datum/plant_gene/trait/plant_type/weed_hardy
	name = "Weed Adaptation"
	description = "It is a weed that needs no nutrients and doesn't suffer from other weeds."

/datum/plant_gene/trait/plant_type/weed_hardy/on_added(datum/seed/seed)
	seed.requires_nutrients = FALSE
	seed.weed_tolerance = 11

/datum/plant_gene/trait/plant_type/fungal_metabolism
	name = "Fungal Vitality"
	description = "It is a mushroom that needs no water."

/datum/plant_gene/trait/plant_type/fungal_metabolism/on_added(datum/seed/seed)
	seed.requires_water = FALSE

/datum/plant_gene/trait/plant_type/toxin_adaptation
	name = "Toxin Adaptation"
	description = "It is a toxic plant that thrives in poisonous environments."

/datum/plant_gene/trait/plant_type/toxin_adaptation/on_added(datum/seed/seed)
	seed.toxins_tolerance = 100

/datum/plant_gene/trait/plant_type/toxin_adaptation/on_grow(obj/machinery/hydroponics/tray, datum/seed/seed)
	if(tray.toxins > 0)
		tray.health += rand(1, 3)
