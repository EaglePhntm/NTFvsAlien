/obj/item/reagent_containers/food/snacks/nutrient_jelly
	name = "nutrient jelly"
	desc = "A perplexing, soft mesh of almost bready protein-fibers. It's warm and spongey to the touch, and smells edible."
	icon = 'icons/obj/items/food/xeno.dmi'
	icon_state = "edible_biomass_mono"
	greyscale_config = /datum/greyscale_config/nutrient_jelly
	greyscale_colors = "#f47e7e"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("vague sweetness" = 1, "water" = 2)
	var/hivenumber = XENO_HIVE_NORMAL

/obj/item/reagent_containers/food/snacks/nutrient_jelly/examine(mob/user)
	. = ..()
	var/datum/hive_status/hive = GLOB.hive_datums[hivenumber]
	. += "It is from the [hive.name] hive"

/obj/item/reagent_containers/food/snacks/nutrient_jelly/attack_self(mob/living/carbon/xenomorph/user)
	//Activates if the item itself is clicked in hand.
	if(!isxeno(user))
		return
	if(!issamexenohive(user))
		user.balloon_alert(user, "Wrong hive")
		return
	user.balloon_alert(user, "Absorbing...")
	if(!do_after(user, RESIN_SELF_TIME, TRUE, user, BUSY_ICON_MEDICAL))
		return
	qdel(src)

/obj/item/reagent_containers/food/snacks/nutrient_jelly/get_xeno_hivenumber()
	return hivenumber
