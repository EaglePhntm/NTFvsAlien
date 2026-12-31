/*
 * Cybernetic implants, built on the ordinary implant system: an implanter puts them in, they sit in a
 * limb, and the usual implant-removal surgery takes them out. On top of that, every cybernetic:
 * - is one of a kind per body (`cyber_group`: one set of eyes, one heart pump...);
 * - is knocked offline for a while by an EMP (`emp_downtime`; 0 if EMPs don't affect it);
 * - runs on its owner's food: it makes them hungrier while they use it, and stops if they starve for long;
 * - can be installed without a surgeon (`install_into`), for loadouts.
 * Subtypes put their effect in on_enable() and take it out in on_disable().
 */

/obj/item/implant/cybernetic
	name = "cybernetic implant"
	implant_flags = BENEFICIAL_IMPLANT
	w_class = WEIGHT_CLASS_SMALL
	/// Extra hunger while in use: 0.25 is 25% hungrier, 0 is off. Doesn't stack.
	var/hunger_drain = 0.25
	/// A body holds one cybernetic per group.
	var/cyber_group
	/// Limb it goes in when installed without a surgeon.
	var/install_zone = BODY_ZONE_CHEST
	/// How long an EMP knocks it offline, divided by the EMP's severity. 0: EMPs don't affect it.
	var/emp_downtime = 45 SECONDS
	/// Whether its effect is applied.
	var/online = FALSE
	/// Knocked offline for a set time, by an EMP or something like it.
	var/rebooting = FALSE
	/// How long its owner has to be starving before it stops.
	var/starve_time = 5 MINUTES
	/// When its owner started starving. 0 if they aren't.
	var/starving_since = 0
	/// Stopped because its owner starved for too long. It starts again once they've eaten.
	var/starved = FALSE

/obj/item/implant/cybernetic/get_data()
	return "<b>[name]</b><br>[desc]"

/obj/item/implant/cybernetic/try_implant(mob/living/carbon/human/target, mob/living/user)
	if(ishuman(target))
		for(var/datum/limb/limb AS in target.limbs)
			for(var/obj/item/implant/cybernetic/other in limb.implants)
				if(other.cyber_group == cyber_group)
					to_chat(user, span_warning("[target] already has [other]."))
					return FALSE
	return ..()

/// Installs it into `zone` as if an implanter were used there. TRUE on success.
/obj/item/implant/cybernetic/proc/install_into(mob/living/carbon/human/target, zone = install_zone)
	if(!ishuman(target) || !target.get_limb(zone))
		return FALSE
	var/old_zone = target.zone_selected
	target.zone_selected = zone // try_implant() reads the zone from its user.
	. = try_implant(target, target)
	target.zone_selected = old_zone

/obj/item/implant/cybernetic/implant(mob/living/carbon/human/target, mob/living/user)
	. = ..()
	if(!.)
		return
	RegisterSignal(target, COMSIG_ATOM_EMP_ACT, PROC_REF(on_owner_emp))
	set_online(TRUE)
	START_PROCESSING(SSobj, src)

/obj/item/implant/cybernetic/unimplant()
	if(implant_owner)
		UnregisterSignal(implant_owner, COMSIG_ATOM_EMP_ACT)
		set_online(FALSE)
	STOP_PROCESSING(SSobj, src)
	rebooting = FALSE
	starving_since = 0
	starved = FALSE
	return ..()

/// Whether its owner is using it right now.
/obj/item/implant/cybernetic/proc/in_use()
	return FALSE

/// Only the first one in use drains hunger, so they don't stack.
/obj/item/implant/cybernetic/proc/drains_hunger()
	var/mob/living/carbon/human/owner = implant_owner
	if(owner.stat != CONSCIOUS)
		return FALSE
	for(var/datum/limb/limb AS in owner.limbs)
		for(var/obj/item/implant/cybernetic/other in limb.implants)
			if(other.online && other.in_use())
				return other == src
	return FALSE

/obj/item/implant/cybernetic/process()
	var/mob/living/carbon/human/owner = implant_owner
	if(!istype(owner))
		return PROCESS_KILL
	if(owner.stat == DEAD || (owner.species.species_flags & ROBOTIC_LIMBS)) // Robots never go hungry.
		starving_since = 0
		return
	if(owner.nutrition > 0 && drains_hunger())
		owner.adjust_nutrition(-HUNGER_FACTOR * hunger_drain)
	if(owner.nutrition >= NUTRITION_STARVING)
		starving_since = 0
		if(starved)
			starved = FALSE
			set_online(TRUE)
		return
	if(!starving_since)
		starving_since = world.time
	if(starved || world.time < starving_since + starve_time)
		return
	starved = TRUE
	set_online(FALSE)
	to_chat(owner, span_warning("Your [name] stops working. You're starving."))

/obj/item/implant/cybernetic/proc/set_online(new_online)
	if(online == new_online || (new_online && (!implant_owner || rebooting || starved)))
		return
	online = new_online
	if(online)
		on_enable()
	else
		on_disable()

/obj/item/implant/cybernetic/proc/on_enable()
	return

/obj/item/implant/cybernetic/proc/on_disable()
	return

/obj/item/implant/cybernetic/proc/on_owner_emp(datum/source, severity)
	SIGNAL_HANDLER
	if(!emp_downtime || !online)
		return
	to_chat(implant_owner, span_warning("Your [name] shuts down with a spark!"))
	ASYNC
		shut_down(emp_downtime / max(severity, 1))

/// Takes it offline, to reboot after `downtime`.
/obj/item/implant/cybernetic/proc/shut_down(downtime, silent = FALSE)
	rebooting = TRUE
	set_online(FALSE)
	addtimer(CALLBACK(src, PROC_REF(emp_recover), silent), downtime, TIMER_UNIQUE|TIMER_OVERRIDE)

/obj/item/implant/cybernetic/proc/emp_recover(silent = FALSE)
	rebooting = FALSE
	if(!implanted || starved)
		return
	set_online(TRUE)
	if(!silent)
		to_chat(implant_owner, span_notice("Your [name] reboots."))

/obj/item/implant/cybernetic/activate()
	if(!implanted || !implant_owner || implant_owner.incapacitated())
		return FALSE
	if(!online)
		balloon_alert(implant_owner, starved ? "starving" : "offline")
		return FALSE
	return ..()

// --- Eyes ---

/obj/item/implant/cybernetic/eyes
	allowed_limbs = list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES)
	install_zone = BODY_ZONE_HEAD
	cyber_group = "eyes"

/// Eyes that put eyewear in their owner's eye slot. The eyewear does the seeing.
/obj/item/implant/cybernetic/eyes/vision
	implant_flags = BENEFICIAL_IMPLANT|GRANT_ACTIVATION_ACTION
	var/eyewear_type
	var/obj/item/clothing/glasses/cybernetic/eyewear
	/// Whether the eyewear is meant to be in. It goes back in after a reboot.
	var/deployed = TRUE
	var/flash_eye_damage = 5
	var/flash_downtime = 10 SECONDS

/obj/item/implant/cybernetic/eyes/vision/Destroy(force)
	QDEL_NULL(eyewear)
	return ..()

/obj/item/implant/cybernetic/eyes/vision/unimplant()
	. = ..()
	deployed = TRUE

/obj/item/implant/cybernetic/eyes/vision/in_use()
	return eyewear && eyewear.loc == implant_owner

/obj/item/implant/cybernetic/eyes/vision/activate()
	. = ..()
	if(!.)
		return
	if(in_use())
		retract()
		deployed = FALSE
	else
		deployed = deploy()
	playsound(implant_owner, deployed ? 'sound/items/googles_on.ogg' : 'sound/items/googles_off.ogg', 15, FALSE, SUPPRESSED_SOUND_RANGE)

/// Puts the eyewear in. FALSE if there's no free eye slot.
/obj/item/implant/cybernetic/eyes/vision/proc/deploy()
	if(in_use())
		return TRUE
	if(!eyewear)
		eyewear = new eyewear_type(src)
		RegisterSignal(eyewear, COMSIG_ITEM_DROPPED, PROC_REF(on_eyewear_dropped))
		RegisterSignal(eyewear, COMSIG_QDELETING, PROC_REF(on_eyewear_deleted))
	if(implant_owner.equip_to_slot_if_possible(eyewear, SLOT_GLASSES, warning = FALSE, override_nodrop = TRUE))
		return TRUE
	balloon_alert(implant_owner, "no free eye slot")
	return FALSE

/obj/item/implant/cybernetic/eyes/vision/proc/retract()
	if(in_use())
		implant_owner.temporarilyRemoveItemFromInventory(eyewear, TRUE)

/// However it comes off, it goes back in the implant.
/obj/item/implant/cybernetic/eyes/vision/proc/on_eyewear_dropped(datum/source)
	SIGNAL_HANDLER
	if(!QDELETED(eyewear))
		eyewear.forceMove(src)

/obj/item/implant/cybernetic/eyes/vision/proc/on_eyewear_deleted(datum/source)
	SIGNAL_HANDLER
	eyewear = null

/obj/item/implant/cybernetic/eyes/vision/on_enable()
	RegisterSignal(implant_owner, COMSIG_HUMAN_EYES_DAZZLED, PROC_REF(on_dazzled))
	if(deployed)
		deployed = deploy()

/obj/item/implant/cybernetic/eyes/vision/on_disable()
	UnregisterSignal(implant_owner, COMSIG_HUMAN_EYES_DAZZLED)
	retract()

/obj/item/implant/cybernetic/eyes/vision/proc/on_dazzled(mob/living/carbon/human/source, flashed)
	SIGNAL_HANDLER
	if(!in_use() || source.stat == DEAD)
		return
	ASYNC
		shut_down(flash_downtime, TRUE)
	if(flashed)
		var/datum/internal_organ/eyes/eyes = source.get_organ_slot(ORGAN_SLOT_EYES)
		eyes?.take_damage(flash_eye_damage, TRUE)

/obj/item/implant/cybernetic/eyes/vision/meson
	name = "meson optics"
	desc = "Replacement eyes with a built-in meson scanner."
	action_type = /datum/action/item_action/implant/meson
	eyewear_type = /obj/item/clothing/glasses/cybernetic/meson

/obj/item/implant/cybernetic/eyes/vision/night
	name = "low-light optics"
	desc = "A pair of low-light optical lenses, implanted into the user's forehead. While completely inferior to most external night-vision granting devices, these require no external power source and are built entirely into the user's body."
	action_type = /datum/action/item_action/implant/low_light
	eyewear_type = /obj/item/clothing/glasses/cybernetic/low_light

/datum/action/item_action/implant/meson
	action_icon = 'icons/obj/clothing/glasses.dmi'
	action_icon_state = "meson"
	use_obj_appeareance = FALSE

/datum/action/item_action/implant/low_light
	action_icon = 'ntf_modular/icons/obj/clothing/low_light_eyepiece.dmi'
	action_icon_state = "low_light_eyepiece"
	use_obj_appeareance = FALSE

/// Eyewear deployed by an implant. Only the implant can take it out.
/obj/item/clothing/glasses/cybernetic
	item_state_worn = TRUE
	inventory_flags = NONE
	armor_protection_flags = NONE
	resistance_flags = RESIST_ALL
	eye_protection = -1
	prescription = TRUE

/obj/item/clothing/glasses/cybernetic/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, ABSTRACT_ITEM_TRAIT)

/obj/item/clothing/glasses/cybernetic/meson
	name = "meson eyepiece"
	desc = "Part of a meson optics implant."
	icon_state = "meson"
	worn_icon_state = "meson"
	vision_flags = SEE_TURFS

/obj/item/clothing/glasses/cybernetic/low_light
	name = "low-light eyepiece"
	desc = "Part of a low-light optics implant."
	icon = 'ntf_modular/icons/obj/clothing/low_light_eyepiece.dmi'
	icon_state = "low_light_eyepiece"
	worn_icon_state = "night"
	color_cutoffs = list(5, 15, 5) // Real goggles: 10, 30, 10.

/obj/item/clothing/glasses/cybernetic/low_light/equipped(mob/user, slot)
	. = ..()
	if(slot != SLOT_GLASSES)
		return
	user.overlay_fullscreen("low_light_glow", /atom/movable/screen/fullscreen/low_light_glow)
	user.overlay_fullscreen("low_light_glow_add", /atom/movable/screen/fullscreen/low_light_glow/add)

/obj/item/clothing/glasses/cybernetic/low_light/unequipped(mob/unequipper, slot)
	. = ..()
	unequipper.clear_fullscreen("low_light_glow", 0)
	unequipper.clear_fullscreen("low_light_glow_add", 0)

/// Brightens the tiles nearby. One layer takes the glow away and the other adds it back, so what's already lit stays the same.
/atom/movable/screen/fullscreen/low_light_glow
	icon = 'ntf_modular/icons/mob/screen/full/low_light_optics.dmi'
	icon_state = "glow"
	color = "#143D14" // 8, 24, 8 percent.
	plane = LIGHTING_PLANE
	layer = LIGHTING_ABOVE_ALL + 2
	blend_mode = BLEND_SUBTRACT

/atom/movable/screen/fullscreen/low_light_glow/add
	layer = LIGHTING_ABOVE_ALL + 3
	blend_mode = BLEND_ADD

/// Not stretched to a wider view, as its range is in tiles.
/atom/movable/screen/fullscreen/low_light_glow/update_for_view(client_view)
	fs_view = client_view

/mob/living/carbon/human/flash_act(intensity = 1, bypass_checks, type = /atom/movable/screen/fullscreen/flash, duration = 40)
	. = ..()
	if(.)
		SEND_SIGNAL(src, COMSIG_HUMAN_EYES_DAZZLED, TRUE)

/obj/item/eyecheck(mob/user)
	. = ..()
	if(ishuman(user) && user.get_eye_protection() < 1)
		SEND_SIGNAL(user, COMSIG_HUMAN_EYES_DAZZLED, FALSE)

/// The eye organ counts as robotic: full protection from welding and flashes, but EMPs damage it.
/obj/item/implant/cybernetic/eyes/welding
	name = "flash-hardened optics"
	desc = "Replacement eyes with polarising lenses that shut out welding arcs and flashes. EMPs damage them."
	emp_downtime = 0
	var/datum/internal_organ/eyes/hardened
	var/old_robotic

/obj/item/implant/cybernetic/eyes/welding/on_enable()
	var/mob/living/carbon/human/owner = implant_owner
	hardened = owner.get_organ_slot(ORGAN_SLOT_EYES)
	if(hardened)
		old_robotic = hardened.robotic
		hardened.robotic = ORGAN_ROBOT

/obj/item/implant/cybernetic/eyes/welding/on_disable()
	if(hardened)
		hardened.robotic = old_robotic
		hardened = null

// --- Limbs ---

/obj/item/implant/cybernetic/legs
	name = "leg actuators"
	desc = "Advanced electric actuators, supplemanted with synthetic muscles, implanted directly into the bone, designed to enhance the user's fitness level when attached to both legs."
	allowed_limbs = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	install_zone = BODY_ZONE_R_LEG
	cyber_group = "legs"
	/// Change to movement delay (negative is faster).
	var/speed_bonus = -0.15

/// Walking or running on their own legs.
/obj/item/implant/cybernetic/legs/in_use()
	var/mob/living/carbon/human/owner = implant_owner
	return world.time - owner.last_move_time < 2 SECONDS && !owner.pulledby && !owner.buckled && !owner.lying_angle && !owner.throwing

/obj/item/implant/cybernetic/legs/on_enable()
	implant_owner.add_movespeed_modifier(type, multiplicative_slowdown = speed_bonus)

/obj/item/implant/cybernetic/legs/on_disable()
	implant_owner.remove_movespeed_modifier(type)

/obj/item/implant/cybernetic/knuckles
	name = "reinforced knuckle plating"
	desc = "A subdermal composite frame, attached to the user's knuckles and wrist, increasing punch damage."
	allowed_limbs = list(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
	install_zone = BODY_ZONE_PRECISE_R_HAND
	cyber_group = "knuckles"
	emp_downtime = 0
	var/damage_bonus = 6
	/// When its owner last threw a punch.
	var/last_punch = -INFINITY

/obj/item/implant/cybernetic/knuckles/in_use()
	return world.time - last_punch < 2 SECONDS

/obj/item/implant/cybernetic/knuckles/on_enable()
	implant_owner.melee_damage += damage_bonus
	RegisterSignal(implant_owner, COMSIG_HUMAN_MELEE_UNARMED_ATTACK, PROC_REF(on_unarmed_attack))

/obj/item/implant/cybernetic/knuckles/on_disable()
	implant_owner.melee_damage -= damage_bonus
	UnregisterSignal(implant_owner, COMSIG_HUMAN_MELEE_UNARMED_ATTACK)
	last_punch = -INFINITY

/obj/item/implant/cybernetic/knuckles/proc/on_unarmed_attack(mob/living/carbon/human/source, atom/target)
	SIGNAL_HANDLER
	if(isliving(target) && source.a_intent == INTENT_HARM)
		last_punch = world.time

/// Deploys pry jaws into the arm's hand, which force airlocks open.
/obj/item/implant/cybernetic/pry_arm
	name = "hydraulic pry arm"
	desc = "A bulky electro-hydraulic circuit, somehow fitting over the user's arms as a brace."
	implant_flags = BENEFICIAL_IMPLANT|GRANT_ACTIVATION_ACTION
	allowed_limbs = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
	install_zone = BODY_ZONE_R_ARM
	cyber_group = "pry_arm"
	var/obj/item/tool/crowbar/hydraulic_jaws/jaws

/obj/item/implant/cybernetic/pry_arm/Initialize(mapload)
	. = ..()
	jaws = new(src)

/obj/item/implant/cybernetic/pry_arm/Destroy(force)
	retract()
	QDEL_NULL(jaws)
	return ..()

/obj/item/implant/cybernetic/pry_arm/in_use()
	return jaws && jaws.loc == implant_owner

/obj/item/implant/cybernetic/pry_arm/activate()
	if(!..())
		return FALSE
	if(QDELETED(jaws))
		jaws = new(src)
	if(jaws.loc != src)
		retract()
		playsound(implant_owner, 'sound/machines/hydraulics_1.ogg', 25, TRUE)
		return TRUE

	var/mob/living/carbon/human/wearer = implant_owner
	var/left_arm = part?.body_part == ARM_LEFT
	var/datum/limb/hand_limb = wearer.get_limb(left_arm ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
	if(!part?.is_usable() || part.is_broken() || !hand_limb?.is_usable() || hand_limb.is_broken())
		balloon_alert(wearer, "arm can't grip")
		return FALSE
	if(!wearer.put_in_hand(jaws, left_arm ? 1 : 2))
		balloon_alert(implant_owner, "hand is full")
		return FALSE

	RegisterSignal(jaws, COMSIG_ITEM_DROPPED, PROC_REF(retract))
	playsound(wearer, 'sound/machines/hydraulics_1.ogg', 25, TRUE)
	return TRUE

/obj/item/implant/cybernetic/pry_arm/on_enable()
	RegisterSignal(implant_owner, COMSIG_MOB_STAT_CHANGED, PROC_REF(on_stat_changed))
	RegisterSignal(implant_owner, COMSIG_HUMAN_LIMB_FRACTURED, PROC_REF(on_limb_fractured))

/obj/item/implant/cybernetic/pry_arm/on_disable()
	UnregisterSignal(implant_owner, list(COMSIG_MOB_STAT_CHANGED, COMSIG_HUMAN_LIMB_FRACTURED))
	retract()

/obj/item/implant/cybernetic/pry_arm/proc/on_stat_changed(mob/living/source, old_stat, new_stat)
	SIGNAL_HANDLER
	if(new_stat != CONSCIOUS)
		retract()

/obj/item/implant/cybernetic/pry_arm/proc/on_limb_fractured(mob/living/carbon/human/source, datum/limb/limb)
	SIGNAL_HANDLER
	if(limb == part || limb?.parent == part)
		retract()

/obj/item/implant/cybernetic/pry_arm/proc/retract()
	SIGNAL_HANDLER
	if(QDELETED(jaws) || jaws.loc == src)
		return
	UnregisterSignal(jaws, COMSIG_ITEM_DROPPED)
	if(ismob(jaws.loc))
		var/mob/holder = jaws.loc
		holder.transferItemToLoc(jaws, src, TRUE)
	else
		jaws.forceMove(src)

/obj/item/tool/crowbar/hydraulic_jaws
	name = "hydraulic pry jaws"
	desc = "A hydraulic prying wedge, mounted to one's arm."
	pry_capable = IS_PRY_CAPABLE_FORCE // Airlocks leave forced prying to us.
	force = 12

/obj/item/tool/crowbar/hydraulic_jaws/melee_attack_chain(mob/user, atom/target, params, rightclick)
	if(istype(target, /obj/machinery/door/airlock) && target.density)
		force_airlock(target, user)
		return TRUE
	return ..()

/// Opens a closed airlock: in a second if unpowered, in six if powered. Bolts and welds stop it.
/obj/item/tool/crowbar/hydraulic_jaws/proc/force_airlock(obj/machinery/door/airlock/door, mob/user)
	if(door.operating || user.do_actions)
		return
	if(door.locked || door.welded)
		balloon_alert(user, door.locked ? "bolted" : "welded shut")
		return
	user.visible_message(span_warning("[user] forces [door] with hydraulic jaws."), span_notice("You start forcing [door]..."))
	playsound(door, 'sound/machines/hydraulics_1.ogg', 30, TRUE)
	if(!do_after(user, door.hasPower() ? 6 SECONDS : 1 SECONDS, TRUE, door, BUSY_ICON_HOSTILE))
		return
	if(door.density && !door.operating && !door.locked && !door.welded)
		playsound(door, 'sound/effects/metal_creaking.ogg', 30, TRUE)
		door.open(TRUE)

// --- Chest ---

/obj/item/implant/cybernetic/heart
	name = "trauma response pump"
	desc = "A biologically powered implant that detects when the user is unconscious or has sustained a life threatening amount of trauma, releasing stabilizing medicines into the bloodstream. This appears to be an older model, there are some warning labels printed on the side."
	allowed_limbs = list(BODY_ZONE_CHEST)
	cyber_group = "heart"
	/// Reagent type -> units in one dose.
	var/list/dose = list(
		/datum/reagent/medicine/crude/inaprovaline = 10,
		/datum/reagent/medicine/crude/tricordrazine = 10,
		/datum/reagent/medicine/crude/tramadol = 10,
	)
	/// How long the reservoir takes to refill after a dose.
	var/refill_time = 3 MINUTES
	/// Food each dose costs, once.
	var/dose_hunger = 5
	/// Pain (shock stage) that sets it off. 100 is where pain starts slowing you down.
	var/pain_threshold = 100
	COOLDOWN_DECLARE(refill_cooldown)

/obj/item/implant/cybernetic/heart/on_enable()
	RegisterSignal(implant_owner, COMSIG_MOB_STAT_CHANGED, PROC_REF(on_stat_changed))
	RegisterSignal(implant_owner, COMSIG_MOB_SHOCK_STAGE_CHANGED, PROC_REF(on_pain_changed))

/obj/item/implant/cybernetic/heart/on_disable()
	UnregisterSignal(implant_owner, list(COMSIG_MOB_STAT_CHANGED, COMSIG_MOB_SHOCK_STAGE_CHANGED))

/obj/item/implant/cybernetic/heart/proc/on_stat_changed(mob/living/source, old_stat, new_stat)
	SIGNAL_HANDLER
	if(new_stat == UNCONSCIOUS && source.health <= source.health_threshold_crit)
		inject()

/obj/item/implant/cybernetic/heart/proc/on_pain_changed(mob/living/carbon/source, shock_stage)
	SIGNAL_HANDLER
	if(shock_stage >= pain_threshold && source.stat != DEAD)
		inject()

/// Injects a dose if the reservoir is full.
/obj/item/implant/cybernetic/heart/proc/inject()
	if(!online || !COOLDOWN_FINISHED(src, refill_cooldown) || implant_owner.stat == DEAD)
		return
	COOLDOWN_START(src, refill_cooldown, refill_time)
	for(var/reagent_type in dose)
		implant_owner.reagents.add_reagent(reagent_type, dose[reagent_type])
	var/mob/living/carbon/human/owner = implant_owner
	if(!(owner.species.species_flags & ROBOTIC_LIMBS))
		owner.adjust_nutrition(-dose_hunger)
	to_chat(implant_owner, span_notice("You feel a cold rush as your [name] empties into your blood."))
	playsound(implant_owner, 'sound/items/hypospray.ogg', 25, TRUE)

/datum/reagent/medicine/crude
	name = ""
	can_synth = FALSE
	overdose_threshold = REAGENTS_OVERDOSE
	overdose_crit_threshold = REAGENTS_OVERDOSE_CRITICAL
	reagent_ui_priority = REAGENT_UI_BKTT
	var/tremor_threshold = 18

/datum/reagent/medicine/crude/on_mob_life(mob/living/L, metabolism)
	var/total = 0
	for(var/datum/reagent/medicine/crude/drug in holder.reagent_list)
		total += drug.volume
	if(total > tremor_threshold)
		L.jitter(5)
		if(prob(15))
			L.do_jitter_animation(300)
	return ..()

/datum/reagent/medicine/crude/overdose_crit_process(mob/living/L, metabolism)
	L.apply_damage(3*effect_str, TOX)

/// Stops suffocation for longer than the real thing, but does little else.
/datum/reagent/medicine/crude/inaprovaline
	name = "synthesized inaprovaline"
	description = "A variant of inaprovaline, normally released by early-model cybernetic trauma pumps."
	color = COLOR_REAGENT_INAPROVALINE
	custom_metabolism = REAGENTS_METABOLISM * 0.4
	trait_flags = TACHYCARDIC

/datum/reagent/medicine/crude/inaprovaline/on_mob_add(mob/living/L, metabolism)
	ADD_TRAIT(L, TRAIT_IGNORE_SUFFOCATION, REAGENT_TRAIT(src))
	return ..()

/datum/reagent/medicine/crude/inaprovaline/on_mob_delete(mob/living/L, metabolism)
	REMOVE_TRAIT(L, TRAIT_IGNORE_SUFFOCATION, REAGENT_TRAIT(src))
	return ..()

/datum/reagent/medicine/crude/inaprovaline/on_mob_life(mob/living/L, metabolism)
	L.reagent_shock_modifier += PAIN_REDUCTION_VERY_LIGHT
	L.adjustOxyLoss(-4*effect_str)
	return ..()

/datum/reagent/medicine/crude/inaprovaline/overdose_process(mob/living/L, metabolism)
	L.apply_damage(effect_str, TOX)

/// Heals less than the real thing, and adds toxins.
/datum/reagent/medicine/crude/tricordrazine
	name = "synthesized tricordrazine"
	description = "A variant of tricordrazine, normally released by early-model cybernetic trauma pumps."
	color = COLOR_REAGENT_TRICORDRAZINE
	purge_list = list(/datum/reagent/medicine/ryetalyn)
	purge_rate = 1
	taste_description = "grossness"

/datum/reagent/medicine/crude/tricordrazine/on_mob_life(mob/living/L, metabolism)
	L.adjustOxyLoss(-0.5*effect_str)
	L.heal_overall_damage(0.5*effect_str, 0.5*effect_str)
	L.apply_damage(0.2*effect_str, TOX)
	return ..()

/datum/reagent/medicine/crude/tricordrazine/overdose_process(mob/living/L, metabolism)
	L.apply_damage(effect_str, TOX)

/// As strong as paracetamol, and it wears on the liver.
/datum/reagent/medicine/crude/tramadol
	name = "synthesized tramadol"
	description = "A variant of tramadol, normally released by early-model cybernetic trauma pumps."
	color = COLOR_REAGENT_TRAMADOL
	custom_metabolism = REAGENTS_METABOLISM * 0.5
	/// Per life tick. About 7 from a full dose.
	var/liver_damage = 0.07

/datum/reagent/medicine/crude/tramadol/on_mob_life(mob/living/L, metabolism)
	if(!L.reagents.has_reagent(/datum/reagent/medicine/tramadol)) // It's the same drug, so it adds nothing to the real thing.
		L.reagent_pain_modifier += PAIN_REDUCTION_HEAVY
	wear_liver(L, liver_damage*effect_str)
	return ..()

/datum/reagent/medicine/crude/tramadol/overdose_process(mob/living/L, metabolism)
	L.apply_damage(effect_str, OXY)
	wear_liver(L, 0.3*effect_str)

/datum/reagent/medicine/crude/tramadol/proc/wear_liver(mob/living/L, amount)
	if(!ishuman(L))
		return
	var/mob/living/carbon/human/H = L
	var/datum/internal_organ/liver/liver = H.get_organ_slot(ORGAN_SLOT_LIVER)
	liver?.take_damage(amount, TRUE)

// --- Implanters (named here, not at runtime, so R&D's design list can read the name) ---

/obj/item/implanter/cybernetic
	desc = "A miniaturised autosurgeon, which is expended upon use."

/obj/item/implanter/cybernetic/meson_eyes
	name = "implanter (meson optics)"
	imp = /obj/item/implant/cybernetic/eyes/vision/meson

/obj/item/implanter/cybernetic/night_eyes
	name = "implanter (low-light optics)"
	imp = /obj/item/implant/cybernetic/eyes/vision/night

/obj/item/implanter/cybernetic/welding_eyes
	name = "implanter (flash-hardened optics)"
	imp = /obj/item/implant/cybernetic/eyes/welding

/obj/item/implanter/cybernetic/legs
	name = "implanter (hydraulic leg actuators)"
	imp = /obj/item/implant/cybernetic/legs

/obj/item/implanter/cybernetic/knuckles
	name = "implanter (reinforced knuckle plating)"
	imp = /obj/item/implant/cybernetic/knuckles

/obj/item/implanter/cybernetic/pry_arm
	name = "implanter (hydraulic pry arm)"
	imp = /obj/item/implant/cybernetic/pry_arm

/obj/item/implanter/cybernetic/heart
	name = "implanter (trauma response pump)"
	imp = /obj/item/implant/cybernetic/heart
