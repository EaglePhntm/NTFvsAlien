// Safe hypersleep stasis frames used by map content spawners when adult modules are disabled.

/obj/structure/bed/chair/hypersleep
	name = "Hypersleep stasis frame"
	desc = "Latest hypersleep tech that runs on a mini nuclear battery. Can be dragged unlike regular cryos, \
	items are not removed and the person is still 'interactable' and may wake up later unlike traditional hypersleep pods. \
	Using ALT+CLICK will anchor/unanchor the pod for easier transport."
	anchored = FALSE
	buckle_flags = CAN_BUCKLE
	drag_delay = 1 //Pulling something on wheels is easy
	icon = 'ntf_modular/icons/obj/machines/suit_cycler.dmi'
	icon_state = "suit_cycler"
	layer = ABOVE_ALL_MOB_LAYER
	dir = SOUTH
	density = FALSE
	resistance_flags = RESIST_ALL
	light_range = 0.5
	light_power = 0.5
	light_color = LIGHT_COLOR_BLUE
	///Person waiting to be taken by ghosts
	var/mob/living/occupant
	///the radio plugged into this pod
	var/obj/item/radio/radio

/obj/structure/bed/chair/hypersleep/wrench_act(mob/living/user, obj/item/I)
	if(!user.Adjacent(src))
		return
	I.play_tool_sound(src, 50)
	anchored = !anchored
	if(anchored)
		user.visible_message(
			"[user] anchors \the [src].",
			span_notice("You anchor \the [src]."),
			span_italics("You hear ratchet."))
	else
		user.visible_message(
			"[user] unanchors \the [src].",
			span_notice("You unanchor \the [src]."),
			span_italics("You hear ratchet."))

//keep facing south unless north
/obj/structure/bed/chair/hypersleep/setDir(newdir)
	if(newdir == EAST)
		setDir(SOUTH)
	if(newdir == WEST)
		setDir(SOUTH)
	. = ..()

/obj/structure/bed/chair/hypersleep/dark
	icon_state = "dark_cycler"

/obj/structure/bed/chair/hypersleep/pilot
	icon_state = "pilot_cycler"

/obj/structure/bed/chair/hypersleep/captain
	icon_state = "cap_cycler"

/obj/structure/bed/chair/hypersleep/sec
	icon_state = "sec_cycler"

/obj/structure/bed/chair/hypersleep/med
	icon_state = "med_cycler"

/obj/structure/bed/chair/hypersleep/explo
	icon_state = "explo_cycler"

/obj/structure/bed/chair/hypersleep/engi
	icon_state = "engi_cycler"

/obj/structure/bed/chair/hypersleep/indust
	icon_state = "industrial_cycler"

/obj/structure/bed/chair/hypersleep/red
	icon_state = "red_cycler"

/obj/structure/bed/chair/hypersleep/Initialize(mapload)
	. = ..()
	update_icon()
	RegisterSignal(src, COMSIG_MOVABLE_SHUTTLE_CRUSH, PROC_REF(shuttle_crush))

/obj/structure/bed/chair/hypersleep/update_icon()
	. = ..()
	if(!occupant)
		set_light(0)
	else
		set_light(initial(light_range))


/obj/structure/bed/chair/hypersleep/update_overlays()
	. = ..()
	if(!occupant)
		return
	. += emissive_appearance(icon, "cap", src, layer = BELOW_MOB_LAYER, alpha = 100)
	. += mutable_appearance(icon, "cap", layer = BELOW_MOB_LAYER, alpha = 100)

/obj/structure/bed/chair/hypersleep/AltClick(mob/user)
	. = ..()
	if(!user.Adjacent(src))
		return
	playsound(loc, 'sound/items/ratchet.ogg', 25, 1)
	if(anchored)
		to_chat(user, span_notice("You unanchor [src]."))
		anchored = FALSE
	else
		to_chat(user, span_notice("You anchor [src]."))
		anchored = TRUE

/obj/structure/bed/chair/hypersleep/proc/shuttle_crush()
	SIGNAL_HANDLER
	if(occupant)
		var/mob/living/L = occupant
		unbuckle_mob(L, TRUE, FALSE)
		L.gib()

/obj/structure/bed/chair/hypersleep/Destroy()
	unbuckle_all_mobs()
	return ..()

/obj/structure/bed/chair/hypersleep/grab_interact(obj/item/grab/grab, mob/user, base_damage = BASE_OBJ_SLAM_DAMAGE, is_sharp = FALSE)
	. = ..()
	if(.)
		return
	if(isxeno(user))
		return
	var/mob/living/carbon/human/grabbed_mob = grab.grabbed_thing
	if(!ishuman(grabbed_mob))
		to_chat(user, span_warning("There is no way [src] will accept [grabbed_mob]!"))
		return

	if(grabbed_mob.client)
		if(tgui_alert(grabbed_mob, "Would you like to enter cryosleep?", null, list("Yes", "No")) == "Yes")
			if(QDELETED(grabbed_mob) || !(grab?.grabbed_thing == grabbed_mob))
				return
		else
			return

	user_buckle_mob(grabbed_mob, user, TRUE, FALSE)
	return TRUE


/obj/structure/bed/chair/hypersleep/user_buckle_mob(mob/living/buckling_mob, mob/living/user, check_loc, silent)
	if(QDELETED(user) || !isliving(user))
		return
	/*
	if(buckling_mob.stat == DEAD)
		to_chat(user, span_notice("[buckling_mob] is dead!"))
		return FALSE
	*/

	if(isxeno(buckling_mob))
		return FALSE

	var/mob/initiator = user ? user : buckling_mob
	if(!QDELETED(occupant))
		to_chat(initiator, span_warning("[src] is occupied."))
		return FALSE

	if(user && buckling_mob != user)
		user.visible_message(span_notice("[user] starts putting [buckling_mob] into [src]."),
		span_notice("You start putting [buckling_mob] into [src]."))
	else
		buckling_mob.visible_message(span_notice("[buckling_mob] starts climbing into [src]."),
		span_notice("You start climbing into [src]."))

	log_combat(initiator, buckling_mob, "begun to buckle", src)
	if(!do_after(initiator, 20, TRUE, user, BUSY_ICON_GENERIC))
		return FALSE
	log_combat(initiator, buckling_mob, "buckled", src)

	buckling_mob.forceMove(loc)
	. = ..()

	buckling_mob.add_filter("stasis_filter", 1, color_matrix_filter(rgb(0, 132, 255)))
	ADD_TRAIT(buckling_mob, TRAIT_STASIS, type)
	occupant = buckling_mob
	update_icon()

	balloon_alert_to_viewers("Hisses as it starts the stasis process...")
	to_chat(buckling_mob, span_notice("You feel yourself slipping into a dreamy stasis state... You can use the context menu to return to lobby."))
	playsound(loc, 'sound/machines/hiss.ogg', 25, 1)

/obj/structure/bed/chair/hypersleep/verb/enter_cryo()
	set name = "Start Hypersleep"
	set desc = "Store your body in this stasis frame for later retrieval by you, sending you to lobby."
	set category = "IC.Object"
	set src in view(0)

	if(QDELETED(occupant) || !isliving(usr) || !(usr in buckled_mobs))
		return FALSE
	if(ishuman(usr) && usr.client)
		var/mob/living/carbon/human/human_usr = usr
		if(tgui_alert(usr, "Would you like to enter hypersleep?", null, list("Yes", "No")) != "Yes")
			return
		human_usr.set_resting(TRUE)
		if(human_usr.ghostize(TRUE, FALSE, TRUE))
			human_usr.get_body_record().start_hypersleep(human_usr)

/obj/structure/bed/chair/hypersleep/verb/send_away()
	set name = "Fullcryo Occupant"
	set desc = "Send the occupant of this cryopod to the deep storage, freeing up the pod, body, items and their job for future use."
	set category = "IC.Object"
	set src in view(1)

	if(QDELETED(usr) || !isliving(usr))
		return
	if(usr.incapacitated(TRUE))
		return

	log_combat(usr, occupant, "attempted to fullcryo", src)
	if(occupant.client && occupant != usr)
		to_chat(usr, span_warning("You cannot send away an awake person."))
		return
	if(occupant.stat == DEAD)
		to_chat(usr, span_notice("[occupant] is dead!"))
		return
	if(!occupant)
		to_chat(usr, span_warning("There is no occupant in [src]."))
		return
	if(usr != occupant)
		var/choice = tgui_alert(usr, "Are you sure you want to send [occupant] to hypersleep storage? You should ONLY do this if there is no job slots left for their job and one must be freed... Or if they asked you to.", "Fullcryo occupant", list("Yes","No"))
		if(choice == "No")
			return
	playsound(loc, 'sound/machines/hiss.ogg', 25, 1)
	log_combat(usr, occupant, "fullcryoed", src)
	for(var/obj/item/W in src)
		W.store_in_cryo(occupant.faction)
	occupant.despawn()
	occupant = null
	update_icon()

/obj/structure/bed/chair/hypersleep/verb/store_items()
	set name = "Store Worn Items"
	set desc = "Store occupant's items in cryoframe's internal storage for later-retrieval. WARNING: turrets will shoot the occupant due their ID being stored away!"
	set category = "IC.Object"
	set src in view(1)

	if(QDELETED(usr) || !isliving(usr))
		return
	if(usr.incapacitated(TRUE))
		return
	if(occupant.client)
		to_chat(usr, span_warning("You cannot do that to an awake person."))
		return
	if(!occupant)
		to_chat(usr, span_warning("There is no occupant in [src]."))
		return
	playsound(loc, 'sound/machines/hiss.ogg', 25, 1)
	for(var/obj/item/W in occupant)
		occupant.temporarilyRemoveItemFromInventory(W)
		W.forceMove(src)

/obj/structure/bed/chair/hypersleep/verb/eject_items()
	set name = "Eject items"
	set desc = "Eject occupant's items from cryoframe's internal storage."
	set category = "IC.Object"
	set src in view(1)

	if(QDELETED(usr) || !isliving(usr))
		return
	if(usr.incapacitated(TRUE))
		return
	if(!length(contents))
		to_chat(usr, span_warning("There are no items stored in [src]."))
		return
	for(var/obj/item/W in src)
		W.forceMove(get_turf(usr))

/obj/structure/bed/chair/hypersleep/unbuckle_mob(mob/living/buckled_mob, force, can_fall)
	. = ..()
	if(QDELETED(occupant))
		return

	log_combat(usr, buckled_mob, "unbuckled", src)
	//Eject any items that aren't meant to be in the pod.
	var/list/items = contents

	for(var/I in items)
		var/atom/movable/A = I
		A.forceMove(loc)

	occupant.remove_filter("stasis_filter")
	occupant.body_record?.end_hypersleep(occupant)
	REMOVE_TRAIT(occupant, TRAIT_STASIS, type)
	occupant = null
	eject_items()
	playsound(loc, 'sound/machines/hiss.ogg', 25, 1)
	update_icon()

/obj/structure/bed/chair/hypersleep/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(!occupant)
		to_chat(xeno_attacker, span_xenowarning("There is nothing of interest in there."))
		return
	if(xeno_attacker.status_flags & INCORPOREAL || xeno_attacker.do_actions)
		return
	if(xeno_attacker.handcuffed)
		return
	visible_message(span_warning("[xeno_attacker] begins to take from [src]!"), 3)
	playsound(loc, 'sound/effects/metal_creaking.ogg', 25, 1)
	unbuckle_all_mobs()
