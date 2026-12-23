// Restore the adult facehugger AI entries in the AI spawner selection lists.
/obj/effect/ai_node/spawner/xeno/facehuggers
	spawntypes = list(/mob/living/carbon/xenomorph/facehugger/ai, /mob/living/carbon/xenomorph/facehugger/combat/slash/ai, /mob/living/carbon/xenomorph/facehugger/chemical/neurotoxin/ai, /mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin/ai, /mob/living/carbon/xenomorph/facehugger/chemical/ozelomelyn/ai, /mob/living/carbon/xenomorph/facehugger/combat/acid/ai, /mob/living/carbon/xenomorph/facehugger/combat/resin/ai)

/obj/effect/ai_node/spawner/xeno/facehuggers/less_lethal
	spawntypes = list(/mob/living/carbon/xenomorph/facehugger/ai, /mob/living/carbon/xenomorph/facehugger/chemical/neurotoxin/ai, /mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin/ai, /mob/living/carbon/xenomorph/facehugger/combat/resin/ai)

/obj/effect/ai_node/spawner/xeno/facehuggers/less_lethal/alt1
	spawntypes = list(/mob/living/carbon/xenomorph/facehugger/ai = 3, /mob/living/carbon/xenomorph/facehugger/chemical/neurotoxin/ai = 1, /mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin/ai = 1, /mob/living/carbon/xenomorph/facehugger/combat/resin/ai = 1)

/obj/effect/ai_node/spawner/xeno/facehuggers/less_lethal/alt2
	spawntypes = list(/mob/living/carbon/xenomorph/facehugger/ai = 6, /mob/living/carbon/xenomorph/facehugger/chemical/neurotoxin/ai = 1, /mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin/ai = 4, /mob/living/carbon/xenomorph/facehugger/combat/resin/ai = 1)

// Restore the adult facehugger choice in the maw ammo.
/datum/maw_ammo/hugger
	hugger_options = list(/obj/item/clothing/mask/facehugger/combat/resin, /obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin)
