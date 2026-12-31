// Adult-only fields added to existing base types. The non-adult base must not
// know about any of these variables. Extending a type from a separate file is
// normal DM type merging; no assignment to an existing var is needed here.
/datum/preferences
	var/genitalia_ass = null
	var/genitalia_ass_size = 2
	var/genitalia_ass_color = "#FFFFFF"
	var/list/genitalia_ass_emissive = list(FALSE, FALSE, FALSE)
	var/genitalia_boobs = null
	var/genitalia_boobs_size = 3
	var/genitalia_boobs_color = "#FFFFFF"
	var/genitalia_boobs_color_secondary = "#d98fa3"
	var/list/genitalia_boobs_emissive = list(FALSE, FALSE, FALSE)
	var/genitalia_cock = null
	var/genitalia_cock_size = 3
	var/genitalia_cock_storage = null
	var/genitalia_cock_state = COCK_STATE_FLACCID
	var/genitalia_cock_color = "#FFFFFF"
	var/genitalia_cock_color_secondary = "#d98fa3"
	var/list/genitalia_cock_emissive = list(FALSE, FALSE, FALSE)
	var/genitalia_vagina = null
	var/genitalia_vagina_color = "#FFFFFF"
	var/list/genitalia_vagina_emissive = list(FALSE, FALSE, FALSE)
	var/genitalia_belly = null
	var/genitalia_belly_size = 0
	var/genitalia_belly_color = "#FFFFFF"
	var/list/genitalia_belly_emissive = list(FALSE, FALSE, FALSE)
	var/genitalia_testicles = null
	var/genitalia_testicles_size = 2
	var/genitalia_testicles_color = "#FFFFFF"
	var/genitalia_testicles_color_secondary = "#d98fa3"
	var/list/genitalia_testicles_emissive = list(FALSE, FALSE, FALSE)
	var/nsfwprofile_pic = ""
	var/xenogender = 1
	var/sex_pref_flags = SEXPREF_ALL
	var/sex_pref_role_hud_icon = "None"
	var/sex_pref_freeuse_hud_icon = "None"
	var/use_genital_size_controls = FALSE

/mob
	var/datum/sex_controller/sexcon

/mob/living/carbon/human
	var/ass = null
	var/ass_size = 2
	var/ass_color = "#FFFFFF"
	var/list/ass_emissive = list(FALSE, FALSE, FALSE)
	var/boobs = null
	var/boobs_size = 3
	var/boobs_color = "#FFFFFF"
	var/boobs_color_secondary = "#d98fa3"
	var/list/boobs_emissive = list(FALSE, FALSE, FALSE)
	var/cock = null
	var/cock_size = 3
	var/cock_storage = null
	var/cock_state = COCK_STATE_FLACCID
	var/cock_color = "#FFFFFF"
	var/cock_color_secondary = "#d98fa3"
	var/list/cock_emissive = list(FALSE, FALSE, FALSE)
	var/vagina = null
	var/vagina_color = "#FFFFFF"
	var/list/vagina_emissive = list(FALSE, FALSE, FALSE)
	var/belly = null
	var/belly_size = 0
	var/belly_color = "#FFFFFF"
	var/list/belly_emissive = list(FALSE, FALSE, FALSE)
	var/testicles = null
	var/testicles_size = 2
	var/testicles_color = "#FFFFFF"
	var/testicles_color_secondary = "#d98fa3"
	var/list/testicles_emissive = list(FALSE, FALSE, FALSE)
	var/nsfwprofile_pic = ""
	var/list/sexcon_genital_visibility
	var/list/sexcon_genital_accessibility

/datum/species
	var/has_genital_selection = FALSE

/datum/skills
	var/sex = SKILL_SEX_DEFAULT

/obj/item/clothing
	var/shows_butt = FALSE
	var/shows_bottom_genital = FALSE
	var/shows_top_genital = FALSE
	var/blocks_butt = FALSE
	var/blocks_bottom_genital = FALSE
	var/blocks_top_genital = FALSE

/obj/item/clothing/mask/facehugger
	var/target_hole = HOLE_MOUTH

/obj/item/alien_embryo
	var/target_hole = HOLE_MOUTH

/mob/living/carbon/xenomorph
	var/atom/movable/vis_obj/xeno_wounds/genital_overlay/genital_overlay

/atom/movable/vis_obj/xeno_wounds/genital_overlay
	layer = ABOVE_MOB_LAYER
	icon = null
	vis_flags = VIS_INHERIT_DIR|VIS_INHERIT_ID|VIS_INHERIT_PLANE|VIS_INHERIT_LAYER
	var/mob/living/carbon/xenomorph/owner

/atom/movable/vis_obj/xeno_wounds/genital_overlay/Initialize(mapload, new_owner)
	owner = new_owner
	if(!owner)
		return INITIALIZE_HINT_QDEL
	return ..()

// Clothing that intentionally displays the adult body overlays.
/obj/item/clothing/suit/modular
	shows_butt = TRUE
	shows_bottom_genital = TRUE
	shows_top_genital = TRUE

/obj/item/clothing/suit/modular/jaeger
	shows_butt = TRUE
	shows_bottom_genital = TRUE

/obj/item/clothing/suit/modular/xenonauten
	shows_butt = TRUE
	shows_bottom_genital = TRUE

/obj/item/clothing/suit/modular/xenonauten/light/bikini
	shows_butt = TRUE

/obj/item/clothing/under/shorts
	shows_top_genital = TRUE

/obj/item/clothing/under/marine/pantsblue
	shows_top_genital = TRUE

/obj/item/clothing/under/marine/pantsred
	shows_top_genital = TRUE

/obj/item/clothing/under/marine/pantsblack
	shows_top_genital = TRUE

/obj/item/clothing/under/marine/shortsblack
	shows_top_genital = TRUE

/obj/item/clothing/under/marine/shortsred
	shows_top_genital = TRUE

/obj/item/clothing/under/marine/shortsblue
	shows_top_genital = TRUE

/obj/item/clothing/underwear/shirt
	blocks_top_genital = TRUE

/obj/item/clothing/underwear/shirt/leotard_turtleneck
	blocks_butt = TRUE
	blocks_bottom_genital = TRUE

/obj/item/clothing/underwear/shirt/leotard_turtleneck_sleeveless
	blocks_butt = TRUE
	blocks_bottom_genital = TRUE

// Species that support the adult genital selector.
/datum/species/robot
	has_genital_selection = TRUE
/datum/species/human
	has_genital_selection = TRUE
/datum/species/lizard
	has_genital_selection = TRUE
/datum/species/synthetic
	has_genital_selection = TRUE
/datum/species/synthetic/early
	has_genital_selection = TRUE
/datum/species/resurgentis
	has_genital_selection = TRUE
/datum/species/akula
	has_genital_selection = TRUE
/datum/species/anthro
	has_genital_selection = TRUE
/datum/species/aquatic
	has_genital_selection = TRUE
/datum/species/insectoid
	has_genital_selection = TRUE
/datum/species/skrell
	has_genital_selection = TRUE
/datum/species/humanoid
	has_genital_selection = TRUE
/datum/species/podperson
	has_genital_selection = TRUE
/datum/species/mushperson
	has_genital_selection = TRUE
/datum/species/xenohybrid
	has_genital_selection = TRUE
/datum/species/tajaran
	has_genital_selection = TRUE
/datum/species/vulpkanin
	has_genital_selection = TRUE
/datum/species/teshari
	has_genital_selection = TRUE
/datum/species/vox
	has_genital_selection = TRUE

/datum/round_statistics
	var/monkey_orgasms = 0
	var/human_orgasms = 0
	var/xeno_orgasms = 0
