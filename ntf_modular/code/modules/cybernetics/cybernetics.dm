/*
 * Cybernetic implants, built on the ordinary implant system: an implanter puts them in, they sit in a
 * limb, and the usual implant-removal surgery takes them out. On top of that, every cybernetic:
 * - is one of a kind per body (`cyber_group`: one set of eyes, one heart pump...);
 * - is knocked offline for a while by an EMP (`emp_downtime`; 0 if EMPs don't affect it);
 * - can be installed without a surgeon (`install_into`), for loadouts.
 * Subtypes put their effect in on_enable() and take it out in on_disable().
 */

/obj/item/implant/cybernetic
	name = "cybernetic implant"
	implant_flags = BENEFICIAL_IMPLANT
	w_class = WEIGHT_CLASS_SMALL
	/// A body holds one cybernetic per group.
	var/cyber_group
	/// Limb it goes in when installed without a surgeon.
	var/install_zone = BODY_ZONE_CHEST
	/// How long an EMP knocks it offline, divided by the EMP's severity. 0: EMPs don't affect it.
	var/emp_downtime = 45 SECONDS
	/// Whether its effect is applied.
	var/online = FALSE
	/// Permanent maximum-humanity cost while installed. The more it does, the more it takes.
	var/humanity_cost = 0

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
	target.humanity?.recalculate_maximum()

/obj/item/implant/cybernetic/unimplant()
	var/mob/living/carbon/human/old_owner = implant_owner
	if(implant_owner)
		UnregisterSignal(implant_owner, COMSIG_ATOM_EMP_ACT)
		set_online(FALSE)
	. = ..()
	if(ishuman(old_owner))
		old_owner.humanity?.recalculate_maximum()

/obj/item/implant/cybernetic/proc/set_online(new_online)
	if(online == new_online || (new_online && !implant_owner))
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
	set_online(FALSE)
	to_chat(implant_owner, span_warning("Your [name] shuts down with a spark!"))
	addtimer(CALLBACK(src, PROC_REF(emp_recover)), emp_downtime / max(severity, 1), TIMER_UNIQUE|TIMER_OVERRIDE)

/obj/item/implant/cybernetic/proc/emp_recover()
	if(!implanted)
		return
	set_online(TRUE)
	to_chat(implant_owner, span_notice("Your [name] reboots."))

/obj/item/implant/cybernetic/activate()
	if(!online)
		balloon_alert(implant_owner, "offline")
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
	humanity_cost = 4
	name = "meson optics"
	desc = "Replacement eyes with a built-in meson scanner."

/obj/item/implant/cybernetic/eyes/vision/meson/add_vision(mob/living/carbon/human/source)
	source.set_sight(source.sight | SEE_TURFS)

/obj/item/implant/cybernetic/eyes/vision/night
	humanity_cost = 4
	name = "low-light optics"
	desc = "Replacement eyes that amplify faint light."

/obj/item/implant/cybernetic/eyes/vision/night/add_vision(mob/living/carbon/human/source)
	source.lighting_cutoff = max(source.lighting_cutoff, LIGHTING_CUTOFF_MEDIUM)
	source.lighting_color_cutoffs = list(10, 30, 10)

/// The eye organ counts as robotic: full protection from welding and flashes, but EMPs damage it.
/obj/item/implant/cybernetic/eyes/welding
	humanity_cost = 3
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
	humanity_cost = 7
	name = "leg actuators"
	desc = "Advanced electric actuators, supplemanted with synthetic muscles, implanted directly into the bone, designed to enhance the user's fitness level when attached to both legs."
	allowed_limbs = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	install_zone = BODY_ZONE_R_LEG
	cyber_group = "legs"
	/// Change to movement delay (negative is faster).
	var/speed_bonus = -0.15

/obj/item/implant/cybernetic/legs/on_enable()
	implant_owner.add_movespeed_modifier(type, multiplicative_slowdown = speed_bonus)

/obj/item/implant/cybernetic/legs/on_disable()
	implant_owner.remove_movespeed_modifier(type)

/obj/item/implant/cybernetic/knuckles
	humanity_cost = 9
	name = "reinforced knuckle plating"
	desc = "A subdermal composite frame, attached to the user's knuckles and wrist, increasing punch damage."
	allowed_limbs = list(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
	install_zone = BODY_ZONE_PRECISE_R_HAND
	cyber_group = "knuckles"
	emp_downtime = 0
	var/damage_bonus = 6

/obj/item/implant/cybernetic/knuckles/on_enable()
	implant_owner.melee_damage += damage_bonus

/obj/item/implant/cybernetic/knuckles/on_disable()
	implant_owner.melee_damage -= damage_bonus

/// Deploys pry jaws into the arm's hand, which force airlocks open.
/obj/item/implant/cybernetic/pry_arm
	humanity_cost = 6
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
	humanity_cost = 12
	name = "trauma response pump"
	desc = "An auxiliary heart pump with a drug reservoir. It doses its owner in crit or severe pain, then refills."
	allowed_limbs = list(BODY_ZONE_CHEST)
	cyber_group = "heart"
	/// Reagent type -> units in one dose.
	var/list/dose = list(
		/datum/reagent/medicine/inaprovaline = 10,
		/datum/reagent/medicine/tricordrazine = 10,
		/datum/reagent/medicine/tramadol = 10,
	)
	/// How long the reservoir takes to refill after a dose.
	var/refill_time = 3 MINUTES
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
	to_chat(implant_owner, span_notice("You feel a cold rush as your [name] empties into your blood."))
	playsound(implant_owner, 'sound/items/hypospray.ogg', 25, TRUE)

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
