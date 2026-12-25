/obj/machinery/stove
	parent_type = /obj/machinery/kitchen_machine
	name = "stove"
	desc = "Heats up whatever container you put on it. Comes in handy for soup."
	icon = 'ntf_modular/icons/obj/machines/kitchen_stove.dmi'
	icon_state = "stove"
	base_icon_state = "stove"

/obj/machinery/stove/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/stove, -6, 16)
	if(mapload)
		var/datum/component/stove/stove = GetComponent(/datum/component/stove)
		stove.add_container(new /obj/item/reagent_containers/cup/soup_pot(src))

/// Gives a machine burners that heat the container on top of it
/datum/component/stove
	/// Are the burners on?
	var/on = FALSE
	/// How quickly the container heats up
	var/heat_coefficient = 0.05
	/// Where the container is shown
	var/container_x = 0
	var/container_y = 8
	/// What is being heated
	var/obj/item/reagent_containers/container
	var/datum/looping_sound/soup/soup_sound

/datum/component/stove/Initialize(container_x = 0, container_y = 8)
	if(!istype(parent, /obj/machinery))
		return COMPONENT_INCOMPATIBLE
	src.container_x = container_x
	src.container_y = container_y
	soup_sound = new(list(parent))

/datum/component/stove/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ATOM_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND_ALTERNATE, PROC_REF(on_attack_hand_alternate))
	RegisterSignal(parent, COMSIG_ATOM_EXITED, PROC_REF(on_exited))
	RegisterSignal(parent, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_update_overlays))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/stove/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ATOM_ATTACKBY, COMSIG_ATOM_ATTACK_HAND_ALTERNATE, COMSIG_ATOM_EXITED, COMSIG_ATOM_UPDATE_OVERLAYS, COMSIG_ATOM_EXAMINE))

/datum/component/stove/Destroy(force)
	STOP_PROCESSING(SSobj, src)
	var/atom/movable/real_parent = parent
	container?.forceMove(real_parent.drop_location())
	QDEL_NULL(soup_sound)
	return ..()

/datum/component/stove/process()
	var/obj/machinery/real_parent = parent
	if(real_parent.machine_stat & (BROKEN|NOPOWER))
		set_burners(FALSE)
		return
	real_parent.use_power(real_parent.active_power_usage)
	if(!container)
		return
	container.reagents.expose_temperature(STOVE_BURNER_TEMP, heat_coefficient)
	var/obj/item/reagent_containers/cup/soup_pot/pot = container
	if(istype(pot))
		pot.cook_soup(real_parent)
	update_sound()

/datum/component/stove/proc/set_burners(new_state)
	var/obj/machinery/real_parent = parent
	on = new_state
	if(on)
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)
	update_sound()
	real_parent.update_appearance(UPDATE_OVERLAYS)

/datum/component/stove/proc/update_sound()
	if(on && container?.reagents.total_volume && container.reagents.chem_temp >= T0C + 100)
		soup_sound.start()
	else
		soup_sound.stop()

/datum/component/stove/proc/on_attack_hand_alternate(obj/machinery/source, mob/living/user)
	SIGNAL_HANDLER
	var/obj/machinery/oven/oven = source
	if(istype(oven) && oven.open && oven.used_tray)
		INVOKE_ASYNC(oven, TYPE_PROC_REF(/obj/machinery/oven, take_tray), user)
		return COMPONENT_NO_ATTACK_HAND
	if(!on && (source.machine_stat & (BROKEN|NOPOWER)))
		source.balloon_alert(user, "no power!")
		return COMPONENT_NO_ATTACK_HAND
	set_burners(!on)
	source.balloon_alert_to_viewers("burners [on ? "on" : "off"]")
	playsound(source, 'sound/machines/click.ogg', 30, TRUE)
	return COMPONENT_NO_ATTACK_HAND

/datum/component/stove/proc/on_attackby(obj/machinery/source, obj/item/attacking_item, mob/user, params)
	SIGNAL_HANDLER
	if(user.a_intent == INTENT_HARM)
		return
	var/obj/machinery/oven/oven = source
	if(istype(oven) && oven.open)
		return
	if(istype(attacking_item, /obj/item/reagent_containers) && attacking_item.is_open_container() && !istype(attacking_item, /obj/item/reagent_containers/food/condiment))
		if(!container)
			if(user.transferItemToLoc(attacking_item, source))
				add_container(attacking_item)
				source.balloon_alert(user, "placed on burner")
			return COMPONENT_NO_AFTERATTACK
		// Something empty gets filled from what is already on the stove, anything else is poured into it
		var/is_empty = !attacking_item.reagents.total_volume && container.reagents.total_volume
		INVOKE_ASYNC(attacking_item, is_empty ? TYPE_PROC_REF(/obj/item, afterattack_alternate) : TYPE_PROC_REF(/obj/item, afterattack), container, user, TRUE, params)
		return COMPONENT_NO_AFTERATTACK
	if(!container)
		return
	// Anything else goes in the pot
	var/obj/item/reagent_containers/cup/soup_pot/pot = container
	if(istype(pot) && (pot.can_add_ingredient(attacking_item) || istype(attacking_item, /obj/item/storage/kitchen_tray)))
		INVOKE_ASYNC(pot, TYPE_PROC_REF(/atom, attackby), attacking_item, user, params)
		return COMPONENT_NO_AFTERATTACK
	if(istype(attacking_item, /obj/item/reagent_containers/food/condiment))
		INVOKE_ASYNC(attacking_item, TYPE_PROC_REF(/obj/item, afterattack), container, user, TRUE, params)
		return COMPONENT_NO_AFTERATTACK

/datum/component/stove/proc/add_container(obj/item/reagent_containers/new_container)
	var/obj/machinery/real_parent = parent
	container = new_container
	container.pixel_x = container_x
	container.pixel_y = container_y
	container.vis_flags |= VIS_INHERIT_PLANE
	real_parent.vis_contents += container
	real_parent.update_appearance(UPDATE_OVERLAYS)

/datum/component/stove/proc/on_exited(obj/machinery/source, atom/movable/gone, direction)
	SIGNAL_HANDLER
	if(gone != container)
		return
	container.vis_flags &= ~VIS_INHERIT_PLANE
	container.pixel_x = 0
	container.pixel_y = 0
	source.vis_contents -= container
	container = null
	update_sound()

/datum/component/stove/proc/on_update_overlays(obj/machinery/source, list/overlays)
	SIGNAL_HANDLER
	if(!on)
		return
	var/mutable_appearance/flames = mutable_appearance(source.icon, "[source.base_icon_state]_on_flame")
	flames.color = "#006eff"
	overlays += flames
	overlays += emissive_appearance(source.icon, "[source.base_icon_state]_on_flame", source)
	var/mutable_appearance/light = mutable_appearance(source.icon, "[source.base_icon_state]_on_overlay")
	light.color = "#00ff00"
	overlays += light

/datum/component/stove/proc/on_examine(obj/machinery/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_notice("The burners are [on ? "on" : "off"]. <b>Right click</b> with an empty hand to turn them [on ? "off" : "on"].")
	if(container)
		examine_list += span_notice("There is \a [container] on it.")
	else
		examine_list += span_notice("You can put a soup pot or any other open container on it.")
