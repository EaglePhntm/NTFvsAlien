// Latching facehugger variants and the adult aphrotoxin facehugger caste restored in the module.
/mob/living/carbon/xenomorph/facehugger
	desc = "This one looks much more active than its fellows. It has some sort of weird alien genital and a strong boney tail."
	hugger_type = /obj/item/clothing/mask/facehugger/latching

/mob/living/carbon/xenomorph/facehugger/Initialize(mapload, do_not_set_as_ruler, _hivenumber)
	. = ..()
	if(ispath(hugger_type, /obj/item/clothing/mask/facehugger/latching))
		var/obj/item/clothing/mask/facehugger/latching/latching_hugger = hugger_type
		var/filter_color = initial(latching_hugger.filter_color)
		if(filter_color)
			set_filtercolor(filter_color)

/mob/living/carbon/xenomorph/facehugger/larval
	hugger_type = /obj/item/clothing/mask/facehugger/latching

/mob/living/carbon/xenomorph/facehugger/combat/slash
	hugger_type = /obj/item/clothing/mask/facehugger/latching/clawer

/mob/living/carbon/xenomorph/facehugger/chemical/neurotoxin
	hugger_type = /obj/item/clothing/mask/facehugger/latching/chemical/neuro

/mob/living/carbon/xenomorph/facehugger/chemical/ozelomelyn
	hugger_type = /obj/item/clothing/mask/facehugger/latching/chemical/ozelomelyn

/mob/living/carbon/xenomorph/facehugger/combat/acid
	hugger_type = /obj/item/clothing/mask/facehugger/latching/chemical/acid

/mob/living/carbon/xenomorph/facehugger/combat/resin
	hugger_type = /obj/item/clothing/mask/facehugger/latching/chemical/resin

/datum/xeno_caste/facehugger/aphro
	display_name = "Aphrotoxin Facehugger"
	caste_desc = "This one looks much more active than its fellows. This strange creature has a single prominent sharp proboscis."
	caste_type_path = /mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin
	speed = -1.2
	attack_delay = 9

/mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin
	caste_base_type = /datum/xeno_caste/facehugger/aphro
	name = "Aphrotoxin Facehugger"
	hugger_type = /obj/item/clothing/mask/facehugger/latching/chemical/aphrotox
	hug_range = 4
	injected_chemical_type = /datum/reagent/toxin/xeno_aphrotoxin

/mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin/ai

/mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin/ai/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ai_controller, /datum/ai_behavior/xeno)
