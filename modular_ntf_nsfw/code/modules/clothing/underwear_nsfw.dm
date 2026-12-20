// Adult fetish/BDSM underwear variants moved out of the base wardrobe.

/obj/item/clothing/underwear/bra/latex
	name = "bra - latex"
	icon_state = "bra_latex"

/obj/item/clothing/underwear/bra/chastbra
	name = "bra - chastity"
	icon_state = "chastbra"

/obj/item/clothing/underwear/bra/pasties
	name = "pasties"
	icon_state = "pasties"
	greyscale_config = /datum/greyscale_config/bra_nsfw
	colorable_allowed = COLOR_WHEEL_ALLOWED

/obj/item/clothing/underwear/bra/pasties_alt
	name = "cross pasties"
	icon_state = "pasties_alt"
	greyscale_config = /datum/greyscale_config/bra_nsfw
	colorable_allowed = COLOR_WHEEL_ALLOWED

/obj/item/clothing/underwear/bra/shibari
	name = "shibari"
	icon_state = "shibari"
	greyscale_config = /datum/greyscale_config/bra_nsfw
	colorable_allowed = COLOR_WHEEL_ALLOWED

/obj/item/clothing/underwear/bra/shibari_sleeves
	name = "shibari - sleeves"
	icon_state = "shibari_sleeves"
	greyscale_config = /datum/greyscale_config/bra_nsfw
	colorable_allowed = COLOR_WHEEL_ALLOWED

/obj/item/clothing/underwear/undies/panties_latex
	name = "panties - latex"
	icon_state = "panties_latex"

/obj/item/clothing/underwear/undies/panties_chastbelt
	name = "panties - chastbelt"
	icon_state = "chastbelt"

/obj/item/clothing/underwear/undies/panties_chastcage
	name = "panties - chastcage"
	icon_state = "chastcage"

/obj/item/clothing/underwear/socks/socks_latex
	name = "latex socks"
	icon_state = "socks_latex"

/datum/greyscale_config/bra_nsfw
	icon_file = 'ntf_modular/modules/underwear/underwear/underwear.dmi'
	json_config = 'modular_ntf_nsfw/modules/underwear/bras_nsfw.json'
	greyscale_flags = HYPERSCALE_ALLOW_GREYSCALE
