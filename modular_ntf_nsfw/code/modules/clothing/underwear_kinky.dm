// Adult 'kinky' underwear variants moved out of the base wardrobe.

/obj/item/clothing/underwear/briefs/panties/kinky
	name = "kinky panties"
	icon_state = "panties_kinky"

/obj/item/clothing/underwear/bra/bra_kinky
	name = "bra - kinky"
	icon_state = "bra_kinky"

/obj/item/clothing/underwear/undies/male_kinky
	name = "jockstrap"
	icon_state = "male_kinky"
	greyscale_config = /datum/greyscale_config/undies_nsfw
	colorable_allowed = COLOR_WHEEL_ALLOWED

/obj/item/clothing/underwear/undies/female_kinky
	name = "panties - lingerie"
	icon_state = "panties_kinky"

/obj/item/clothing/underwear/undies/female_kinky_black
	name = "panties - lingerie full black"
	icon_state = "panties_kinky_black"

/datum/greyscale_config/undies_nsfw
	icon_file = 'ntf_modular/modules/underwear/underwear/underwear.dmi'
	json_config = 'modular_ntf_nsfw/modules/underwear/undies.json'
	greyscale_flags = HYPERSCALE_ALLOW_GREYSCALE
