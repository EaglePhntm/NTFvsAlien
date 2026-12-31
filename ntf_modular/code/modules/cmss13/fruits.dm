/**
 * CM-SS13's Gardener fruit that ours has no match for. Its greater and plasma fruit are our life and power fruit.
 * Ported from CM-SS13, code/modules/cm_aliens/structures/fruit.dm (AGPL v3).
 */
/obj/structure/xeno/plant/lesser_fruit
	name = "lesser fruit"
	desc = "A strange green-ish fruit-looking thing."
	icon_state = "fruit_lesser_immature"
	mature_icon_state = "fruit_lesser"
	maturation_time = 45 SECONDS

/obj/structure/xeno/plant/lesser_fruit/on_use(mob/user)
	if(!isxeno(user))
		deconstruct(FALSE)
		return TRUE
	var/mob/living/carbon/xenomorph/eater = user
	var/heal_amount = 75
	HEAL_XENO_DAMAGE(eater, heal_amount, FALSE)
	eater.updatehealth()
	to_chat(eater, span_xenonotice("We recover a bit from our injuries."))
	return ..()

/obj/structure/xeno/plant/unstable_fruit
	name = "unstable fruit"
	desc = "A strange turquoise fruit-looking thing."
	icon_state = "fruit_unstable_immature"
	mature_icon_state = "fruit_unstable"

/obj/structure/xeno/plant/unstable_fruit/on_use(mob/user)
	if(!isxeno(user))
		deconstruct(FALSE)
		return TRUE
	var/mob/living/carbon/xenomorph/eater = user
	eater.adjustOverheal(min(200, eater.maxHealth * 0.3))
	eater.apply_status_effect(/datum/status_effect/fruit_regeneration)
	to_chat(eater, span_xenonotice("We feel our defense being bolstered, and begin to slowly regenerate."))
	return ..()

/// Heals 75 over 15 seconds
/datum/status_effect/fruit_regeneration
	id = "fruit_regeneration"
	duration = 15 SECONDS
	tick_interval = 1 SECONDS
	alert_type = null

/datum/status_effect/fruit_regeneration/tick(delta_time)
	var/mob/living/carbon/xenomorph/eater = owner
	if(!istype(eater) || eater.stat == DEAD)
		return
	var/heal_amount = 5
	HEAL_XENO_DAMAGE(eater, heal_amount, FALSE)
	eater.updatehealth()

/obj/structure/xeno/plant/spore_fruit
	name = "spore fruit"
	desc = "A strange bonsai-tree looking thing, with three small orange glowing sacs, hanging on the weird branches."
	icon_state = "fruit_spore_immature"
	mature_icon_state = "fruit_spore"

/obj/structure/xeno/plant/spore_fruit/on_use(mob/user)
	if(!isxeno(user))
		deconstruct(FALSE)
		return TRUE
	var/mob/living/carbon/xenomorph/eater = user
	eater.apply_status_effect(/datum/status_effect/spore_frenzy)
	to_chat(eater, span_xenonotice("We feel a frenzy coming onto us! Our abilities will cool off faster as we slash!"))
	return ..()

/// Each slash takes 5% off the cooldown of the next ability, up to 25%
/datum/status_effect/spore_frenzy
	id = "spore_frenzy"
	duration = 90 SECONDS
	alert_type = null
	var/cooldown_reduction = 0

/datum/status_effect/spore_frenzy/on_apply()
	RegisterSignal(owner, COMSIG_XENOMORPH_POSTATTACK_LIVING, PROC_REF(on_slash))
	return ..()

/datum/status_effect/spore_frenzy/on_remove()
	UnregisterSignal(owner, COMSIG_XENOMORPH_POSTATTACK_LIVING)
	return ..()

/datum/status_effect/spore_frenzy/proc/on_slash()
	SIGNAL_HANDLER
	cooldown_reduction = min(cooldown_reduction + 0.05, 0.25)

/datum/action/ability/add_cooldown(cooldown_override = 0)
	var/mob/living/living_owner = owner
	var/datum/status_effect/spore_frenzy/frenzy = istype(living_owner) ? living_owner.has_status_effect(/datum/status_effect/spore_frenzy) : null
	if(!frenzy || !frenzy.cooldown_reduction || cooldown_timer)
		return ..()
	var/cooldown_length = cooldown_override || get_cooldown()
	if(cooldown_length <= 0) // Nothing to shorten, so keep it for an ability that needs it.
		return ..()
	cooldown_length *= 1 - frenzy.cooldown_reduction
	frenzy.cooldown_reduction = 0
	return ..(cooldown_length)

/obj/structure/xeno/plant/speed_fruit
	name = "speed fruit"
	desc = "A strange purplish fruit-looking thing."
	icon_state = "fruit_speed_immature"
	mature_icon_state = "fruit_speed"

/obj/structure/xeno/plant/speed_fruit/on_use(mob/user)
	if(!isxeno(user))
		deconstruct(FALSE)
		return TRUE
	var/mob/living/carbon/xenomorph/eater = user
	eater.add_movespeed_modifier("speed_fruit", TRUE, 0, NONE, TRUE, -0.4)
	addtimer(CALLBACK(eater, TYPE_PROC_REF(/mob, remove_movespeed_modifier), "speed_fruit"), 15 SECONDS, TIMER_UNIQUE|TIMER_OVERRIDE)
	to_chat(eater, span_xenonotice("[src] invigorates us to move faster!"))
	return ..()

GLOBAL_LIST_INIT(cm_fruits, list(
	/obj/structure/xeno/plant/lesser_fruit,
	/obj/structure/xeno/plant/unstable_fruit,
	/obj/structure/xeno/plant/spore_fruit,
	/obj/structure/xeno/plant/speed_fruit,
))

/datum/action/ability/xeno_action/sow/New(Target)
	. = ..()
	if(!is_cm_hive_allowed())
		return
	for(var/obj/structure/xeno/plant/fruit_type AS in GLOB.cm_fruits)
		if(fruit_type in GLOB.plant_type_list)
			continue
		GLOB.plant_type_list += fruit_type
		GLOB.plant_images_list[initial(fruit_type.name)] = image('ntf_modular/icons/cmss13/plants.dmi', icon_state = initial(fruit_type.mature_icon_state))

/datum/action/ability/xeno_action/sow/update_button_icon()
	. = ..()
	if(QDELETED(xeno_owner) || QDELETED(button))
		return
	if(!(initial(xeno_owner.selected_plant.name) in icon_states('icons/Xeno/actions/construction.dmi')))
		button.overlays += image('ntf_modular/icons/cmss13/plants.dmi', button, initial(xeno_owner.selected_plant.mature_icon_state))
