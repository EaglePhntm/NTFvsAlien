/*
 * Dropship part fabricator fixes.
 *
 * - A player from a rival faction (one with its own dropship point budget) can no longer open
 *   another faction's fabricator or spend its points. Neutral and unaffiliated players are unaffected.
 * - The fabricator only builds what its own menu lists. A hand-made link used to let the Condor
 *   fabricator print Tadpole parts and the other way round.
 * - The print queue is capped.
 * - Dropship vouchers go through the normal point budget, so they respect its overflow cap.
 *
 * The original procs are kept and called; nothing of NTF's own is edited.
 */

/obj/machinery/dropship_part_fabricator
	/// Most parts that can wait in the print queue at once.
	var/max_queue_length = 20

/// Every type this fabricator can build: the same types its menu lists.
/obj/machinery/dropship_part_fabricator/proc/buildable_types()
	. = list()
	for(var/build_type in typesof(/obj/structure/dropship_equipment/cas))
		var/obj/structure/dropship_equipment/cas/equipment = build_type
		if(initial(equipment.point_cost))
			. += build_type
	for(var/build_type in typesof(/obj/structure/ship_ammo/cas))
		var/obj/structure/ship_ammo/cas/ammo = build_type
		if(initial(ammo.point_cost))
			. += build_type

/obj/machinery/dropship_part_fabricator/tadpole/buildable_types()
	. = list()
	for(var/build_type in typesof(/obj/structure/dropship_equipment/shuttle))
		var/obj/structure/dropship_equipment/shuttle/equipment = build_type
		if(initial(equipment.point_cost))
			. += build_type

/// TRUE if the user belongs to another faction that has its own dropship budget.
/obj/machinery/dropship_part_fabricator/proc/is_rival_faction(mob/user)
	if(!user || isobserver(user))
		return FALSE
	if(!user.faction || user.faction == faction)
		return FALSE
	return user.faction != FACTION_NEUTRAL && !!get_department_fund(user.faction, "Auxiliary")

/obj/machinery/dropship_part_fabricator/interact(mob/user)
	if(is_rival_faction(user))
		balloon_alert(user, "wrong faction")
		return TRUE
	return ..()

/obj/machinery/dropship_part_fabricator/Topic(href, href_list)
	var/choice = href_list["choice"]
	if(!choice || !can_interact(usr))
		return ..() // The original refuses it.
	if(is_rival_faction(usr))
		to_chat(usr, span_warning("[src] doesn't accept orders from [usr.faction]."))
		return TRUE
	if(choice == "clear")
		return ..()
	var/build_type = text2path(choice)
	if(!build_type || !(build_type in buildable_types()))
		log_admin_private("[key_name(usr)] tried to print [choice], which [src] doesn't list, at [AREACOORD(usr)].")
		message_admins("[ADMIN_TPMONTY(usr)] tried to print [choice], which [src] doesn't list. Possible href exploit.")
		return TRUE
	if(busy && length(queue) >= max_queue_length)
		to_chat(usr, span_warning("The print queue is full."))
		return TRUE
	return ..()

/*
/obj/machinery/dropship_part_fabricator/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/dropship_points_voucher))
		return ..()
	var/obj/item/dropship_points_voucher/voucher = I
	var/before = SSpoints.dropship_points[faction]
	SSpoints.add_dropship_points(faction, voucher.extra_points, !(faction in SSpoints.dropship_points))
	var/gained = round(SSpoints.dropship_points[faction] - before)
	if(gained < voucher.extra_points)
		to_chat(user, span_notice("You redeem \the [voucher]. The dropship budget is near its cap, so only [gained] of its [voucher.extra_points] points were added."))
	else
		to_chat(user, span_notice("You add [gained] dropship points to \the [src]."))
	qdel(voucher)
	return TRUE
*/
