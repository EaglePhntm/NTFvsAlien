/**
 * Resin glands that slowly fill up with xeno plasma. Draw it with a syringe. As in CM, they aren't something xenos build.
 * Ported from CM-SS13, code/modules/cm_aliens/structures/research/producer.dm and
 * code/modules/reagents/chemistry_reagents/ (AGPL v3).
 */
/datum/reagent/xeno_plasma
	name = "Purple Plasma"
	description = "A purple-ish plasma..."
	reagent_state = LIQUID
	color = "#a65d7f"
	taste_description = "copper and slime"
	custom_metabolism = REAGENTS_METABOLISM
	overdose_threshold = REAGENTS_OVERDOSE
	overdose_crit_threshold = REAGENTS_OVERDOSE_CRITICAL

/datum/reagent/xeno_plasma/overdose_process(mob/living/L, metabolism)
	L.apply_damage(1, TOX)

/datum/reagent/xeno_plasma/overdose_crit_process(mob/living/L, metabolism)
	L.apply_damage(3, TOX)

/datum/reagent/xeno_plasma/chitin
	name = "Chitin Plasma"
	description = "A very thick fibrous plasma..."
	color = "#6d7694"

/datum/reagent/xeno_plasma/chitin/on_mob_life(mob/living/L, metabolism)
	L.adjustToxLoss(0.5 * effect_str)
	return ..()

/datum/reagent/xeno_plasma/reinforced_chitin
	name = "Reinforced Chitin Plasma"
	description = "Similar to the chitin plasma counterpart, arranged in a complex, stable and reinforced configuration."
	color = "#4c6cd6"

/datum/reagent/xeno_plasma/reinforced_chitin/on_mob_life(mob/living/L, metabolism)
	L.heal_overall_damage(effect_str, effect_str)
	L.adjustToxLoss(0.5 * effect_str)
	return ..()

/datum/reagent/xeno_plasma/catecholamine
	name = "Catecholamine Plasma"
	description = "A reddish plasma..."
	color = "#ad8373"

/datum/reagent/xeno_plasma/catecholamine/on_mob_life(mob/living/L, metabolism)
	L.adjustStaminaLoss(-2 * effect_str)
	return ..()

/datum/reagent/xeno_plasma/adrenal
	name = "Adrenal Plasma"
	description = "A reddish plasma..."
	color = "#e87044"

/datum/reagent/xeno_plasma/adrenal/on_mob_life(mob/living/L, metabolism)
	L.adjustStaminaLoss(-5 * effect_str)
	L.adjustToxLoss(0.5 * effect_str)
	return ..()

/datum/reagent/xeno_plasma/neurotoxin
	name = "Neurotoxin Plasma"
	description = "A plasma containing an unknown but potent neurotoxin."
	color = "#ba8216"

/datum/reagent/xeno_plasma/neurotoxin/on_mob_life(mob/living/L, metabolism)
	L.adjustStaminaLoss(4 * effect_str)
	return ..()

/datum/reagent/xeno_plasma/acidic
	name = "Acidic Plasma"
	description = "An extremely corrosive plasma."
	color = "#3cc328"

/datum/reagent/xeno_plasma/acidic/on_mob_life(mob/living/L, metabolism)
	L.take_overall_damage(3 * effect_str, BURN)
	return ..()

/datum/reagent/xeno_plasma/nutrient
	name = "Nutrient Plasma"
	description = "A white-ish plasma high with a high concentration of protein..."
	color = "#c2a07d"

/datum/reagent/xeno_plasma/nutrient/on_mob_life(mob/living/L, metabolism)
	if(iscarbon(L))
		var/mob/living/carbon/eater = L
		eater.adjust_nutrition(5 * effect_str)
	return ..()

/datum/reagent/xeno_plasma/royal
	name = "Royal Plasma"
	description = "A dark purple-ish plasma..."
	color = "#ffeb9c"

/datum/reagent/xeno_plasma/royal/on_mob_life(mob/living/L, metabolism)
	L.heal_overall_damage(2 * effect_str, 2 * effect_str)
	L.adjustToxLoss(effect_str)
	return ..()

/obj/structure/xeno/gland
	name = "plasma gland"
	desc = "A weird-looking pulsating node that produces purple plasma."
	icon = 'ntf_modular/icons/cmss13/plants.dmi'
	icon_state = "fruit_plasma_immature"
	max_integrity = 50
	density = FALSE
	/// Reagents it makes
	var/list/producing_chems = list(/datum/reagent/xeno_plasma)
	/// How much of each it makes every five seconds
	var/production_amount = 2

/obj/structure/xeno/gland/Initialize(mapload, _hivenumber)
	. = ..()
	create_reagents(60 * length(producing_chems), OPENCONTAINER)
	START_PROCESSING(SSslowprocess, src)

/obj/structure/xeno/gland/Destroy()
	STOP_PROCESSING(SSslowprocess, src)
	return ..()

/obj/structure/xeno/gland/process()
	if(QDELETED(src) || !(locate(/obj/alien/weeds) in loc))
		return
	for(var/chem in producing_chems)
		if(reagents.get_reagent_amount(chem) + production_amount <= 60)
			reagents.add_reagent(chem, production_amount)

/obj/structure/xeno/gland/basic
	name = "basic gland"
	desc = "A weird-looking pulsating node that produces all basic xenobiology reagents, at slower speeds."
	icon = 'ntf_modular/icons/cmss13/effects.dmi'
	icon_state = "static_costnode"
	producing_chems = list(/datum/reagent/xeno_plasma, /datum/reagent/xeno_plasma/catecholamine, /datum/reagent/xeno_plasma/chitin, /datum/reagent/xeno_plasma/neurotoxin)
	production_amount = 0.5

/obj/structure/xeno/gland/advanced
	name = "advanced gland"
	desc = "A weird-looking pulsating node that produces all advanced xenobiology reagents, at slower speeds."
	icon = 'ntf_modular/icons/cmss13/effects.dmi'
	icon_state = "static_constructnode"
	producing_chems = list(/datum/reagent/xeno_plasma/nutrient, /datum/reagent/xeno_plasma/reinforced_chitin, /datum/reagent/xeno_plasma/adrenal, /datum/reagent/xeno_plasma/acidic)
	production_amount = 0.5

/obj/structure/xeno/gland/nutrient
	name = "nutrient gland"
	desc = "A weird-looking pulsating node that produces nutrient plasma."
	icon_state = "fruit_plasma"
	producing_chems = list(/datum/reagent/xeno_plasma/nutrient)

/obj/structure/xeno/gland/chitin
	name = "chitin gland"
	desc = "A weird-looking pulsating node that produces chitin."
	icon_state = "fruit_spore_immature"
	producing_chems = list(/datum/reagent/xeno_plasma/chitin)

/obj/structure/xeno/gland/reinforced_chitin
	name = "reinforced chitin gland"
	desc = "A weird-looking pulsating node that produces reinforced chitin plasma."
	icon_state = "fruit_spore"
	producing_chems = list(/datum/reagent/xeno_plasma/reinforced_chitin)

/obj/structure/xeno/gland/neurotoxin
	name = "neurotoxin gland"
	desc = "A weird-looking pulsating node that produces neurotoxin plasma."
	icon_state = "fruit_greater_immature"
	producing_chems = list(/datum/reagent/xeno_plasma/neurotoxin)

/obj/structure/xeno/gland/acid
	name = "acid gland"
	desc = "A weird-looking pulsating node that produces acidic plasma."
	icon_state = "fruit_greater"
	producing_chems = list(/datum/reagent/xeno_plasma/acidic)

/obj/structure/xeno/gland/catecholamine
	name = "catecholamine gland"
	desc = "A weird-looking pulsating node that produces catecholamine plasma."
	icon_state = "fruit_speed_immature"
	producing_chems = list(/datum/reagent/xeno_plasma/catecholamine)

/obj/structure/xeno/gland/adrenal
	name = "adrenal gland"
	desc = "A weird-looking pulsating node that produces adrenal plasma."
	icon_state = "fruit_speed"
	producing_chems = list(/datum/reagent/xeno_plasma/adrenal)

/obj/structure/xeno/gland/royal
	name = "royal gland"
	desc = "A weird-looking pulsating node that produces royal plasma."
	icon = 'ntf_modular/icons/cmss13/structures64x64.dmi'
	icon_state = "collector_gather"
	pixel_x = -16
	pixel_y = -16
	producing_chems = list(/datum/reagent/xeno_plasma/royal)
	production_amount = 1
