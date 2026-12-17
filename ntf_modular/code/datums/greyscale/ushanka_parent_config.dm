/*
 * Fix: "Greyscale config object (|) is missing a json configuration" runtime at startup.
 *
 * Only /datum/greyscale_config/ushanka/worn_teshari is defined, so DM creates its parent
 * /datum/greyscale_config/ushanka implicitly, with no icon and no json. SSgreyscale builds every subtype
 * of /datum/greyscale_config, including that empty parent, and it crashes in New().
 *
 * This gives the parent the same icon and json as its only child, so it builds cleanly.
 */
/datum/greyscale_config/ushanka
	name = "Ushanka"
	icon_file = 'icons/mob/clothing/head/costume.dmi'
	json_config = 'code/datums/greyscale/json_configs/ushanka.json'
