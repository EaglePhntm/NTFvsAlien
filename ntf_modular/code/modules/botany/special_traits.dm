// Traits that belong to one kind of plant. They can't be cut out, copied or passed on, and never show up by themselves.

// ---- Plants as weapons ----

/datum/plant_gene/trait/attack
	name = "On Attack Trait"
	description = "It is a very dangerous weapon."
	mutability_flags = NONE
	/// How much force every point of potency adds. 0 leaves the force as it is
	var/force_multiplier = 0
	/// Does it fall apart from hitting things?
	var/degrades_after_hit = FALSE
	var/degradation_noun = "leaves"

/datum/plant_gene/trait/attack/on_new_plant(obj/item/plant, datum/seed/seed)
	if(force_multiplier)
		plant.force = round(5 + seed.potency * force_multiplier, 1)
	RegisterSignal(plant, COMSIG_ITEM_ATTACK, PROC_REF(on_attack))

/datum/plant_gene/trait/attack/proc/on_attack(obj/item/plant, mob/living/target, mob/living/user)
	SIGNAL_HANDLER
	attack_effect(plant, target, user)
	if(!degrades_after_hit)
		return
	if(plant.force > 0)
		plant.force = max(plant.force - rand(1, round(plant.force / 3) + 1), 0)
		return
	to_chat(user, span_warning("All the [degradation_noun] have fallen off [plant] from violent whacking!"))
	QDEL_IN(plant, 1)

/// What happens to whoever is hit with it
/datum/plant_gene/trait/attack/proc/attack_effect(obj/item/plant, mob/living/target, mob/living/user)
	return

/datum/plant_gene/trait/attack/novaflower_attack
	name = "Heated Petals"
	description = "Hitting with it may cause things to combust."
	force_multiplier = 0.2
	degrades_after_hit = TRUE
	degradation_noun = "petals"
	shown_on_examine = TRUE

/datum/plant_gene/trait/attack/novaflower_attack/attack_effect(obj/item/plant, mob/living/target, mob/living/user)
	if(!isliving(target))
		return
	to_chat(target, span_danger("You are lit on fire from the intense heat of [plant]!"))
	var/datum/seed/seedy = GLOB.seed_types[plant]
	target.adjust_fire_stacks(max(round(seedy?.potency / 20), 1))
	INVOKE_ASYNC(target, TYPE_PROC_REF(/mob/living, IgniteMob))
	log_combat(user, target, "set on fire", plant)

/datum/plant_gene/trait/attack/sunflower_attack
	name = "Bright Petals"
	description = "Makes others feel the power on hit."

/datum/plant_gene/trait/attack/nettle_attack
	name = "Sharpened Leaves"
	force_multiplier = 0.2

/datum/plant_gene/trait/attack/nettle_attack/death
	name = "Aggressive Sharpened Leaves"
	force_multiplier = 0.4

// ---- Plants that hurt whoever picks them up ----

/datum/plant_gene/trait/backfire
	name = "Backfire Trait"
	description = "Be careful when holding it without protection."
	mutability_flags = NONE
	/// Only happens if the plant also has this trait
	var/needed_gene

/datum/plant_gene/trait/backfire/on_new_plant(obj/item/plant, datum/seed/seed)
	RegisterSignal(plant, COMSIG_ITEM_ATTEMPT_PICK_UP, PROC_REF(on_pickup))

/datum/plant_gene/trait/backfire/proc/on_pickup(obj/item/plant, mob/living/carbon/human/user)
	SIGNAL_HANDLER
	if(!ishuman(user) || user.gloves || isrobot(user))
		return
	var/datum/seed/seed = plant.get_plant_seed()
	if(!seed || (needed_gene && !seed.get_gene_datum(needed_gene)))
		return
	INVOKE_ASYNC(src, PROC_REF(backfire_effect), plant, user, seed)

/datum/plant_gene/trait/backfire/proc/backfire_effect(obj/item/plant, mob/living/carbon/human/user, datum/seed/seed)
	return

/datum/plant_gene/trait/backfire/proc/hurt_hand(mob/living/carbon/human/user, amount, damage_type)
	user.apply_damage(amount, damage_type, user.hand ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM, updating_health = TRUE)
	user.UpdateDamageIcon()

/datum/plant_gene/trait/backfire/rose_thorns
	name = "Rose Thorns"
	description = "The stem has a lot of thorns."
	shown_on_examine = TRUE

/datum/plant_gene/trait/backfire/rose_thorns/backfire_effect(obj/item/plant, mob/living/carbon/human/user, datum/seed/seed)
	if(!seed.get_gene_datum(/datum/plant_gene/trait/sticky) && prob(66))
		to_chat(user, span_danger("[plant]'s thorns nearly prick your hand. Best be careful."))
		return
	to_chat(user, span_danger("[plant]'s thorns prick your hand. Ouch."))
	hurt_hand(user, 2, BRUTE)

/datum/plant_gene/trait/backfire/novaflower_heat
	name = "Burning Stem"
	description = "The stem may burn your hand."
	shown_on_examine = TRUE

/datum/plant_gene/trait/backfire/novaflower_heat/backfire_effect(obj/item/plant, mob/living/carbon/human/user, datum/seed/seed)
	to_chat(user, span_danger("[plant] singes your bare hand!"))
	hurt_hand(user, max(plant.force, 1), BURN)

/// Our nettles always did this by themselves, see /obj/item/grown/nettle/pickup()
/datum/plant_gene/trait/backfire/nettle_burn
	name = "Stinging Stem"
	description = "The stem may sting your hand."

/datum/plant_gene/trait/backfire/nettle_burn/on_new_plant(obj/item/plant, datum/seed/seed)
	return

/datum/plant_gene/trait/backfire/nettle_burn/death
	name = "Aggressive Stinging Stem"

/datum/plant_gene/trait/backfire/chili_heat
	name = "Active Capsicum Glands"
	description = "It emits a strong heat when handled."
	shown_on_examine = TRUE
	needed_gene = /datum/plant_gene/trait/chem_heating

/datum/plant_gene/trait/backfire/chili_heat/backfire_effect(obj/item/plant, mob/living/carbon/human/user, datum/seed/seed)
	addtimer(CALLBACK(src, PROC_REF(heat_up), plant, user), 2 SECONDS)

/datum/plant_gene/trait/backfire/chili_heat/proc/heat_up(obj/item/plant, mob/living/carbon/human/user)
	if(QDELETED(plant) || QDELETED(user) || !user.is_holding(plant))
		return
	user.adjust_bodytemperature(15, 0, BODYTEMP_NORMAL + 40)
	if(prob(10))
		to_chat(user, span_warning("Your hand holding [plant] burns!"))
	addtimer(CALLBACK(src, PROC_REF(heat_up), plant, user), 2 SECONDS)

/datum/plant_gene/trait/backfire/bluespace
	name = "Bluespace Volatility"
	description = "You may be spaced out if you hold this unprotected."
	needed_gene = /datum/plant_gene/trait/squash

/datum/plant_gene/trait/backfire/bluespace/backfire_effect(obj/item/plant, mob/living/carbon/human/user, datum/seed/seed)
	if(prob(50))
		return
	addtimer(CALLBACK(src, PROC_REF(slip_away), plant, user, seed), 0.2 SECONDS)

/datum/plant_gene/trait/backfire/bluespace/proc/slip_away(obj/item/plant, mob/living/carbon/human/user, datum/seed/seed)
	if(QDELETED(plant) || !user.is_holding(plant))
		return
	to_chat(user, span_danger("[plant] slips out of your hand!"))
	user.dropItemToGround(plant)
	if(!QDELETED(plant))
		seed.squash_plant(plant, user)

// ---- Plants that wake up ----

/datum/plant_gene/trait/mob_transformation
	name = "Dormant Ferocity"
	description = "It comes to life when shaken in hand."
	trait_ids = ATTACK_SELF_ID
	mutability_flags = NONE
	/// May it wake up when you pick it up without gloves?
	var/dangerous = FALSE
	/// What it turns into
	var/killer_plant
	var/health_multiplier = 1
	var/damage_multiplier = 1

/datum/plant_gene/trait/mob_transformation/on_new_plant(obj/item/plant, datum/seed/seed)
	RegisterSignal(plant, COMSIG_ITEM_ATTACK_SELF, PROC_REF(shaken))
	if(dangerous)
		RegisterSignal(plant, COMSIG_ITEM_ATTEMPT_PICK_UP, PROC_REF(early_awakening))

/datum/plant_gene/trait/mob_transformation/proc/shaken(obj/item/plant, mob/user)
	SIGNAL_HANDLER
	if(TIMER_COOLDOWN_RUNNING(plant, "awakening"))
		return COMPONENT_PLANT_USED
	to_chat(user, span_notice("You begin to awaken [plant]..."))
	begin_awakening(plant, 3 SECONDS)
	log_game("[key_name(user)] woke up [plant] at [AREACOORD(user)].")
	return COMPONENT_PLANT_USED

/datum/plant_gene/trait/mob_transformation/proc/early_awakening(obj/item/plant, mob/living/carbon/human/user)
	SIGNAL_HANDLER
	if(!ishuman(user) || user.gloves || TIMER_COOLDOWN_RUNNING(plant, "awakening") || !prob(25))
		return
	plant.visible_message(span_danger("[plant] begins to growl and shake!"))
	begin_awakening(plant, 1 SECONDS)

/datum/plant_gene/trait/mob_transformation/proc/begin_awakening(obj/item/plant, delay)
	TIMER_COOLDOWN_START(plant, "awakening", delay + 1 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(awaken), plant), delay)

/datum/plant_gene/trait/mob_transformation/proc/awaken(obj/item/plant)
	if(QDELETED(plant))
		return
	var/turf/spot = get_turf(plant)
	var/datum/seed/seed = plant.get_plant_seed()
	if(!spot || !seed)
		return
	var/mob/living/simple_animal/hostile/monster = new killer_plant(spot)
	monster.maxHealth += round(min(seed.endurance, MAX_PLANT_ENDURANCE) * health_multiplier)
	monster.health = monster.maxHealth
	monster.melee_damage += round(min(seed.potency, MAX_PLANT_POTENCY) * damage_multiplier)
	monster.visible_message(span_danger("[plant] growls as it suddenly awakens!"))
	qdel(plant)

/datum/plant_gene/trait/mob_transformation/tomato
	dangerous = TRUE
	killer_plant = /mob/living/simple_animal/hostile/killertomato
	health_multiplier = 0.33
	damage_multiplier = 0.1

/datum/plant_gene/trait/mob_transformation/shroom
	killer_plant = /mob/living/simple_animal/hostile/retaliate/mushroom
	health_multiplier = 0.25
	damage_multiplier = 0.05

// ---- Explosive plants ----

/datum/plant_gene/trait/bomb_plant
	name = "Explosive Contents"
	description = "Don't shake it, the contents may explode."
	trait_ids = ATTACK_SELF_ID
	mutability_flags = NONE

/datum/plant_gene/trait/bomb_plant/on_new_plant(obj/item/plant, datum/seed/seed)
	RegisterSignal(plant, COMSIG_ITEM_ATTACK_SELF, PROC_REF(prime))
	RegisterSignal(plant, COMSIG_ATOM_EX_ACT, PROC_REF(hit_by_explosion))

/// Another explosion destroys it, so that a pile of them doesn't become one big bomb
/datum/plant_gene/trait/bomb_plant/proc/hit_by_explosion(obj/item/plant)
	SIGNAL_HANDLER
	QDEL_IN(plant, 1)

/datum/plant_gene/trait/bomb_plant/proc/prime(obj/item/plant, mob/living/user)
	SIGNAL_HANDLER
	if(TIMER_COOLDOWN_RUNNING(plant, "primed"))
		return COMPONENT_PLANT_USED
	TIMER_COOLDOWN_START(plant, "primed", 1 MINUTES)
	var/obj/item/food/grown/fruit = plant
	if(istype(fruit) && fruit.alt_icon)
		fruit.icon_state = fruit.alt_icon
	else
		plant.color = "#ff0000"
	playsound(plant, 'sound/weapons/armbomb.ogg', 40, TRUE)
	user.visible_message(span_warning("[user] plucks the stem from [plant]!"), span_userdanger("You pluck the stem from [plant], which begins to hiss loudly!"))
	log_bomber(user, "primed", plant, message_admins = TRUE)
	addtimer(CALLBACK(src, PROC_REF(detonate), plant), rand(3 SECONDS, 5 SECONDS))
	return COMPONENT_PLANT_USED

/datum/plant_gene/trait/bomb_plant/proc/detonate(obj/item/plant)
	if(QDELETED(plant))
		return
	var/turf/epicenter = get_turf(plant)
	var/powder = plant.reagents?.get_reagent_amount(/datum/reagent/gunpowder)
	qdel(plant)
	if(!powder)
		epicenter?.visible_message(span_notice("The fuse fizzles out."))
		return
	explosion(epicenter, light_impact_range = clamp(round(sqrt(powder * 0.5), 1), 1, 5), explosion_cause = "cherry bomb")

/datum/plant_gene/trait/bomb_plant/potency_based
	name = "Explosive Nature"

/datum/plant_gene/trait/bomb_plant/potency_based/detonate(obj/item/plant)
	if(QDELETED(plant))
		return
	var/turf/epicenter = get_turf(plant)
	var/datum/seed/seedy = GLOB.seed_types[plant]
	var/reach = clamp(round(seedy?.potency / 20), 1, 5)
	qdel(plant)
	explosion(epicenter, light_impact_range = 2, flame_range = reach, explosion_cause = "combustible lemon")

// ---- The rest ----

/datum/plant_gene/trait/one_bite
	name = "Large Bites"
	description = "You can't hold off from eating this in one bite!"
	shown_on_examine = TRUE

/datum/plant_gene/trait/one_bite/on_new_plant(obj/item/plant, datum/seed/seed)
	var/obj/item/reagent_containers/food/snacks/fruit = plant
	if(istype(fruit))
		fruit.bitesize = 100

/// Holds more than other plants, see /datum/seed/proc/get_capacity()
/datum/plant_gene/trait/modified_volume
	name = "Deep Vesicles"
	description = "It has extra reagent volume."
	mutability_flags = NONE
	var/new_capacity = 100

/datum/plant_gene/trait/modified_volume/on_new_plant(obj/item/plant, datum/seed/seed)
	if(plant.reagents)
		plant.reagents.maximum_volume = max(plant.reagents.maximum_volume, new_capacity)

/datum/plant_gene/trait/modified_volume/omega_weed
	name = "Dank Vesicles"
	description = "It can hold up to 420 units of reagents."
	new_capacity = 420

/datum/plant_gene/trait/modified_volume/cherry_bomb
	name = "Powder-Filled Bulbs"
	description = "It can hold up to 125 units of reagents."
	new_capacity = 125

/// How much its fruit can hold
/datum/seed/proc/get_capacity()
	var/datum/plant_gene/trait/modified_volume/vesicles = get_gene_datum(/datum/plant_gene/trait/modified_volume)
	return max(vesicles?.new_capacity, PLANT_REAGENT_VOLUME)

/datum/plant_gene/trait/gas_production
	name = "Miasma Gas Production"
	description = "This plant stinks when grown."
	mutability_flags = NONE

/datum/plant_gene/trait/gas_production/on_grow(obj/machinery/hydroponics/tray, datum/seed/seed)
	if(tray.age < seed.maturation)
		return
	for(var/mob/living/carbon/human/victim in view(clamp(round(seed.potency / 15), 1, 5), tray))
		if(victim.stat || (victim.wear_mask?.inventory_flags & (BLOCKGASEFFECT|COVERMOUTH)) || isrobot(victim) || issynth(victim))
			continue
		to_chat(victim, span_warning("[pick("Something smells of rotting meat.", "The stench of [seed.display_name] turns your stomach.", "It smells like something died in here.")]"))
		if(prob(20))
			victim.emote("cough")

/datum/plant_gene/trait/complex_harvest
	name = "Complex Harvest"
	description = "Halves the maximum yield of the plant, and prevents it from benefiting from pollination's yield bonus."
	halves_yield = TRUE
	mutability_flags = NONE

/datum/plant_gene/trait/opium_production
	name = "Sap Buds"
	description = "A knife gets sap out of the buds, while the plant is almost ripe or not long after."
	mutability_flags = NONE

/datum/plant_gene/trait/preserved
	name = "Natural Insecticide"
	description = "It does not attract ants or decompose."

/datum/plant_gene/trait/preserved/on_new_plant(obj/item/plant, datum/seed/seed)
	var/obj/item/reagent_containers/food/snacks/fruit = plant
	if(istype(fruit))
		fruit.preserved_food = TRUE

/datum/plant_gene/trait/semiaquatic
	name = "Semiaquatic"
	description = "It thrives in the ground. In a tray it attracts more weeds."

/datum/plant_gene/trait/soil_lover
	name = "Soil Lover"
	description = "It needs the firm embrace of soil to develop properly, and gives fewer and smaller crops when grown in a tray."

/// Holymelons protect against magic, of which there is none here. What's left is a glow of confidence
/datum/plant_gene/trait/anti_magic
	name = "Anti-Magic Vacuoles"
	description = "You can hide behind it from a fireball!"
	mutability_flags = NONE

/datum/plant_gene/trait/plant_type/alien_properties
	name = "?????"
	description = "Nobody knows what this is."

/datum/plant_gene/trait/invasive/galaxythistle
	mutability_flags = NONE

/datum/plant_gene/trait/carnivory/jupitercup
	mutability_flags = NONE

// ---- Chemicals that some plants pass on by grafting ----

/datum/plant_gene/reagent/preset
	mutability_flags = NONE
	/// Potency needed for every unit
	var/rate = 25

/datum/plant_gene/reagent/preset/New()
	. = ..()
	set_reagent(reagent_type, list(1, rate))

/datum/plant_gene/reagent/preset/polypyr
	reagent_type = /datum/reagent/medicine/polypyr
	rate = 7

/datum/plant_gene/reagent/preset/liquidelectricity
	reagent_type = /datum/reagent/consumable/liquidelectricity
	rate = 10

/datum/plant_gene/reagent/preset/carbon
	reagent_type = /datum/reagent/carbon
	rate = 10
