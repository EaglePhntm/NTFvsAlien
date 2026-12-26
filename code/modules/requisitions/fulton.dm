/obj/item/fulton_extraction_pack
	name = "fulton extraction pack"
	desc = "A balloon that can be used to extract equipment or personnel. Anything not bolted down can be moved."
	icon = 'icons/obj/items/fulton.dmi'
	icon_state = "extraction_pack"
	worn_icon_state = "fulton"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/equipment/tools_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/equipment/tools_right.dmi',
	)
	w_class = WEIGHT_CLASS_NORMAL
	tool_behaviour = TOOL_FULTON
	resistance_flags = RESIST_ALL
	///Reference to the balloon vis obj effect
	var/atom/movable/vis_obj/fulton_balloon/baloon
	var/obj/effect/fulton_extraction_holder/holder_obj
	/// How many times you can use the fulton before it goes poof
	var/uses = 6

/obj/item/fulton_extraction_pack/examine(mob/user)
	. = ..()
	. += "It has [uses] uses remaining."


/obj/item/fulton_extraction_pack/Initialize(mapload)
	. = ..()
	baloon = new()
	holder_obj = new()


/obj/item/fulton_extraction_pack/Destroy()
	QDEL_NULL(baloon)
	QDEL_NULL(holder_obj)
	return ..()


/obj/item/fulton_extraction_pack/proc/extract(atom/movable/spirited_away, mob/living/user)
	if(!do_checks(spirited_away, user))
		return
	do_extract(spirited_away, user)
	var/list/datum/export_report/export_reports = spirited_away.supply_export(user.faction, user)
	var/points = 0
	var/dropship_points = 0
	for(var/datum/export_report/export_report in export_reports)
		points += export_report.points
		dropship_points += export_report.dropship_points
		SSpoints.export_history += export_report
	user.visible_message(span_notice("[user] finishes attaching [src] to [spirited_away] and activates it."),\
	span_notice("You attach the pack to [spirited_away] and activate it. This looks like it will yield [points ? points : "no"] point[points == 1 ? "" : "s"][dropship_points ? " and [dropship_points] dropship point[dropship_points == 1 ? "" : "s"]" : ""]."), null, 5)
	uses--
	if(uses < 1)
		user.temporarilyRemoveItemFromInventory(src) //Removes the item without qdeling it, qdeling it this early will break the rest of the procs
		moveToNullspace()

	if(ishuman(spirited_away))
		var/mob/living/carbon/human/liwwie = spirited_away
		if(LAZYLEN(liwwie.ckey_history)) //sell ai humans or husks ig
			var/turf/thespot = pick(GLOB.latejoinsurvivor) //gl
			switch(liwwie.faction)
				if(FACTION_CULT)
					thespot = pick(GLOB.latejoincult)
				if(FACTION_SOM)
					thespot = pick(GLOB.latejoinsom)
				if(FACTION_VSD)
					thespot = pick(GLOB.latejoinsurvivor)
				if(FACTION_MOTHELLIAN)
					thespot = pick(GLOB.latejoinmoff)
				if(FACTION_NANOTRASEN,FACTION_TERRAGOV)
					thespot = pick(GLOB.reclone_tp_spots)
				else
					thespot = pick(GLOB.latejoinsurvivor)
			liwwie.forceMove(thespot.loc)
			return
	if(!QDELETED(spirited_away))
		qdel(spirited_away)


/obj/item/fulton_extraction_pack/proc/do_checks(atom/movable/spirited_away, mob/user)
	if(user.do_actions)
		return FALSE
	if(active)
		balloon_alert(user, "Fulton not ready")
		return FALSE
	if(!isturf(spirited_away.loc))
		balloon_alert(user, "Must extract on the ground")
		return FALSE
	if(istype(spirited_away, /obj/item/disk))
		balloon_alert(user, "Disk would'nt survive a fulton.")
		return FALSE
	if(spirited_away.anchored)
		balloon_alert(user, "Cannot extract anchored")
		return FALSE
	var/area/bathhouse = get_area(spirited_away)
	if(bathhouse.ceiling >= CEILING_OBSTRUCTED)
		balloon_alert(user, "Cannot extract indoors")
		return FALSE
	user.visible_message(span_notice("[user] starts attaching [src] to [spirited_away]."),\
	span_notice("You start attaching the pack to [spirited_away]..."), null, 5)
	if(!do_after(user, 5 SECONDS, NONE, spirited_away, BUSY_ICON_HOSTILE, BUSY_ICON_DANGER))
		return FALSE
	return TRUE


/obj/item/fulton_extraction_pack/proc/do_extract(atom/movable/spirited_away, mob/user)
	active = TRUE

	holder_obj.appearance = spirited_away.appearance
	holder_obj.forceMove(spirited_away.loc)
	if(spirited_away.anchored)
		spirited_away.anchored = FALSE
	if(isliving(spirited_away))
		ADD_TRAIT(spirited_away, TRAIT_IMMOBILE, type)
	crate_fuckening()
	spirited_away.moveToNullspace()
	baloon.icon_state = initial(baloon.icon_state)
	holder_obj.vis_contents += baloon

	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), get_turf(holder_obj), 'sound/items/fultext_deploy.ogg', 50, TRUE), 0.4 SECONDS)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), get_turf(holder_obj), 'sound/items/fultext_launch.ogg', 50, TRUE), 7.4 SECONDS)

	addtimer(CALLBACK(src, PROC_REF(cleanup_extraction)), 8 SECONDS)
	if(ishuman(spirited_away))
		var/mob/living/carbon/human/spirited_away_human = spirited_away
		if(!spirited_away_human)
			return
		spirited_away_human.ImmobilizeNoChain(6.2 SECONDS)
		var/obj/item/radio/headset/mainship/headset = spirited_away_human.wear_ear
		if(istype(headset))
			headset.disable_locator(9 SECONDS)
		if(spirited_away_human.stat == CONSCIOUS)
			spirited_away_human.visible_message(span_notice("[spirited_away_human] lets out a yelp as they are suddenly lifted off the air!"), span_warning("You let out a yelp as you are suddenly lifted off the air!"), null, 5)
			addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), get_turf(holder_obj), 'ntf_modular/sound/misc/kirby_scream_meme.ogg', 50, FALSE), 6.25 SECONDS)

	flick("fulton_expand", baloon)
	baloon.icon_state = "fulton_balloon"
	animate(holder_obj, pixel_z = 0, time = 0.4 SECONDS)
	animate(pixel_z = 10, time = 2 SECONDS)
	animate(pixel_z = 15, time = 1 SECONDS)
	animate(pixel_z = 10, time = 1 SECONDS)
	animate(pixel_z = 15, time = 1 SECONDS)
	animate(pixel_z = 10, time = 1 SECONDS)
	animate(pixel_z = SCREEN_PIXEL_SIZE, time = 1 SECONDS)


/obj/item/fulton_extraction_pack/proc/cleanup_extraction()
	holder_obj.moveToNullspace()
	holder_obj.pixel_z = initial(pixel_z)
	holder_obj.vis_contents -= baloon
	baloon.icon_state = initial(baloon.icon_state)
	active = FALSE

/obj/item/fulton_extraction_pack/proc/crate_fuckening(var/atom/movable/spirited_away)
	if(istype(spirited_away, /obj/structure/closet))
		var/obj/structure/closet/scrate = spirited_away
		if(!scrate.welded && !scrate.locked)
			scrate.bust_open()
			balloon_alert_to_viewers("[scrate]'s contents spill as it tilts open!")

/obj/item/fulton_extraction_pack/tank
	name = "heavy tank fulton"
	desc = "A heavy duty balloon intended to be used to extract severely damaged tanks and other large vehicles."
	w_class = WEIGHT_CLASS_BULKY
	uses = 1

/obj/item/fulton_extraction_pack/tank/Initialize(mapload)
	. = ..()
	//even lower than a coder sprite
	var/matrix/M = new
	M.Scale(1.5, 1.5)
	transform = M

/obj/item/fulton_extraction_pack/tank/get_mechanics_info()
	. = ..()
	var/list/info_list = list()
	info_list += "<U>How to use:</U>"
	info_list += "1. Left click the wrecked vehicle with a stack of [ARMORED_WRECK_PLASTEEL_REQ] plasteel."
	info_list += "2. Left click the wrecked vehicle with the heavy vehicle fulton to attach it."
	info_list += "3. Once the fulton is attached, wrench the wrecked vehicle [ARMORED_WRECK_STAGE_MAX] times. Multiple people can do this action at the same time to speed up the process."
	info_list += "Once wrenching is complete, the fulton will automatically activate, extracting the vehicle."
	info_list += "The vehicle will be returned to the vehicle lift where it was originally purchased, in an operational state, ready for normal repairs and redeployment."

	. += jointext(info_list, "<br>")

/obj/item/fulton_extraction_pack/tank/extract(atom/movable/spirited_away, mob/living/user)
	if(!isarmoredvehicle(spirited_away))
		return ..()
	RegisterSignal(spirited_away, COMSIG_ARMORED_DO_EXTRACT, PROC_REF(extract_vehicle))
	RegisterSignal(spirited_away, COMSIG_ARMORED_DO_EXTRACT_FAKE, PROC_REF(extract_vehicle_fake))

	user.visible_message(span_notice("[user] finishes attaching [src] to [spirited_away], ready for fastening"),\
	span_notice("You attach the pack to [spirited_away], ready for fastening."), null, 5)

	user.temporarilyRemoveItemFromInventory(src) //Removes the item without qdeling it, qdeling it this early will break the rest of the procs
	moveToNullspace()

///Gets the wreck out of there
/obj/item/fulton_extraction_pack/tank/proc/extract_vehicle(obj/vehicle/sealed/armored/spirited_away, mob/living/user)
	SIGNAL_HANDLER
	do_extract(spirited_away, user)
	spirited_away.moveToNullspace()
	addtimer(CALLBACK(spirited_away, TYPE_PROC_REF(/obj/vehicle/sealed/armored, return_to_base)), 8 SECONDS)

/obj/item/fulton_extraction_pack/tank/proc/extract_vehicle_fake(obj/vehicle/sealed/armored/spirited_away, mob/living/user)
	SIGNAL_HANDLER
	var/turf/return_loc = spirited_away.loc
	do_extract(spirited_away, user)
	balloon_alert(user, "Will return here in 16 seconds!")
	addtimer(CALLBACK(src, PROC_REF(return_vehicle), spirited_away, user, return_loc), 16 SECONDS)

/obj/item/fulton_extraction_pack/tank/proc/return_vehicle(obj/vehicle/sealed/armored/spirited_away, mob/living/user, turf/return_loc)
	spirited_away.unwreck_vehicle()
	spirited_away.pixel_z = 400
	spirited_away.forceMove(return_loc)
	playsound(loc, 'sound/items/fultext_deploy.ogg', 30, TRUE)
	animate(spirited_away, time = 2 SECONDS, pixel_z = 0, easing=SINE_EASING|EASE_OUT, flags = ANIMATION_PARALLEL)
	sleep(2 SECONDS)
	playsound(spirited_away.loc, 'sound/effects/metal_crash.ogg', 50, TRUE)

/obj/effect/fulton_extraction_holder
	name = "fulton extraction holder"
	desc = "You shouldn't see this."
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

//Overrides.
/mob/living/carbon/xenomorph/fulton_act(mob/living/user, obj/item/tool)
	if(!SSpoints)
		balloon_alert(user, "Failed to link with destination")
		return TRUE

	var/obj/item/fulton_extraction_pack/ext_pack = tool
	ext_pack.extract(src, user)
	return TRUE

/mob/living/carbon/human/fulton_act(mob/living/user, obj/item/tool)
	if(!SSpoints)
		balloon_alert(user, "Failed to link with destination")
		return TRUE
	if(!can_sell_human_body(src, user.faction))
		balloon_alert(user, "High command not interested")
		return TRUE
	else if(istype(tool, /obj/item/fulton_extraction_pack/adminbus/advanced))
		var/obj/item/fulton_extraction_pack/adminbus/advanced/adv_pack = tool
		if(!adv_pack.linked_extraction_point)
			balloon_alert(user, "No extraction point linked")
			return TRUE
	var/obj/item/fulton_extraction_pack/ext_pack = tool
	ext_pack.extract(src, user)
	return TRUE


/obj/structure/table/fulton_act(mob/living/user, obj/item/tool)
	if(!flipped)
		return FALSE //Place it in.
	balloon_alert(user, "Cannot extract")
	return TRUE


/obj/structure/closet/fulton_act(mob/living/user, obj/item/tool)
	if(opened)
		return FALSE //Place it in.
	balloon_alert(user, "Cannot extract")
	return TRUE


/obj/structure/closet/crate/fulton_act(mob/living/user, obj/item/tool)
	if(opened)
		return FALSE //Place it in.

	if(!SSpoints)
		balloon_alert(user, "Failed to link with destination")
		return TRUE

	var/obj/item/fulton_extraction_pack/ext_pack = tool
	ext_pack.extract(src, user)
	return TRUE


/obj/item/fulton_extraction_pack/adminbus //For adminbusing and doing quests.
	tool_behaviour = null //We work on a different system here.
	var/obj/structure/fulton_extraction_point/linked_extraction_point
	var/list/allowed_target_tags = list() //List of valid tags for objects to extract.
	var/must_be_used_outdoors = TRUE
	var/do_after_time = 5 SECONDS
	var/require_living_to_be_dead = TRUE
	var/care_about_anchored = TRUE


/obj/item/fulton_extraction_pack/adminbus/Destroy()
	linked_extraction_point = null
	return ..()


/obj/item/fulton_extraction_pack/adminbus/preattack(atom/target, mob/user)
	if(!SSpoints && !linked_extraction_point) //cant have shit in detroit
		balloon_alert(user, "Failed to link with destination")
		return FALSE
	if(active)
		balloon_alert(user, "Fulton not ready")
		return FALSE
	if(istype(target, /obj/structure/closet))
		var/obj/structure/closet/target_closet = target
		if(!target_closet)
			return FALSE
		if(target_closet.opened)
			return FALSE
	if(ishuman(target))
		if(!can_sell_human_body(src, user.faction) && !linked_extraction_point)
			balloon_alert(user, "High command not interested")
			return FALSE
	if(isarmoredvehicle(target))
		balloon_alert(user, "Use specialized fulton")
		return FALSE
	if(!isturf(target.loc) || !ismovable(target))
		return FALSE
	. = TRUE
	if(istype(target, /obj/structure/fulton_extraction_point) || istype(target, /obj/item/supply_beacon))
		if(linked_extraction_point && linked_extraction_point == target)
			linked_extraction_point = null
			balloon_alert(user, "Extraction point unlinked")
		else
			linked_extraction_point = target
			balloon_alert(user, "Extraction point linked")
		return
	if(length(allowed_target_tags) && !(target.tag in allowed_target_tags))
		return
	if(must_be_used_outdoors)
		var/area/target_area = get_area(target)
		if(target_area.ceiling >= CEILING_OBSTRUCTED)
			balloon_alert(user, "Cannot extract indoors")
			return
	var/atom/movable/movable_target = target
	if(care_about_anchored && movable_target.anchored)
		balloon_alert(user, "Cannot extract anchored")
		return FALSE
	if(!do_after(user, do_after_time, NONE, target, BUSY_ICON_HOSTILE, BUSY_ICON_DANGER))
		return FALSE
	if(require_living_to_be_dead && isliving(target))
		var/mob/living/living_target = target
		if(living_target.stat == DEAD)
			return

	uses--
	if(uses < 1)
		user.temporarilyRemoveItemFromInventory(src) //Removes the item without qdeling it, qdeling it this early will break the rest of the procs
		moveToNullspace()

	do_extract(target, user)

	if(linked_extraction_point)
		sleep(8 SECONDS) //Wait for the fulton animation to finish
		var/turf/droploc = get_turf(linked_extraction_point)
		if(!droploc)
			if(isliving(movable_target))
				REMOVE_TRAIT(movable_target, TRAIT_IMMOBILE, type)
			return
		movable_target.forceMove(droploc)
		if(ishuman(movable_target))
			var/mob/living/carbon/human/movable_target_human = movable_target
			movable_target_human.ImmobilizeNoChain(4 SECONDS)
			movable_target_human.KnockdownNoChain(4 SECONDS)
		playsound(droploc, 'sound/items/fultext_deploy.ogg', 30, TRUE)
		var/image/fulton_image = image('icons/obj/items/fulton_balloon.dmi', src, "fulton_balloon")
		movable_target.pixel_z = 400
		movable_target.add_overlay(list(fulton_image))
		animate(movable_target, time = 4 SECONDS, pixel_z = 0, easing=SINE_EASING|EASE_OUT, flags = ANIMATION_PARALLEL)
		addtimer(CALLBACK(droploc, TYPE_PROC_REF(/turf, ceiling_debris)), 2.5 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(clean_fultondrop), movable_target, list(fulton_image)), 4 SECONDS)
		if(isliving(movable_target))
			REMOVE_TRAIT(movable_target, TRAIT_IMMOBILE, type)
	else
		if(ishuman(target))
			var/mob/living/carbon/human/liwwie = target
			if(LAZYLEN(liwwie.ckey_history))
				if(uses < 1)
					qdel(src)
				return
		qdel(target)
		if(uses < 1)
			qdel(src)

/// handles cleanup of post-animation stuff (ie just after it lands)
/obj/item/fulton_extraction_pack/adminbus/proc/clean_fultondrop(mob/living/carbon/human/movable_target, list/anim_overlays)
	movable_target.cut_overlay(anim_overlays)
	var/image/fulton_image = image('icons/obj/items/fulton_balloon.dmi', src, "fulton_retract")
	movable_target.add_overlay(list(fulton_image))
	sleep(4)
	movable_target.cut_overlay(list(fulton_image))
	if(uses < 1)
		QDEL_IN(src, 3 SECONDS)


/obj/vehicle/sealed/armored/fulton_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(!istype(tool, /obj/item/fulton_extraction_pack/tank))
		user.balloon_alert(user, "needs a bigger fulton!")
		return
	if((armored_flags & ARMORED_WRECK_PREP_STAGE_TWO))
		user.balloon_alert(user, "already attached!")
		return
	if(!(armored_flags & ARMORED_WRECK_PREP_STAGE_ONE))
		user.balloon_alert(user, "needs [ARMORED_WRECK_PLASTEEL_REQ] plasteel")
		return
	if(!do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	if((armored_flags & ARMORED_WRECK_PREP_STAGE_TWO))
		user.balloon_alert(user, "already attached!")
		return

	armored_flags |= ARMORED_WRECK_PREP_STAGE_TWO
	update_appearance(UPDATE_DESC)
	var/obj/item/fulton_extraction_pack/ext_pack = tool
	ext_pack.extract(src, user)
	return TRUE


/obj/structure/fulton_extraction_point
	name = "fulton recovery beacon"
	desc = "A beacon for the fulton recovery system. Activate a pack in your hand to link it to a beacon."
	icon = 'icons/obj/items/fulton.dmi'
	icon_state = "extraction_point"
	anchored = TRUE
	density = FALSE
	drag_delay = 0

/obj/structure/fulton_extraction_point/wrench_act(mob/living/user, obj/item/tool)
	if(!user.Adjacent(src))
		return
	playsound(loc, 'sound/items/ratchet.ogg', 25, 1)
	if(anchored)
		to_chat(user, span_notice("You unanchor [src]."))
		anchored = FALSE
	else
		to_chat(user, span_notice("You anchor [src]."))
		anchored = TRUE

/obj/item/fulton_extraction_pack/adminbus/advanced
	name = "advanced fulton extraction pack"
	desc = "An advanced balloon that can be used to extract specific equipment or personnel rather than directly selling them when linked to a fulton extraction point, unlinked it should function the same as a regular fulton. Anything not bolted down can be moved."
	color = COLOR_BRIGHT_BLUE
	tool_behaviour = TOOL_FULTON
	require_living_to_be_dead = FALSE

/obj/item/fulton_extraction_pack/adminbus/preattack(mob/user, atom/target)
	. = ..()
	if(linked_extraction_point)
		name = "[initial(name)] ([get_area_name(linked_extraction_point.loc)])"
	else
		name = initial(name)

/obj/item/fulton_extraction_pack/adminbus/advanced/get_mechanics_info()
	. = ..()
	var/list/info_list = list()
	info_list += "<U>How to use:</U>"
	info_list += "1. Left click a fulton recovery beacon often found in specific departments or can be ordered by requisitions."
	info_list += "2. Left click anything not bolted down, alive or not."
	info_list += "3. Send it home (Be careful when sending hostiles as they may cause damage)."
	info_list += "(Fultoning without having a linked beacon will attempt to instead sell the item/personnel/xeno to high command.)"
	info_list += "(Sending up unwelded crates will cause them to spill their contents.)"

	. += jointext(info_list, "<br>")
