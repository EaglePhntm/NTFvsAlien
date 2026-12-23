//nest overrides
/obj/structure/bed/nest/post_buckle_mob(mob/living/buckling_mob)
	. = ..()
	if(buckling_mob.client && ishuman(buckling_mob) && welder_needed_unbuckle)
		INVOKE_ASYNC(buckling_mob.client, TYPE_PROC_REF(/client, ask_reclone)) //pops up the prompt
	else if(buckling_mob.client && ishuman(buckling_mob) && !welder_needed_unbuckle)
		to_chat(buckling_mob, span_warning("You can resist out of this nest, but if you must, you can use 'ghost' verb to reclone etc!"))

/obj/structure/bed/nest/welder_act(mob/living/user, obj/item/I)
	if(!welder_needed_unbuckle)
		return FALSE
	if(!length(buckled_mobs))
		return FALSE
	if(user.do_actions)
		return FALSE
	var/obj/item/tool/weldingtool/welder = I
	if(!welder.tool_use_check(user, 5))
		return FALSE
	user.visible_message(span_notice("[user] starts to burn off the resin of \the [src]"))
	if(!do_after(user, 5 SECONDS, IGNORE_HELD_ITEM, src, BUSY_ICON_FRIENDLY))
		return FALSE
	if(!welder.remove_fuel(5, user))
		to_chat(user, span_warning("Not enough fuel to finish the task."))
		return TRUE
	user.visible_message(span_notice("[user] burns off the resin restraints on \the [src]"))
	unbuckle_all_mobs()


//----- advanced nests

//wall nest
/turf/closed/wall/attackby(obj/item/attacking_item, mob/living/user)
	if(isxeno(user) && istype(attacking_item, /obj/item/grab))
		var/obj/item/grab/attacker_grab = attacking_item
		var/mob/living/carbon/xenomorph/user_as_xenomorph = user
		if(user_as_xenomorph.can_wall_nest_with_intent())
			user_as_xenomorph.do_nesting_host(attacker_grab.grabbed_thing, src)
			return TRUE
		if(user_as_xenomorph.a_intent != INTENT_HARM)
			return TRUE
	. = ..()

/obj/alien/weeds/weedwall/attackby(obj/item/attacking_item, mob/living/user, params)
	if(isxeno(user) && istype(attacking_item, /obj/item/grab))
		var/obj/item/grab/attacking_grab = attacking_item
		var/mob/living/carbon/xenomorph/user_as_xenomorph = user
		if(user_as_xenomorph.can_wall_nest_with_intent())
			user_as_xenomorph.do_nesting_host(attacking_grab.grabbed_thing, src)
			return TRUE
		if(user_as_xenomorph.a_intent != INTENT_HARM)
			return TRUE
	. = ..()

/turf/closed/wall/resin/attackby(obj/item/attacking_item, mob/living/user, params)
	if(isxeno(user) && istype(attacking_item, /obj/item/grab))
		var/obj/item/grab/attacking_grab = attacking_item
		var/mob/living/carbon/xenomorph/user_as_xenomorph = user
		if(user_as_xenomorph.can_wall_nest_with_intent())
			user_as_xenomorph.do_nesting_host(attacking_grab.grabbed_thing, src)
			return TRUE
		if(user_as_xenomorph.a_intent != INTENT_HARM)
			return TRUE
	. = ..()

/mob/living/carbon/xenomorph/proc/can_wall_nest_with_intent()
	return a_intent == INTENT_HELP || a_intent == INTENT_GRAB

/mob/living/carbon/xenomorph/proc/do_nesting_host(mob/current_mob, nest_structural_base)
	var/list/xeno_hands = list(get_active_held_item(), get_inactive_held_item())
	var/nesting_time = 2 SECONDS

	if(!ishuman(current_mob))
		to_chat(src, span_xenonotice("This is not a host."))
		return

	if(current_mob.stat == DEAD)
		to_chat(src, span_xenonotice("This host is dead."))
		return

	var/mob/living/carbon/human/host_to_nest = current_mob

	var/found_grab = FALSE
	for(var/i in 1 to length(xeno_hands))
		if(istype(xeno_hands[i], /obj/item/grab))
			found_grab = TRUE
			break

	if(!found_grab)
		to_chat(src, span_xenonotice("To nest the host here, a sure grip is needed to lift them up onto it!"))
		return

	var/turf/supplier_turf = get_turf(nest_structural_base)
	if(!istype(nest_structural_base, /turf/closed/wall/resin))
		var/obj/alien/weeds/weedwall/supplier_weeds = locate(/obj/alien/weeds/weedwall) in supplier_turf
		if(!supplier_weeds)
			to_chat(src, span_xenowarning("There are no weeds here! Nesting hosts requires hive weeds."))
			return

	var/area/curarea = get_area(loc)
	if(curarea.ceiling < CEILING_UNDERGROUND || isdropshiparea(curarea) || (get_xeno_hivenumber() == XENO_HIVE_CORRUPTED && (is_mainship_level(z) || curarea.area_flags & MARINE_BASE)))
		to_chat(src, span_xenowarning("The weeds here are not strong enough for nesting hosts easily, caves would be better."))
		nesting_time *= 3

	if(!supplier_turf.density)
		var/obj/structure/window/framed/framed_window = locate(/obj/structure/window/framed/) in supplier_turf
		if(!framed_window)
			to_chat(src, span_xenowarning("Hosts need a vertical surface to be nested upon!"))
			return

	var/dir_to_nest = get_dir(host_to_nest, nest_structural_base)

	if(!host_to_nest.Adjacent(supplier_turf))
		to_chat(src, span_xenonotice("The host must be directly next to the wall its being nested on!"))
		return

	if(!locate(dir_to_nest) in GLOB.cardinals)
		to_chat(src, span_xenonotice("The host must be directly next to the wall its being nested on!"))
		return

	for(var/obj/structure/bed/nest/wall/preexisting_nest in get_turf(host_to_nest))
		if(preexisting_nest.dir == dir_to_nest)
			if(preexisting_nest.buckled_mobs.len)
				to_chat(src, span_xenonotice("There is already a host nested here!"))
				return
			else
				qdel(preexisting_nest) //weird

	visible_message(span_warning("[src] pins [host_to_nest] into [src], preparing the securing resin."),
	span_warning("[src] pins [host_to_nest] into [src], preparing the securing resin."))
	if(!do_mob(src, host_to_nest, 4 SECONDS, BUSY_ICON_HOSTILE))
		return FALSE

	var/obj/structure/bed/nest/wall/applicable_nest = new(get_turf(host_to_nest))
	applicable_nest.dir = turn(dir_to_nest, 180)
	if(!applicable_nest.buckle_mob(host_to_nest, src))
		qdel(applicable_nest)

/obj/structure/bed/nest/wall
	name = "wall alien nest"
	desc = "It's a wall of thick, sticky resin as a nest."
	icon = 'ntf_modular/icons/Xeno/Effects.dmi'
	icon_state = "nestwall"
	buckle_lying = 0
	layer = ABOVE_MOB_LAYER
	var/mutable_appearance/resin_stuff_overlay
	var/list/buckle_x
	var/list/buckle_y
	var/buckled_mob_density
	welder_needed_unbuckle = TRUE
	resistance_flags = UNACIDABLE

/obj/structure/bed/nest/wall/Initialize(mapload)
	. = ..()
	buckle_x = list("[SOUTH]" = 0, "[NORTH]" = 0, "[WEST]" = 18, "[EAST]" = -17)
	buckle_y = list("[SOUTH]" = 27, "[NORTH]" = -19, "[WEST]" = 3, "[EAST]" = 3)

/obj/structure/bed/nest/wall/user_buckle_mob(mob/living/buckling_mob, mob/user, check_loc = TRUE, silent)

/obj/structure/bed/nest/wall/buckle_mob(mob/living/buckling_mob, force, check_loc, lying_buckle, hands_needed, target_hands_needed, silent)
	. = ..()
	walldir_update(buckling_mob)

/obj/structure/bed/nest/wall/update_overlays()
	. = ..()
	if(LAZYLEN(buckled_mobs))
		resin_stuff_overlay = image(icon, icon_state = "nestwall_overlay", layer = layer, dir = dir)
		add_overlay(resin_stuff_overlay)
	else
		cut_overlay(resin_stuff_overlay)

/obj/structure/bed/nest/wall/proc/walldir_update(mob/living/buckling_mob)
	buckling_mob.set_lying_angle(0)
	buckled_mob_density = buckling_mob.density
	buckling_mob.density = FALSE
	buckling_w = buckle_x["[dir]"]
	buckling_z = buckle_y["[dir]"]
	buckling_mob.pixel_w = buckling_w
	buckling_mob.pixel_z = buckling_z
	pixel_y = buckle_y["[dir]"]
	pixel_x = buckle_x["[dir]"]
	if(dir == NORTH)
		layer = 2.054
		buckling_mob.layer = BELOW_CLOSED_TURF_LAYER
		if(ishuman(buckling_mob))
			var/mob/living/carbon/human/hmob = buckling_mob
			for(var/datum/limb/limbz in hmob.limbs)
				if(istype(limbz, /datum/limb/head))
					continue
				limbz.invisible = TRUE
			hmob.remove_overlay(BODYPARTS_LAYER)
			hmob.update_body(TRUE, TRUE)
	update_overlays()

/obj/structure/bed/nest/wall/unbuckle_mob(mob/living/buckled_mob, force = FALSE, can_fall = TRUE)
	. = ..()
	if(ishuman(buckled_mob))
		var/mob/living/carbon/human/hmob = buckled_mob
		for(var/datum/limb/limbz in hmob.limbs)
			if(istype(limbz, /datum/limb/head))
				continue
			limbz.invisible = initial(limbz.invisible)
		hmob.remove_overlay(BODYPARTS_LAYER)
		hmob.update_body(TRUE, TRUE)
	buckled_mob.pixel_z = initial(buckled_mob.pixel_z)
	buckled_mob.pixel_w = initial(buckled_mob.pixel_w)
	buckled_mob.density = buckled_mob_density
	buckled_mob.layer = initial(buckled_mob.layer)
	update_overlays()
	qdel(src)
