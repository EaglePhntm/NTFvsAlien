// Adult xeno aphrotoxin data removed from the base castes, abilities and globals.
/mob/living/carbon/xenomorph
	var/aphro_ammo = 0

/datum/round_statistics
	var/boiler_aphro_smokes = 0

/datum/xeno_caste/boiler/primordial
	spit_types = list(/datum/ammo/xeno/boiler_gas, /datum/ammo/xeno/boiler_gas/lance, /datum/ammo/xeno/boiler_gas/corrosive, /datum/ammo/xeno/boiler_gas/corrosive/lance, /datum/ammo/xeno/boiler_gas/aphro, /datum/ammo/xeno/boiler_gas/aphro/lance)

/datum/xeno_caste/praetorian
	spit_types = list(/datum/ammo/xeno/toxin/heavy, /datum/ammo/xeno/acid/drop_acid/heavy, /datum/ammo/xeno/toxin/aphrotoxin/heavy)

/datum/xeno_caste/queen
	spit_types = list(/datum/ammo/xeno/sticky, /datum/ammo/xeno/acid/medium, /datum/ammo/xeno/toxin/aphrotoxin/upgrade3, /datum/ammo/xeno/toxin/upgrade3)

/datum/xeno_caste/scorpion
	spit_types = list(/datum/ammo/xeno/toxin, /datum/ammo/xeno/acid/passthrough, /datum/ammo/xeno/toxin/aphrotoxin)

/datum/xeno_caste/sentinel/retrograde
	spit_types = list(/datum/ammo/xeno/toxin, /datum/ammo/xeno/acid/passthrough, /datum/ammo/xeno/toxin/aphrotoxin)

/datum/xeno_caste/spitter
	spit_types = list(/datum/ammo/xeno/toxin/upgrade1, /datum/ammo/xeno/toxin/aphrotoxin/upgrade1, /datum/ammo/xeno/acid/medium) //Gotta give them their own version of heavy acid; kludgy but necessary as 100 plasma is way too costly.

/datum/xeno_caste/spitter/primordial
	spit_types = list(/datum/ammo/xeno/acid/drop_acid/auto, /datum/ammo/xeno/acid/medium, /datum/ammo/xeno/toxin/aphrotoxin/auto, /datum/ammo/xeno/toxin/aphrotoxin/upgrade1)

/datum/xeno_caste/defiler
	available_reagents_define = list(
		/datum/reagent/toxin/xeno_hemodile,
		/datum/reagent/toxin/xeno_transvitox,
		/datum/reagent/toxin/xeno_neurotoxin,
		/datum/reagent/toxin/xeno_ozelomelyn,
		/datum/reagent/toxin/xeno_aphrotoxin,
	)


/obj/effect/temp_visual/acid_bath/aphro
	icon_state = "sticky_globe"

/obj/structure/xeno/acidwell/aphro
	name = "aphro well"
	desc = "An aphrotoxin well. It stores aphrotoxin to put out fires and distact intruders."
	smoketype = /datum/effect_system/smoke_spread/xeno/aphrotoxin/opaque
	lightcolor = COLOR_TOXIN_APHROTOXIN
	icon = 'ntf_modular/icons/Xeno/aphro_well.dmi'
	icon_state = "well"
	content_name = "aphrotoxin"
	action_desc = "Place an aphrotoxin well that can put out fires and distract intruders with gas."

/obj/structure/xeno/acidwell/aphro/punish_stepper(mob/living/stepper)
	stepper.next_move_slowdown += charges * 2 //Acid spray has slow down so this should too; scales with charges, Min 2 slowdown, Max 10
	stepper.apply_damage(charges * 10, STAMINA, BODY_ZONE_PRECISE_L_FOOT, BIO, penetration = 33)
	stepper.apply_damage(charges * 10,  STAMINA, BODY_ZONE_PRECISE_R_FOOT, BIO, penetration = 33)
	stepper.visible_message(span_danger("[stepper] is immersed in [src]'s aphrotoxin!") , \
	span_danger("We are immersed in [src]'s aphrotoxin!") , null, 5)
	playsound(stepper, "sound/bullets/acid_impact1.ogg", 10 * charges)
	new /obj/effect/temp_visual/acid_bath/aphro(get_turf(stepper))

/obj/structure/xeno/acidwell/aphro/punish_vehicle(obj/vehicle/vehicle_stepper)
	return FALSE

/proc/initialize_nsfw_data()
	if(GLOB.boiler_glob_list)
		GLOB.boiler_glob_list[BOILER_GLOB_APHRO] = /datum/ammo/xeno/boiler_gas/aphro
		GLOB.boiler_glob_list[BOILER_GLOB_APHRO_LANCE] = /datum/ammo/xeno/boiler_gas/aphro/lance
		GLOB.boiler_glob_list[BOILER_GLOB_APHRO_FAST] = /datum/ammo/xeno/boiler_gas/aphro/fast
		if(GLOB.boiler_glob_image_list)
			GLOB.boiler_glob_image_list[BOILER_GLOB_APHRO] = image('ntf_modular/icons/Xeno/actions/boiler.dmi', icon_state = BOILER_GLOB_APHRO)
			GLOB.boiler_glob_image_list[BOILER_GLOB_APHRO_LANCE] = image('ntf_modular/icons/Xeno/actions/boiler.dmi', icon_state = BOILER_GLOB_APHRO_LANCE)
			GLOB.boiler_glob_image_list[BOILER_GLOB_APHRO_FAST] = image('ntf_modular/icons/Xeno/actions/boiler.dmi', icon_state = BOILER_GLOB_APHRO_FAST)
	if(GLOB.acid_well_type_images_list)
		GLOB.acid_well_type_images_list[/obj/structure/xeno/acidwell/aphro] = image('ntf_modular/icons/Xeno/aphro_well.dmi', icon_state = "5")
	// The defiler, baneling and panther reagent wheels list Aphrotoxin, but resolve the
	// choice through these globals, so restore the entries the base no longer carries.
	if(GLOB.defiler_toxin_type_list && !(/datum/reagent/toxin/xeno_aphrotoxin in GLOB.defiler_toxin_type_list))
		GLOB.defiler_toxin_type_list.Insert(4, /datum/reagent/toxin/xeno_aphrotoxin) //Preserve the original order, before Ozelomelyn
	if(GLOB.defiler_toxins_typecache_list && !(/datum/reagent/toxin/xeno_aphrotoxin in GLOB.defiler_toxins_typecache_list))
		GLOB.defiler_toxins_typecache_list[/datum/reagent/toxin/xeno_aphrotoxin] = TRUE
	if(GLOB.baneling_chem_type_list && !(/datum/reagent/toxin/xeno_aphrotoxin in GLOB.baneling_chem_type_list))
		GLOB.baneling_chem_type_list.Insert(5, /datum/reagent/toxin/xeno_aphrotoxin) //Preserve the original order, before Sulphuric acid
	if(GLOB.panther_toxin_type_list && !(/datum/reagent/toxin/xeno_aphrotoxin in GLOB.panther_toxin_type_list))
		GLOB.panther_toxin_type_list += /datum/reagent/toxin/xeno_aphrotoxin
	// The base chem_booster file undefs its keys and owns a static list; append the adult entry to that list.
	var/datum/component/chem_booster/chem_booster_type = /datum/component/chem_booster
	var/list/booster_stats = chem_booster_type.reagent_stats
	if(booster_stats)
		booster_stats[/datum/reagent/toxin/xeno_aphrotoxin] = list("name" = "Aphrotoxin", "requirement" = 3, "brute_amp" = 0.2, "burn_amp" = 0.2, "tox_heal" = 0.1, "stam_reg_amp" = -0.2, "speed_boost" = 0.2)
	// The baneling smoke list is a static list; use a temporary instance to reach the shared list.
	var/datum/action/ability/xeno_action/baneling_explode/baneling_explode = new
	if(baneling_explode)
		baneling_explode.baneling_smoke_list[/datum/reagent/toxin/xeno_aphrotoxin] = /datum/effect_system/smoke_spread/xeno/aphrotoxin
		qdel(baneling_explode)
	// Restore the adult facehugger type in the global xeno and carrier/caste selection lists.
	if(GLOB.all_xeno_types && !(/mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin in GLOB.all_xeno_types))
		GLOB.all_xeno_types += /mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin
	if(GLOB.hugger_to_latching && !(GLOB.hugger_to_latching[/obj/item/clothing/mask/facehugger]))
		GLOB.hugger_to_latching[/obj/item/clothing/mask/facehugger] = /obj/item/clothing/mask/facehugger/latching
	if(GLOB.hugger_type_list && !(/obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin in GLOB.hugger_type_list))
		GLOB.hugger_type_list += /obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin
	if(GLOB.hugger_to_ammo)
		GLOB.hugger_to_ammo[/obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin] = /datum/ammo/xeno/hugger/aphrotoxin
	if(GLOB.hugger_images_list)
		GLOB.hugger_images_list[APHROTOXIN_HUGGER] = image('ntf_modular/icons/Xeno/actions.dmi', icon_state = APHROTOXIN_HUGGER)
	if(GLOB.ai_hugger_selection)
		GLOB.ai_hugger_selection[/obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin] = 5
	// Restore the adult marine job's points and clothes vendor access.
	if(GLOB.job_specific_points_vendor)
		GLOB.job_specific_points_vendor[SQUAD_SLUT] = GLOB.marine_gear_listed_products
	if(GLOB.job_specific_clothes_vendor)
		GLOB.job_specific_clothes_vendor[SQUAD_SLUT] = GLOB.marine_clothes_listed_products
	// Restore the adult CLF paygrade labels through the base's neutral extension list.
	if(GLOB.paygrade_overrides)
		GLOB.paygrade_overrides["CLTO"] = list("CLTO", "Cult Offering")
	initialize_nsfw_global_integration()
