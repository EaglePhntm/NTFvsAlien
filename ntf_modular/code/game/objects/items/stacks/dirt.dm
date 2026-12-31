/*
 * Dirt. What a shovel digs up stays in the world: dumped, it makes a pile, which fills sandbags or goes
 * back into a trench. Sandbags give their dirt back when they're emptied or their barricade is destroyed.
 * Snow has its own piles (/obj/item/stack/snow).
 */

/// Colours for each kind of dirt, for piles and trenches.
GLOBAL_LIST_INIT(dirt_colours, list("[DIRT_TYPE_GROUND]" = "#8a6a4a", "[DIRT_TYPE_MARS]" = "#a8603c", "[DIRT_TYPE_LAVALAND]" = "#7a6d6a"))

/obj/item/stack/dirt
	name = "dirt pile"
	desc = "A heap of loose dirt. Fill sandbags from it, shovel it up, or tip it back into a trench."
	singular_name = "shovelful"
	icon = 'ntf_modular/icons/turf/trench.dmi'
	icon_state = "pile_2"
	color = "#8a6a4a"
	w_class = WEIGHT_CLASS_HUGE
	force = 2
	throw_speed = 1
	throw_range = 1
	max_amount = 100
	merge_type = /obj/item/stack/dirt
	/// DIRT_TYPE_*
	var/dirt_type = DIRT_TYPE_GROUND

/obj/item/stack/dirt/mars
	color = "#a8603c"
	merge_type = /obj/item/stack/dirt/mars
	dirt_type = DIRT_TYPE_MARS

/obj/item/stack/dirt/lavaland
	color = "#7a6d6a"
	merge_type = /obj/item/stack/dirt/lavaland
	dirt_type = DIRT_TYPE_LAVALAND

/obj/item/stack/dirt/update_icon_state()
	. = ..()
	switch(amount)
		if(-INFINITY to 9)
			icon_state = "pile_1"
		if(10 to 39)
			icon_state = "pile_2"
		else
			icon_state = "pile_3"

/obj/item/stack/dirt/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/tool/shovel))
		shovel_up(I, user)
		return TRUE
	if(istype(I, /obj/item/stack/sandbags_empty))
		var/obj/item/stack/sandbags_empty/bags = I
		bags.fill_from_pile(src, user)
		return TRUE
	return ..()

/// A shovel takes a load from the pile, or adds its own to it.
/obj/item/stack/dirt/proc/shovel_up(obj/item/tool/shovel/shovel, mob/user)
	if(shovel.folded)
		to_chat(user, span_warning("You must unfold your shovel first!"))
		return
	if(!isturf(loc) || user.do_actions)
		return
	playsound(user, 'sound/effects/thud.ogg', 40, TRUE, 6)
	if(shovel.dirt_amt)
		drop_dirt(loc, shovel.dirt_amt, shovel.dirt_type)
		shovel.dirt_amt = 0
		shovel.update_appearance(UPDATE_ICON)
		return
	if(!do_after(user, shovel.shovelspeed, NONE, src, BUSY_ICON_BUILD) || shovel.dirt_amt)
		return
	shovel.dirt_type = dirt_type
	shovel.dirt_amt = min(shovel.dirt_amt_per_dig, get_amount())
	shovel.update_appearance(UPDATE_ICON)
	use(shovel.dirt_amt)

// Tipping it by hand into a trench.
/obj/item/stack/dirt/afterattack(atom/target, mob/user, proximity)
	. = ..()
	var/turf/open/floor/plating/ground/trench/trench = target
	if(!proximity || !istype(trench) || user.do_actions)
		return
	if(!do_after(user, 2 SECONDS, TRUE, trench, BUSY_ICON_BUILD) || !istype(trench))
		return
	var/used = trench.fill_in(get_amount(), user)
	if(used)
		use(used)

/// Leaves `amount` of dirt on `where`, on the piles already there first.
/proc/drop_dirt(turf/where, amount, dirt_type = DIRT_TYPE_GROUND)
	if(!where || amount <= 0)
		return
	var/pile_type
	switch(dirt_type)
		if(DIRT_TYPE_SNOW)
			pile_type = /obj/item/stack/snow
		if(DIRT_TYPE_MARS)
			pile_type = /obj/item/stack/dirt/mars
		if(DIRT_TYPE_LAVALAND)
			pile_type = /obj/item/stack/dirt/lavaland
		else
			pile_type = /obj/item/stack/dirt
	for(var/obj/item/stack/pile in where)
		if(pile.type != pile_type || QDELETED(pile))
			continue
		var/added = min(amount, pile.max_amount - pile.amount)
		if(added > 0 && pile.add(added))
			amount -= added
		if(amount <= 0)
			return
	while(amount > 0)
		// Built off the map: a pile landing on a full one would try to merge.
		var/obj/item/stack/pile = new pile_type(null, 1)
		pile.amount = min(amount, pile.max_amount)
		amount -= pile.amount
		pile.forceMove(where)
		pile.update_appearance()

/*
 * Sandbags.
 */

/// Fills up to `available` bags. Returns how much dirt went in.
/obj/item/stack/sandbags_empty/proc/fill_bags(available, mob/user, turf/where)
	var/filling = min(available, get_amount())
	if(filling <= 0)
		return 0
	where ||= get_turf(user) || get_turf(src)
	playsound(where, SFX_RUSTLE, 30, TRUE, 6)
	use(filling)
	. = filling
	while(filling > 0)
		var/obj/item/stack/sandbags/bags = new(where)
		bags.add(min(filling, bags.max_amount) - 1)
		filling -= bags.get_amount()
		for(var/obj/item/stack/sandbags/others in where)
			if(others != bags && !QDELETED(bags))
				bags.merge(others)

/// Fills as many bags from a pile of dirt as either will stretch to.
/obj/item/stack/sandbags_empty/proc/fill_from_pile(obj/item/stack/pile, mob/user)
	if(user.do_actions)
		return
	if(!do_after(user, 1 SECONDS, NONE, pile, BUSY_ICON_BUILD) || QDELETED(src))
		return
	var/filled = fill_bags(pile.get_amount(), user)
	if(filled)
		pile.use(filled)

/obj/item/stack/sandbags_empty/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/dirt))
		fill_from_pile(I, user)
		return TRUE
	return ..()

// The dirt out of emptied bags lands on the ground.
/obj/item/stack/sandbags/attack_self_alternate(mob/user)
	var/before = get_amount()
	. = ..()
	drop_dirt(get_turf(user), before - max(get_amount(), 0))

// And so does what was in the bags of a barricade that don't survive it.
/obj/structure/barricade/sandbags/return_stack(disassembled = TRUE)
	. = ..()
	var/saved = 0
	for(var/obj/item/stack/sandbags/bags in .)
		saved += bags.get_amount()
	drop_dirt(get_turf(src), stack_amount - saved)

/*
 * Shovels. Left-click digs and dumps as before; dumped dirt now makes a pile. Right-click on open ground
 * digs a trench tile, and on a trench tile cuts its edges down into a ramp.
 */

/obj/item/tool/shovel/examine(mob/user)
	. = ..()
	. += span_notice("Right-click dirt, sand or snow with it to dig a trench, or a trench to cut a ramp into it.")

/obj/item/tool/shovel/attack_self(mob/user)
	if(dirt_amt && dirt_type != DIRT_TYPE_SNOW)
		drop_dirt(get_turf(user), dirt_amt, dirt_type)
	return ..()

/obj/item/tool/shovel/afterattack(atom/target, mob/user, proximity)
	var/turf/target_turf = target
	if(!proximity || folded || user.do_actions || !istype(target_turf))
		return ..()
	var/turf/open/floor/plating/ground/trench/trench = target_turf
	if(istype(trench))
		if(dirt_amt && dirt_type != DIRT_TYPE_SNOW)
			playsound(user, SFX_RUSTLE, 30, TRUE, 6)
			dirt_amt -= trench.fill_in(dirt_amt, user)
			update_appearance(UPDATE_ICON)
		else if(!dirt_amt && trench.fill)
			trench.dig_out_fill(src, user)
		return
	if(dirt_amt && dirt_type != DIRT_TYPE_SNOW && isopenturf(target_turf))
		balloon_alert(user, "dumping dirt")
		playsound(user, SFX_RUSTLE, 30, TRUE, 6)
		drop_dirt(target_turf, dirt_amt, dirt_type)
		dirt_amt = 0
		update_appearance(UPDATE_ICON)
		return
	return ..()

/obj/item/tool/shovel/afterattack_alternate(atom/target, mob/user, has_proximity, click_parameters)
	. = ..()
	var/turf/target_turf = target
	if(!has_proximity || !istype(target_turf) || user.do_actions)
		return
	if(folded)
		to_chat(user, span_warning("You must unfold [src] first!"))
		return
	var/turf/open/floor/plating/ground/trench/trench = target_turf
	var/ramping = istype(trench)
	if(ramping && trench.is_ramp)
		to_chat(user, span_notice("That's already a ramp."))
		return
	var/problem = ramping ? null : target_turf.get_trench_problem()
	if(problem)
		to_chat(user, span_warning(problem))
		return
	user.visible_message(span_notice("[user] starts digging [ramping ? "a ramp into" : "a trench in"] [target_turf]."), span_notice("You start digging [ramping ? "a ramp into" : "a trench in"] [target_turf]."))
	for(var/i in 1 to (ramping ? TRENCH_RAMP_STROKES : TRENCH_DIG_STROKES))
		playsound(user, 'sound/effects/thud.ogg', 40, TRUE, 6)
		if(!do_after(user, shovelspeed, NONE, target_turf, BUSY_ICON_BUILD))
			return
	if(ramping)
		trench = target_turf
		if(istype(trench))
			trench.make_ramp()
		return
	if(!target_turf.get_trench_problem())
		var/turf/open/ground = target_turf
		ground.dig_trench(get_spoil_turf(ground, user))
