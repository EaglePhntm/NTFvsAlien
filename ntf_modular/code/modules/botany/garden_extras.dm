// Smaller garden things of tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27

// ---- Portable seed extractor ----

/obj/item/storage/bag/plants/portaseeder
	name = "portable seed extractor"
	desc = "For the enterprising botanist on the go. Less efficient than the stationary model, it creates one seed per plant."
	icon = 'ntf_modular/icons/obj/service/hydroponics/garden_tools.dmi'
	icon_state = "portaseeder"

/obj/item/storage/bag/plants/portaseeder/examine(mob/user)
	. = ..()
	. += span_notice("Ctrl-click to activate seed extraction.")

/obj/item/storage/bag/plants/portaseeder/CtrlClick(mob/user)
	if(!isliving(user) || user.incapacitated() || !user.Adjacent(src))
		return ..()
	var/made = 0
	for(var/obj/item/plant in contents)
		var/datum/seed/line = plant.get_plant_seed()
		if(!line || istype(plant, /obj/item/seeds) || istype(plant, /obj/item/graft))
			continue
		var/obj/item/seeds/new_seeds = new(src, FALSE)
		new_seeds.seed_type = line.name
		new_seeds.update_seed()
		storage_datum.remove_from_storage(plant, null, user)
		qdel(plant)
		made++
	balloon_alert(user, made ? "made [made] pack\s of seeds" : "no plants with seeds!")
	if(made)
		playsound(src, 'sound/machines/blender.ogg', 15, TRUE)

// ---- Rake and wooden hatchet ----

/obj/item/tool/minihoe/rake
	name = "rake"
	desc = "It's used for removing weeds or scratching your back. Don't leave it lying around."
	icon = 'ntf_modular/icons/obj/service/hydroponics/garden_tools.dmi'
	icon_state = "rake"
	w_class = WEIGHT_CLASS_NORMAL
	atom_flags = NONE
	attack_verb = list("slashes", "slices", "bashes", "claws")

/obj/item/tool/minihoe/rake/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_entered))
	AddElement(/datum/element/connect_loc, connections)

/// Nobody here is born clumsy like the clowns of tgstation, but anybody can be in a hurry
/obj/item/tool/minihoe/rake/proc/on_entered(datum/source, atom/movable/crosser)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/victim = crosser
	if(!istype(victim) || victim.lying_angle || victim.throwing || victim.m_intent == MOVE_INTENT_WALK || !prob(20))
		return
	victim.Stun(1 SECONDS)
	playsound(src, 'sound/weapons/punch4.ogg', 50, TRUE)
	victim.visible_message(span_warning("[victim] steps on [src] causing the handle to hit [victim.p_them()] right in the face!"), \
		span_userdanger("You step on [src] causing the handle to hit you right in the face!"))

/obj/item/tool/hatchet/wooden
	name = "wooden hatchet"
	desc = "A crude axe blade upon a short wooden handle."
	icon = 'ntf_modular/icons/obj/service/hydroponics/garden_tools.dmi'
	icon_state = "woodhatchet"
	worn_icon_state = "hatchet"
	atom_flags = NONE
	force = 25
	throwforce = 15

/datum/crafting_recipe/rake
	name = "Rake"
	result = /obj/item/tool/minihoe/rake
	reqs = list(/obj/item/stack/sheet/wood = 5)
	time = 1 SECONDS
	category = CAT_TOOLS
	skill_req = 0

/datum/crafting_recipe/wooden_hatchet
	name = "Wooden Hatchet"
	result = /obj/item/tool/hatchet/wooden
	reqs = list(/obj/item/stack/sheet/wood = 1, /obj/item/stack/rods = 1)
	time = 2 SECONDS
	category = CAT_TOOLS
	skill_req = 0

// ---- Hay ----

/obj/item/stack/tile/hay
	name = "hay tile"
	singular_name = "hay floor tile"
	desc = "Man, I'm so hungry I could eat a-"
	icon = 'ntf_modular/icons/obj/service/hydroponics/garden_tools.dmi'
	icon_state = "tile_hay"
	turf_type = /turf/open/floor/hay

/turf/open/floor/hay
	name = "hay"
	desc = "HOW hungry?"
	icon = 'ntf_modular/icons/turf/hay.dmi'
	icon_state = "hay"
	floor_tile = /obj/item/stack/tile/hay
	shoefootstep = FOOTSTEP_GRASS
	barefootstep = FOOTSTEP_GRASS
	mediumxenofootstep = FOOTSTEP_GRASS

/// Grass tiles become hay on a drying rack, a whole stack at a time
/obj/machinery/drying_rack/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM || !istype(I, /obj/item/stack/tile/grass))
		return ..()
	if(length(drying) >= max_items)
		balloon_alert(user, "full!")
		return TRUE
	if(user.transferItemToLoc(I, src))
		hang(I)
		balloon_alert(user, "hung up")
	return TRUE

// ---- Peels and cobs ----

/obj/item/bananapeel/mimanapeel
	name = "mimana peel"
	desc = "A mimana peel."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "mimana_peel"

/obj/item/food/grown/banana/mime
	trash = /obj/item/bananapeel/mimanapeel

/obj/item/corncob/pepper
	name = "pepper corn cob"
	desc = "A reminder of genetic abominations gone by."

/obj/item/food/grown/peppercorn
	trash = /obj/item/corncob/pepper

/obj/item/food/grown/banana/bunch
	name = "banana bunch"
	desc = "An exquisite bunch of bananas. The almost otherwordly plumpness steers the mind any discerning entertainer towards the divine."
	icon_state = "banana_bunch"
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/banana = 10)

/datum/crafting_recipe/food/banana_bunch
	name = "Banana bunch"
	reqs = list(/obj/item/reagent_containers/food/snacks/grown/banana = 4)
	result = /obj/item/food/grown/banana/bunch
	category = CAT_MISCFOOD

// ---- Bungo pits ----

/obj/item/food/grown/bungofruit
	trash = /obj/item/food/grown/bungopit

/obj/item/food/grown/bungopit
	name = "bungo pit"
	desc = "A large seed, it is said to be potent enough to be able to stop a mans heart."
	plantname = "bungofruit"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "bungopit"
	bitesize = 5
	w_class = WEIGHT_CLASS_TINY
	throwforce = 5
	foodtypes = TOXIC
	tastes = list("acrid bitterness" = 1)

/obj/item/food/grown/bungopit/Initialize(mapload)
	. = ..()
	reagents.clear_reagents()
	var/datum/seed/line = get_plant_seed()
	reagents.add_reagent(/datum/reagent/toxin/bungotoxin, max(1, line?.potency * 0.1))
	reagents.add_reagent(/datum/reagent/consumable/nutriment, max(1, line?.potency * 0.04))

/datum/reagent/toxin/bungotoxin
	name = "Bungotoxin"
	description = "A horrible cardiotoxin that protects the humble bungo pit."
	color = "#EBFF8E"
	toxpwr = 0
	taste_description = "tannin"

/datum/reagent/toxin/bungotoxin/on_mob_life(mob/living/L, metabolism)
	if(ishuman(L))
		var/mob/living/carbon/human/victim = L
		var/datum/internal_organ/heart = victim.get_organ_slot(ORGAN_SLOT_HEART)
		heart?.take_damage(0.5, TRUE)
		if(current_cycle >= 13 && prob(8))
			to_chat(victim, span_notice(pick("You feel your heart spasm in your chest.", "You feel faint.", "You feel you need to catch your breath.", "You feel a prickle of pain in your chest.")))
	return ..()
