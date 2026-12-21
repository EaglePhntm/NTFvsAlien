// Non-adult counterparts for map-spawned content. These types are part of the
// base build so maps can use a spawner even when the adult module is disabled.
// The adult module defines the corresponding NSFW target types and supplies
// their type paths to the spawner subtypes.

// ----------
// Fluid decals
// ----------

/obj/effect/decal/cleanable/blood/splatter/human_fluid
	name = "human fluid"
	basecolor = "#ffffff"
	desc = "A splatter of viscous fluid."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	alpha = 150
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/human_fluid/dry()
	name = "dried [name]"
	desc = "A splatter of dried viscous fluid."
	color = adjust_brightness(color, -75)
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/human_fluid_alt
	name = "human fluid"
	basecolor = "#999999"
	desc = "A splatter of viscous fluid."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	alpha = 80
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/human_fluid_alt/dry()
	name = "dried [name]"
	desc = "A splatter of dried viscous fluid."
	color = adjust_brightness(color, -75)
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/synthetic_fluid
	name = "synthetic fluid"
	basecolor = "#272727"
	desc = "A splatter of dark synthetic fluid."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/synthetic_fluid/dry()
	name = "dried [name]"
	desc = "A splatter of dried synthetic fluid."
	color = adjust_brightness(color, -75)
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/xeno_fluid
	name = "xeno fluid"
	basecolor = "#62ff8a"
	desc = "A splatter of green fluid."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/xeno_fluid/dry()
	name = "dried [name]"
	desc = "A splatter of dried green fluid."
	color = adjust_brightness(color, -75)
	layer = ABOVE_WEEDS_LAYER

// ----------
// Facehuggers
// ----------

/obj/item/clothing/mask/facehugger/medical_safe
	name = "medi-hugger"
	desc = "A bioengineered facehugger variant used for medical work."
	filtercolor = COLOR_CYAN
	hivenumber = XENO_HIVE_CORRUPTED

/obj/item/clothing/mask/facehugger/friendly_safe
	name = "Jamal"
	desc = "A friendly-looking facehugger variant."
	filtercolor = COLOR_RED_LIGHT
	hivenumber = XENO_HIVE_CORRUPTED

/obj/item/clothing/mask/facehugger/combat/chem_injector/safe
	name = "chemical hugger"
	desc = "A bioengineered facehugger variant carrying a standard healing chemical payload."
	injected_chemical_type = /datum/reagent/medicine/tricordrazine
	amount_injected = 10
	filtercolor = COLOR_REAGENT_TRICORDRAZINE

// ----------
// Clothing
// ----------

/obj/item/clothing/under/dress/maid_costume
	name = "maid costume"
	desc = "A simple maid costume."
	icon_state = "sexymaid"

/obj/item/clothing/under/plain_panties
	name = "white panties"
	desc = "Some plain white panties. Soft and comfy."
	icon = 'icons/obj/clothing/uniforms/map_spawner_white_panties.dmi'
	worn_icon_list = list(
		slot_w_uniform_str = 'icons/mob/clothing/uniforms/map_spawner_white_panties.dmi',
	)
	icon_state = "white_panties"
	worn_icon_state = "white_panties"

/obj/item/clothing/underwear/bra/bra_safe
	name = "bra"
	desc = "A plain bra."
	icon_state = "bra_kinky"

/obj/item/clothing/underwear/undies/female_safe
	name = "lingerie"
	desc = "A set of lingerie."
	icon_state = "panties_kinky"

/obj/item/clothing/underwear/undies/male_safe
	name = "jockstrap"
	desc = "A plain jockstrap."
	icon_state = "male_kinky"

// ----------
// Beds and furniture
// ----------

/obj/structure/bed/padded_bed
	name = "padded bed"
	desc = "A simple padded bed."
	icon = 'icons/obj/structures/map_spawner_furniture.dmi'
	icon_state = "padded_bed"
	max_integrity = 50

/obj/item/padded_bed_kit
	name = "padded bed construction kit"
	desc = "A kit for assembling a padded bed."
	icon = 'icons/obj/structures/map_spawner_furniture.dmi'
	icon_state = "padded_bed_kit"
	throwforce = 0
	w_class = WEIGHT_CLASS_HUGE

/obj/item/construction_kit_safe/padded_bed
	name = "padded bed construction kit"
	desc = "A kit for assembling a padded bed."
	icon = 'icons/obj/structures/map_spawner_furniture.dmi'
	icon_state = "padded_bed_kit"
	throwforce = 0
	w_class = WEIGHT_CLASS_BULKY

/obj/structure/bed/chair/x_frame
	name = "x frame"
	desc = "A simple metal frame."
	icon = 'icons/obj/structures/map_spawner_furniture.dmi'
	icon_state = "x_frame_open"
	max_buckled_mobs = 1
	max_integrity = 75

/obj/item/construction_kit_safe/x_frame
	name = "x frame construction kit"
	desc = "A kit for assembling an x frame."
	icon = 'icons/obj/structures/map_spawner_furniture.dmi'
	icon_state = "x_frame_kit"
	throwforce = 0
	w_class = WEIGHT_CLASS_BULKY

/obj/structure/standing_pole
	name = "standing pole"
	desc = "A simple pole fastened to the ceiling and floor."
	icon = 'icons/obj/structures/map_spawner_pole.dmi'
	icon_state = "standing_pole_off"
	base_icon_state = "standing_pole"
	anchored = TRUE
	density = FALSE //easy to step up on
	max_integrity = 75
	layer = BELOW_MOB_LAYER

// ----------
// Resin nest
// ----------

/obj/structure/bed/nest/tentacle_nest
	name = "tentacle nest"
	desc = "A pile of resin-covered tentacles shaped like a nest."
	icon = 'icons/Xeno/Effects.dmi'

// ----------
// Chemical items
// ----------

/obj/item/explosive/grenade/smokebomb/safe_gas
	name = "gas grenade"
	desc = "A standard gas grenade."
	icon = 'ntf_modular/icons/obj/items/grenade.dmi'
	icon_state = "grenade_aphro"
	worn_icon_state = "grenade_aphro"
	hud_state = "grenade_aphro"
	det_time = 4 SECONDS
	dangerous = TRUE
	smokeradius = 6

/obj/item/storage/box/visual/grenade/safe_gas
	name = "gas grenade box"
	desc = "A secure box for gas grenades."

/obj/item/storage/pill_bottle/safe_meds
	name = "pill bottle"
	desc = "A plain pill bottle."
	icon_state = "pill_canister"
