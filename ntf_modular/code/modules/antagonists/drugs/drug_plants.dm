/// Patches of each ingredient that grow once there is a cook around.
#define PATCHES_PER_INGREDIENT 6

GLOBAL_LIST_EMPTY(drug_plants)

/// Grows the ingredients around the ground map, the first time somebody needs them.
/proc/grow_drug_plants()
	if(length(GLOB.drug_plants))
		return
	for(var/plant_type in subtypesof(/obj/structure/drug_plant))
		for(var/i in 1 to PATCHES_PER_INGREDIENT)
			var/turf/spot = find_quiet_ground_turf()
			if(spot)
				new plant_type(spot)

/// Something wild that ends up in somebody's lab. Picking it leaves it bare for a while.
/obj/structure/drug_plant
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	anchored = TRUE
	density = FALSE
	max_integrity = 20
	/// What picking it gives.
	var/obj/item/drug_ingredient/harvest
	var/harvest_amount = 3
	var/regrow_time = 8 MINUTES
	var/bare = FALSE

/obj/structure/drug_plant/Initialize(mapload)
	. = ..()
	GLOB.drug_plants += src
	update_appearance()

/obj/structure/drug_plant/Destroy()
	GLOB.drug_plants -= src
	return ..()

/obj/structure/drug_plant/update_icon_state()
	. = ..()
	icon_state = bare ? "[initial(icon_state)]_bare" : initial(icon_state)

/obj/structure/drug_plant/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(bare)
		balloon_alert(user, "nothing left!")
		return
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC) || bare)
		return
	bare = TRUE
	update_appearance()
	addtimer(CALLBACK(src, PROC_REF(regrow)), regrow_time)
	for(var/i in 1 to harvest_amount)
		new harvest(get_turf(user))
	to_chat(user, span_notice("You collect [harvest_amount] of \the [initial(harvest.name)]."))
	return TRUE

/obj/structure/drug_plant/proc/regrow()
	bare = FALSE
	update_appearance()

/obj/structure/drug_plant/glimmercap
	name = "glimmercap"
	desc = "A cluster of mushrooms that glow faintly from the inside."
	icon_state = "glimmercap"
	harvest = /obj/item/drug_ingredient/glimmercap
	light_range = 1
	light_power = 0.4
	light_color = "#7be8c8"
	light_on = TRUE

/obj/structure/drug_plant/duskroot
	name = "duskroot"
	desc = "A knot of purple roots pushing up out of the ground."
	icon_state = "duskroot"
	harvest = /obj/item/drug_ingredient/duskroot

/obj/structure/drug_plant/blue_crust
	name = "blue crust"
	desc = "Brittle blue mineral growing on a stone like frost."
	icon_state = "blue_crust"
	harvest = /obj/item/drug_ingredient/blue_grit

/obj/structure/drug_plant/thornfruit
	name = "thornfruit bush"
	desc = "A spiny bush with sticky orange fruit."
	icon_state = "thornfruit"
	harvest = /obj/item/drug_ingredient/thornfruit

/obj/structure/drug_plant/jelly_mound
	name = "jelly mound"
	desc = "A quivering yellow mound. The hair on your arms stands up when you come close."
	icon_state = "jelly_mound"
	harvest = /obj/item/drug_ingredient/static_jelly

/// Goes in the hand grinder.
/obj/item/drug_ingredient
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	w_class = WEIGHT_CLASS_TINY
	/// What it is ground into.
	var/datum/reagent/ground_reagent
	var/ground_amount = 10

/obj/item/drug_ingredient/glimmercap
	name = "glimmercap"
	desc = "A soft mushroom with a light in it."
	icon_state = "ingredient_glimmercap"
	ground_reagent = /datum/reagent/street/glimmer

/obj/item/drug_ingredient/duskroot
	name = "duskroot"
	desc = "A purple root that bleeds when you bend it."
	icon_state = "ingredient_duskroot"
	ground_reagent = /datum/reagent/street/dusk

/obj/item/drug_ingredient/blue_grit
	name = "lump of blue crust"
	desc = "It crumbles if you look at it too hard."
	icon_state = "ingredient_blue_grit"
	ground_reagent = /datum/reagent/street/grit

/obj/item/drug_ingredient/thornfruit
	name = "thornfruit"
	desc = "Sour enough to make your teeth hurt."
	icon_state = "ingredient_thornfruit"
	ground_reagent = /datum/reagent/street/syrup

/obj/item/drug_ingredient/static_jelly
	name = "static jelly"
	desc = "It crackles when you poke it."
	icon_state = "ingredient_static_jelly"
	ground_reagent = /datum/reagent/street/jelly

#undef PATCHES_PER_INGREDIENT
