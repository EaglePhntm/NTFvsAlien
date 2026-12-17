/*
 * Which suits are powered frames, and the hooks from the suit into its /datum/power_frame.
 *
 * The exoskeletons are powered: the XM-02 jaeger frame (/obj/item/clothing/suit/modular itself), the
 * FleckTex and CrashCore/NT hardsuit exoskeletons, NTF's G0-0N, and the Jaeger Mk.II family (whose
 * plating is built in). The other modular suits (vests, SOM, TDF, robot armor and so on) aren't.
 */

/obj/item/clothing/suit/modular
	/// Whether this suit is a powered frame. Exoskeletons only.
	var/power_frame = TRUE
	/// Whether its plating is built in rather than made of fitted plates (Jaeger Mk.II).
	var/power_integrated = FALSE
	/// The frame systems, if it's a powered frame.
	var/datum/power_frame/power

// Modular suits that aren't exoskeletons.
/obj/item/clothing/suit/modular/xenonauten
	power_frame = FALSE
/obj/item/clothing/suit/modular/som
	power_frame = FALSE
/obj/item/clothing/suit/modular/tdf
	power_frame = FALSE
/obj/item/clothing/suit/modular/style
	power_frame = FALSE
/obj/item/clothing/suit/modular/robot
	power_frame = FALSE
/obj/item/clothing/suit/modular/rownin
	power_frame = FALSE
/obj/item/clothing/suit/modular/dermal
	power_frame = FALSE
/obj/item/clothing/suit/modular/clf
	power_frame = FALSE
/obj/item/clothing/suit/modular/pas11x
	power_frame = FALSE

// Jaeger Mk.II exoskeletons: armor built in, no plate slots.
/obj/item/clothing/suit/modular/jaeger
	power_integrated = TRUE

/obj/item/clothing/suit/modular/Initialize(mapload)
	. = ..()
	if(power_frame)
		power = new(src)

/obj/item/clothing/suit/modular/Destroy()
	QDEL_NULL(power)
	return ..()

/obj/item/clothing/suit/modular/equipped(mob/user, slot)
	. = ..()
	if(power && slot == SLOT_WEAR_SUIT && ishuman(user))
		power.attach(user)

/obj/item/clothing/suit/modular/unequipped(mob/unequipper, slot)
	if(power && slot == SLOT_WEAR_SUIT && power.wearer == unequipper)
		power.detach()
	return ..()

/obj/item/clothing/suit/modular/examine(mob/user)
	. = ..()
	if(power)
		. += power.examine_lines(user)

/obj/item/clothing/suit/modular/attackby(obj/item/I, mob/user, params)
	if(power?.handle_attackby(I, user))
		return TRUE
	return ..()

/obj/item/clothing/suit/modular/AltClick(mob/user)
	if(power?.handle_altclick(user))
		return TRUE
	return ..()

/obj/item/clothing/suit/modular/attack_hand(mob/living/user)
	if(power && !power.wearer && power.panel_open && isturf(loc))
		wires.interact(user)
		return TRUE
	return ..()

/obj/item/clothing/suit/modular/emp_act(severity)
	. = ..()
	power?.emp(severity)

/// The lamp needs power.
/obj/item/clothing/suit/modular/turn_light(mob/user, toggle_on)
	if(power && toggle_on && (!power.is_powered() || power.is_emped()))
		if(user)
			balloon_alert(user, power.is_emped() ? "lamp scrambled" : "no power")
		return NO_LIGHT_STATE_CHANGE
	. = ..()
	if(power && . == CHECKS_PASSED)
		power.wearer?.update_inv_wear_suit()
		power.update_light_action()

/// Double-click a frame to put it on.
/obj/item/clothing/suit/modular/DblClick(location, control, params)
	var/list/modifiers = params2list(params)
	if(power && !power.wearer && ishuman(usr) && usr.Adjacent(src) && !modifiers["shift"] && !modifiers["ctrl"] && !modifiers["alt"] && !modifiers["middle"])
		INVOKE_ASYNC(src, PROC_REF(put_on_frame), usr)
		return
	return ..()

/// Drag yourself onto a frame to put it on.
/obj/item/clothing/suit/modular/MouseDrop_T(atom/dropping, mob/user, params)
	. = ..()
	if(.)
		return
	if(power && dropping == user && !power.wearer && ishuman(user) && user.Adjacent(src))
		INVOKE_ASYNC(src, PROC_REF(put_on_frame), user)
		return TRUE

/obj/item/clothing/suit/modular/proc/put_on_frame(mob/living/carbon/human/user)
	if(user.wear_suit)
		balloon_alert(user, "take off your [user.wear_suit.name] first")
		return FALSE
	if(ismob(loc) && loc != user)
		return FALSE
	user.visible_message(span_notice("[user] starts climbing into [src]."), span_notice("You start climbing into [src]."))
	return user.equip_to_slot_if_possible(src, SLOT_WEAR_SUIT, FALSE)

/datum/wires/power_frame
	holder_type = /obj/item/clothing/suit/modular
	proper_name = "Exoskeleton alarms"

// Requisitions.
/datum/supply_packs/armor/exoskeleton_cells
	name = "Exoskeleton power cells"
	notes = "Two high-capacity cells for powered exoskeletons."
	contains = list(/obj/item/cell/high, /obj/item/cell/high)
	cost = 40

/datum/supply_packs/armor/exoskeleton_nanopaste
	name = "Exoskeleton field repair kit"
	notes = "Nanopaste, for repairing exoskeleton plating without taking the plates off."
	contains = list(/obj/item/stack/nanopaste, /obj/item/stack/nanopaste)
	cost = 60
