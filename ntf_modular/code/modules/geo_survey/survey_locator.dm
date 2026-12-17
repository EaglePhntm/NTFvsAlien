/*
 * Survey locator: a handheld positioning unit. It shows where you are in the same LONGITUDE/LATITUDE
 * the survey computer and tactical binoculars use, and once given a target (typed in, or loaded by
 * using it on the survey computer) its arrow points the way.
 */

/obj/item/survey_locator
	name = "survey locator"
	desc = "A handheld satellite positioning unit used by survey crews. Use it in hand to read your position or set target coordinates; use it on a geological survey computer to load the newest charted site."
	icon = 'icons/obj/items/pinpointer.dmi'
	icon_state = "pinpointer_off"
	worn_icon_state = "electronic"
	w_class = WEIGHT_CLASS_SMALL
	equip_slot_flags = ITEM_SLOT_BELT
	atom_flags = CONDUCT
	/// Target coordinates, or null
	var/target_x
	var/target_y
	/// What the target is, for the readout
	var/target_label

/obj/item/survey_locator/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/survey_locator/proc/set_target(new_x, new_y, label, mob/user)
	target_x = new_x
	target_y = new_y
	target_label = label
	START_PROCESSING(SSobj, src)
	update_icon()
	playsound(src, 'sound/machines/twobeep.ogg', 20, FALSE)
	if(user)
		to_chat(user, span_notice("[src] now points to [label ? "[label] at " : ""]LONGITUDE [new_x], LATITUDE [new_y]."))

/obj/item/survey_locator/proc/clear_target(mob/user)
	target_x = null
	target_y = null
	target_label = null
	STOP_PROCESSING(SSobj, src)
	update_icon()
	if(user)
		to_chat(user, span_notice("You clear [src]'s target."))

/obj/item/survey_locator/process()
	if(isnull(target_x))
		return PROCESS_KILL
	update_icon()

/obj/item/survey_locator/update_icon_state()
	. = ..()
	var/turf/here = get_turf(src)
	if(isnull(target_x) || !here)
		icon_state = "pinpointer_off"
		return
	var/dist = max(abs(target_x - here.x), abs(target_y - here.y))
	if(dist == 0)
		icon_state = "pinpointer_direct"
		return
	var/turf/target_turf = locate(target_x, target_y, here.z)
	setDir(get_dir(here, target_turf))
	if(dist <= 6)
		icon_state = "pinpointer_close"
	else if(dist <= 25)
		icon_state = "pinpointer_medium"
	else
		icon_state = "pinpointer_far"

/// The readout shown in hand and on examine.
/obj/item/survey_locator/proc/readout()
	var/turf/here = get_turf(src)
	if(!here)
		return "No satellite fix."
	. = "Position: LONGITUDE [here.x], LATITUDE [here.y]."
	if(isnull(target_x))
		return
	var/dx = target_x - here.x
	var/dy = target_y - here.y
	if(!dx && !dy)
		return . + " You are at the target[target_label ? " ([target_label])" : ""]."
	var/list/parts = list()
	if(dx)
		parts += "[abs(dx)] [dx > 0 ? "east" : "west"]"
	if(dy)
		parts += "[abs(dy)] [dy > 0 ? "north" : "south"]"
	return . + " Target[target_label ? " [target_label]" : ""] (LONGITUDE [target_x], LATITUDE [target_y]): [jointext(parts, ", ")]."

/obj/item/survey_locator/examine(mob/user)
	. = ..()
	. += span_notice(readout())

/obj/item/survey_locator/attack_self(mob/user)
	to_chat(user, span_notice(readout()))
	var/choice = tgui_input_list(user, "What do you want to do?", "Survey locator", list("Set target coordinates", "Clear target"))
	if(!choice || !user.is_holding(src))
		return
	if(choice == "Clear target")
		clear_target(user)
		return
	var/new_x = tgui_input_number(user, "Target LONGITUDE", "Survey locator", target_x || 1, world.maxx, 1)
	if(isnull(new_x) || !user.is_holding(src))
		return
	var/new_y = tgui_input_number(user, "Target LATITUDE", "Survey locator", target_y || 1, world.maxy, 1)
	if(isnull(new_y) || !user.is_holding(src))
		return
	set_target(new_x, new_y, null, user)
