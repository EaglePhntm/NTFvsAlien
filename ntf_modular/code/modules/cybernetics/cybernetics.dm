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
	/// Extra hunger while in use: 0.25 is 25% hungrier than standing still, 0 turns it off. Several in use at once cost no more than one.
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

/// Whether its owner is using it right now. Always worked out from scratch, so that extra hunger can't outlast the use.
/obj/item/implant/cybernetic/proc/in_use()
	return FALSE

/// Whether this is the one that costs its owner extra hunger this tick. Only the first in use does, so they can't add up.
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
	if(!online)
		balloon_alert(implant_owner, starved ? "starving" : "offline")
		return FALSE
	return ..()

// --- Eyes ---

/obj/item/implant/cybernetic/eyes
	allowed_limbs = list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES)
	install_zone = BODY_ZONE_HEAD
	cyber_group = "eyes"

/// Eyes with a vision mode, switched with an action button. Subtypes add it in add_vision().
/obj/item/implant/cybernetic/eyes/vision
	implant_flags = BENEFICIAL_IMPLANT|GRANT_ACTIVATION_ACTION
	var/vision_on = TRUE

/obj/item/implant/cybernetic/eyes/vision/in_use()
	return vision_on

/obj/item/implant/cybernetic/eyes/vision/activate()
	. = ..()
	if(!.)
		return
	vision_on = !vision_on
	balloon_alert(implant_owner, vision_on ? "vision on" : "vision off")
	implant_owner.update_sight()

/obj/item/implant/cybernetic/eyes/vision/on_enable()
	RegisterSignal(implant_owner, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(apply_vision))
	implant_owner.update_sight()

/obj/item/implant/cybernetic/eyes/vision/on_disable()
	UnregisterSignal(implant_owner, COMSIG_MOB_UPDATE_SIGHT)
	implant_owner.update_sight()

/// Sight updates send this after glasses are applied and before lighting is.
/obj/item/implant/cybernetic/eyes/vision/proc/apply_vision(mob/living/carbon/human/source)
	SIGNAL_HANDLER
	if(vision_on && source.stat != DEAD)
		add_vision(source)

/obj/item/implant/cybernetic/eyes/vision/proc/add_vision(mob/living/carbon/human/source)
	return

/obj/item/implant/cybernetic/eyes/vision/meson
	name = "meson optics"
	desc = "Replacement eyes with a built-in meson scanner."

/obj/item/implant/cybernetic/eyes/vision/meson/add_vision(mob/living/carbon/human/source)
	source.set_sight(source.sight | SEE_TURFS)

/**
 * Night vision without the battery, noise or static of real goggles, so it's worse than them elsewhere:
 * it's dimmer and fades with distance, its eyepiece fills the eye slot, and bright light overloads it while it's switched on.
 */
/obj/item/implant/cybernetic/eyes/vision/night
	name = "low-light optics"
	desc = "Replacement eyes that amplify faint light at short range. Their eyepiece needs an eye slot with no other eyewear in it to deploy, and while they're switched on, bright flashes overload them and burn the eyes behind them."
	action_type = /datum/action/item_action/implant/low_light
	/// Light level (percent of red, green, blue) that darkness is raised to at any distance. BE-47 goggles: 10, 30, 10.
	var/list/far_cutoffs = list(5, 15, 5)
	/// The same for nearby tiles. Fades out to far_cutoffs between about 4 and 7 tiles away.
	var/near_color = "#143D14" // 8, 24, 8 percent.
	/// Eye damage from being flashed, on top of what the flash itself does.
	var/flash_eye_damage = 5
	/// How long a flash or an unshielded welding arc knocks it offline.
	var/flash_downtime = 10 SECONDS
	/// Fills the owner's eye slot. The optics only work while it's in.
	var/obj/item/clothing/glasses/low_light_eyepiece/eyepiece

/obj/item/implant/cybernetic/eyes/vision/night/unimplant()
	. = ..()
	QDEL_NULL(eyepiece)

/// Deploys the eyepiece if the owner has a free eye slot for it. TRUE if it's in place.
/obj/item/implant/cybernetic/eyes/vision/night/proc/fit_eyepiece()
	if(eyepiece)
		return TRUE
	var/obj/item/clothing/glasses/low_light_eyepiece/new_eyepiece = new(implant_owner)
	if(!implant_owner.equip_to_slot_or_del(new_eyepiece, SLOT_GLASSES, override_nodrop = TRUE))
		return FALSE
	eyepiece = new_eyepiece
	RegisterSignal(eyepiece, COMSIG_QDELETING, PROC_REF(on_eyepiece_lost))
	return TRUE

/obj/item/implant/cybernetic/eyes/vision/night/proc/on_eyepiece_lost(datum/source)
	SIGNAL_HANDLER
	eyepiece = null
	implant_owner?.update_sight()

/obj/item/implant/cybernetic/eyes/vision/night/activate()
	if(!online || eyepiece || implant_owner.incapacitated())
		. = ..()
		update_sensitivity()
		return
	// Not deployed yet, or something took it out: deploy it instead of switching the vision off.
	if(!fit_eyepiece())
		balloon_alert(implant_owner, "no free eye slot")
		return FALSE
	vision_on = TRUE
	update_sensitivity()
	implant_owner.update_sight()
	return TRUE

/// Amplifying light makes the eyes more sensitive to it, so they only are while the vision is on.
/obj/item/implant/cybernetic/eyes/vision/night/proc/update_sensitivity()
	eyepiece?.eye_protection = (online && vision_on) ? -1 : 0

/obj/item/implant/cybernetic/eyes/vision/night/on_enable()
	if(!fit_eyepiece())
		balloon_alert(implant_owner, "no free eye slot")
	update_sensitivity()
	RegisterSignal(implant_owner, COMSIG_HUMAN_EYES_DAZZLED, PROC_REF(on_dazzled))
	return ..()

/obj/item/implant/cybernetic/eyes/vision/night/on_disable()
	UnregisterSignal(implant_owner, COMSIG_HUMAN_EYES_DAZZLED)
	. = ..()
	update_sensitivity()
	clear_glow(implant_owner)

/obj/item/implant/cybernetic/eyes/vision/night/apply_vision(mob/living/carbon/human/source)
	if(eyepiece && vision_on && source.stat != DEAD)
		add_vision(source)
	else
		clear_glow(source)

/obj/item/implant/cybernetic/eyes/vision/night/in_use()
	return ..() && eyepiece

/obj/item/implant/cybernetic/eyes/vision/night/add_vision(mob/living/carbon/human/source)
	var/list/current = source.lighting_color_cutoffs || list(0, 0, 0)
	var/list/raised = list()
	for(var/i in 1 to 3)
		raised += max(current[i], far_cutoffs[i])
	source.lighting_color_cutoffs = raised
	// Taking the glow away and adding it back raises darkness to it without brightening what's already lit.
	for(var/screen_type in list(/atom/movable/screen/fullscreen/low_light_glow, /atom/movable/screen/fullscreen/low_light_glow/add))
		var/atom/movable/screen/glow = source.overlay_fullscreen("[screen_type]", screen_type)
		glow.color = near_color

/obj/item/implant/cybernetic/eyes/vision/night/proc/clear_glow(mob/living/carbon/human/source)
	source.clear_fullscreen("[/atom/movable/screen/fullscreen/low_light_glow]", 0)
	source.clear_fullscreen("[/atom/movable/screen/fullscreen/low_light_glow/add]", 0)

/// Bright light overloads the optics. While they're offline or switched off, it does nothing extra.
/obj/item/implant/cybernetic/eyes/vision/night/proc/on_dazzled(mob/living/carbon/human/source, flashed)
	SIGNAL_HANDLER
	if(!eyepiece || !vision_on || source.stat == DEAD)
		return
	shut_down(flash_downtime, TRUE) // Silent: the flash itself, or the welding pain message, already says why.
	if(flashed)
		var/datum/internal_organ/eyes/eyes = source.get_organ_slot(ORGAN_SLOT_EYES)
		eyes?.take_damage(flash_eye_damage, TRUE)

/datum/action/item_action/implant/low_light
	action_icon = 'ntf_modular/icons/obj/clothing/low_light_eyepiece.dmi'
	action_icon_state = "low_light_eyepiece"
	use_obj_appeareance = FALSE

/// The part of the low-light optics that fills the eye slot. It isn't eyewear, so it covers and protects nothing.
/obj/item/clothing/glasses/low_light_eyepiece
	name = "low-light eyepiece"
	desc = "The outer lenses of a pair of low-light optics. They're part of the implant, and won't come off without surgery."
	icon = 'ntf_modular/icons/obj/clothing/low_light_eyepiece.dmi'
	icon_state = "low_light_eyepiece"
	worn_icon_state = "night"
	item_state_worn = TRUE
	item_flags = DELONDROP
	inventory_flags = NONE
	armor_protection_flags = NONE
	resistance_flags = RESIST_ALL
	prescription = TRUE // Replacement eyes, so the owner's own eyesight doesn't matter.

/obj/item/clothing/glasses/low_light_eyepiece/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, ABSTRACT_ITEM_TRAIT)

/// The short-range part of the low-light optics' vision. Drawn over the lighting, after everyone's faint glow around themselves.
/atom/movable/screen/fullscreen/low_light_glow
	icon = 'ntf_modular/icons/mob/screen/full/low_light_optics.dmi'
	icon_state = "glow"
	plane = LIGHTING_PLANE
	layer = LIGHTING_ABOVE_ALL + 2
	blend_mode = BLEND_SUBTRACT

/atom/movable/screen/fullscreen/low_light_glow/add
	layer = LIGHTING_ABOVE_ALL + 3
	blend_mode = BLEND_ADD

/// Its range is in tiles, so unlike other fullscreens it isn't stretched to a wider view.
/atom/movable/screen/fullscreen/low_light_glow/update_for_view(client_view)
	fs_view = client_view

/mob/living/carbon/human/flash_act(intensity = 1, bypass_checks, type = /atom/movable/screen/fullscreen/flash, duration = 40)
	. = ..()
	if(.)
		SEND_SIGNAL(src, COMSIG_HUMAN_EYES_DAZZLED, TRUE)

/// Welding with nothing over your eyes dazzles too. It has already done its own eye damage.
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
	QDEL_NULL(jaws)
	return ..()

/obj/item/implant/cybernetic/pry_arm/in_use()
	return jaws && jaws.loc == implant_owner

/obj/item/implant/cybernetic/pry_arm/activate()
	. = ..()
	if(!.)
		return
	if(jaws.loc != src)
		retract()
	else if(part.name == BODY_ZONE_L_ARM ? implant_owner.put_in_l_hand(jaws) : implant_owner.put_in_r_hand(jaws))
		RegisterSignal(jaws, COMSIG_ITEM_DROPPED, PROC_REF(retract))
		playsound(implant_owner, 'sound/machines/hydraulics_1.ogg', 25, TRUE)
	else if(implant_owner.l_hand == jaws || implant_owner.r_hand == jaws)
		retract()
		playsound(implant_owner, 'sound/machines/hydraulics_1.ogg', 25, TRUE)
	else
		balloon_alert(implant_owner, "hand is full")

/obj/item/implant/cybernetic/pry_arm/on_disable()
	retract()

/obj/item/implant/cybernetic/pry_arm/proc/retract()
	SIGNAL_HANDLER
	if(QDELETED(jaws) || jaws.loc == src)
		return
	UnregisterSignal(jaws, COMSIG_ITEM_DROPPED)
	if(ismob(jaws.loc))
		var/mob/holder = jaws.loc
		holder.temporarilyRemoveItemFromInventory(jaws)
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
	if(!do_after(user, door.hasPower() ? 6 SECONDS : 1 SECONDS, NONE, door, BUSY_ICON_HOSTILE))
		return
	if(door.density && !door.operating && !door.locked && !door.welded)
		playsound(door, 'sound/effects/metal_creaking.ogg', 30, TRUE)
		door.open(TRUE)

// --- Chest ---

/**
 * A heart pump with a reservoir of emergency drugs. It injects them when its owner drops into crit or
 * their pain gets bad enough to slow them down, then takes a while to refill.
 */
/obj/item/implant/cybernetic/heart
	name = "trauma response pump"
	desc = "An auxiliary heart pump with a drug reservoir. It doses its owner in crit or severe pain, then slowly synthesises another dose. What it makes is cruder than the real thing, and hard on the liver."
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

/// The trauma pump makes its own drugs. A lot of them in your blood gives you the shakes.
/datum/reagent/medicine/crude
	name = "" // Not a real drug itself, so it stays out of lists by name.
	can_synth = FALSE
	overdose_threshold = REAGENTS_OVERDOSE
	overdose_crit_threshold = REAGENTS_OVERDOSE_CRITICAL
	reagent_ui_priority = REAGENT_UI_BKTT
	/// Units of all crude drugs together that bring on tremors. One dose is 30, and drops below this after about a minute.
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

/// Stops suffocation for longer than the real thing, and clears oxygen damage from blood loss too. It barely dulls pain, and can't jolt anyone out of crit.
/datum/reagent/medicine/crude/inaprovaline
	name = "Crude Inaprovaline"
	description = "An impure inaprovaline made by trauma response pumps. It keeps the lungs working through critical condition, but lacks the real thing's other benefits. Causes tremors in quantity."
	color = COLOR_REAGENT_INAPROVALINE
	custom_metabolism = REAGENTS_METABOLISM * 0.4 // A dose has to outlast the pump's refill, or its owner suffocates in between.
	trait_flags = TACHYCARDIC

/datum/reagent/medicine/crude/inaprovaline/on_mob_add(mob/living/L, metabolism)
	ADD_TRAIT(L, TRAIT_IGNORE_SUFFOCATION, REAGENT_TRAIT(src))
	return ..()

/datum/reagent/medicine/crude/inaprovaline/on_mob_delete(mob/living/L, metabolism)
	REMOVE_TRAIT(L, TRAIT_IGNORE_SUFFOCATION, REAGENT_TRAIT(src))
	return ..()

/datum/reagent/medicine/crude/inaprovaline/on_mob_life(mob/living/L, metabolism)
	L.reagent_shock_modifier += PAIN_REDUCTION_VERY_LIGHT
	L.adjustOxyLoss(-4*effect_str) // Nobody recovers from oxygen damage by themselves in crit, which would keep them there.
	return ..()

/datum/reagent/medicine/crude/inaprovaline/overdose_process(mob/living/L, metabolism)
	L.apply_damage(effect_str, TOX)

/// About 60% of real tricordrazine's healing, and it adds toxins instead of removing them.
/datum/reagent/medicine/crude/tricordrazine
	name = "Crude Tricordrazine"
	description = "An impure tricordrazine made by trauma response pumps. It heals less than the real thing, and its byproducts are mildly toxic. Causes tremors in quantity."
	color = COLOR_REAGENT_TRICORDRAZINE
	purge_list = list(/datum/reagent/medicine/ryetalyn)
	purge_rate = 1
	taste_description = "grossness"

/datum/reagent/medicine/crude/tricordrazine/on_mob_life(mob/living/L, metabolism)
	L.adjustOxyLoss(-0.5*effect_str)
	L.heal_overall_damage(0.5*effect_str, 0.5*effect_str)
	L.apply_damage(0.2*effect_str, TOX) // About 10 from a full dose; a healthy liver clears half of that meanwhile.
	return ..()

/datum/reagent/medicine/crude/tricordrazine/overdose_process(mob/living/L, metabolism)
	L.apply_damage(effect_str, TOX)

/// As strong as paracetamol, and it wears on the liver.
/datum/reagent/medicine/crude/tramadol
	name = "Crude Tramadol"
	description = "An impure tramadol made by trauma response pumps. It dulls pain less than the real thing, and wears on the liver. Causes tremors in quantity."
	color = COLOR_REAGENT_TRAMADOL
	custom_metabolism = REAGENTS_METABOLISM * 0.5
	/// Liver damage per life tick, about 7 from a full dose. A healthy liver heals 0.04 per tick, unless toxin damage is over 15.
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
