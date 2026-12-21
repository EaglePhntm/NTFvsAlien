// Adult reagent containers. Compiled only with the NSFW module.

/obj/item/reagent_containers/glass/bottle/aphrotoxin
	name = "\improper Aphrotoxin bottle"
	desc = "A very small bottle. Contains Aphrotoxin - produced from xenomorphs. Causes weakness on the legs and intense lust."
	icon_state = "bottle19"
	volume = 60
	list_reagents = list(/datum/reagent/toxin/xeno_aphrotoxin = 60)

/obj/item/reagent_containers/hypospray/autoinjector/aphrotoxin
	name = "Aphrotoxin autoinjector"
	desc = "An auto-injector loaded with 3 uses of aphrotoxin, produced from xenomorphs. Causes weakness on the legs and intense lust."
	icon_state = "Mystery"
	amount_per_transfer_from_this = 10
	volume = 50
	list_reagents = list(/datum/reagent/toxin/xeno_aphrotoxin = 30)
	description_overlay = "Apr"

/obj/item/reagent_containers/hypospray/advanced/aphrotoxin
	name = "Aphrotoxin hypospray"
	desc = "A hypospray loaded with Aphrotoxin. produced from xenomorphs. Causes weakness on the legs and intense lust."
	amount_per_transfer_from_this = 5
	list_reagents = list(
		/datum/reagent/toxin/xeno_aphrotoxin = 60,
	)
	description_overlay = "Apr"

/obj/item/reagent_containers/pill/aphrotoxin
	pill_desc = "An Aphrotoxin pill. Produced from xenomorphs. Causes weakness on the legs and intense lust."
	list_reagents = list(/datum/reagent/toxin/xeno_aphrotoxin = 10)
	pill_id = 8

