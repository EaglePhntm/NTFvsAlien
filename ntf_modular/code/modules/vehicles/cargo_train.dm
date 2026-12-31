/*
 * Cargo trains, working again: the tug can be driven, and the trolleys carry cargo and can be hitched to
 * the tug, to each other or to a modular exosuit.
 *
 * Weight is only added up when something changes (a trailer hitched, a crate loaded), never per step, so
 * a loaded train costs no more to move than an empty one.
 */

/// Time to load or unload something by hand.
#define TROLLEY_USE_TIME (1.5 SECONDS)
/// Percent chance to roll over for each corner taken with TROLLEY_TOP_HEAVY of cargo aboard.
#define TROLLEY_TIP_CHANCE 6
#define TROLLEY_TOP_HEAVY 6000
/// Percent chance for its cargo to come off when it rolls over.
#define TROLLEY_SPILL_CHANCE 70
/// Time to push a trolley back onto its wheels.
#define TROLLEY_RIGHT_TIME (5 SECONDS)
/// How much weight the tug pulls at full speed.
#define TUG_PULL 12000

/obj/vehicle/train/cargo
	/// Weight of the whole train, and how many cars it has. Only kept up to date on its first car.
	var/train_load = 0
	var/train_cars = 1

/// Weight this car adds to the train.
/obj/vehicle/train/cargo/proc/get_car_load()
	return get_tow_mass()

/// The front car of the train this is in.
/obj/vehicle/train/cargo/proc/get_train_head()
	var/obj/vehicle/train/car = src
	while(car.lead)
		car = car.lead
	return car

/// Adds up the train's weight again, after a car or some cargo came or went.
/obj/vehicle/train/cargo/proc/refresh_train()
	var/obj/vehicle/train/cargo/head = get_train_head()
	if(!istype(head))
		return
	head.train_load = 0
	head.train_cars = 0
	var/obj/vehicle/train/cargo/car = head
	while(istype(car))
		head.train_load += car.get_car_load()
		head.train_cars++
		car.update_car()
		car = car.tow
	head.on_train_changed()

/// The train this is the front car of changed weight or length.
/obj/vehicle/train/cargo/proc/on_train_changed()
	return

/obj/vehicle/train/cargo/attach_to(obj/vehicle/train/T, mob/user, silent = FALSE)
	var/obj/vehicle/train/cargo/other = T
	if(istype(other))
		var/obj/vehicle/train/cargo/head = other.get_train_head()
		if(head.train_cars + train_cars > TRAILER_MAX_CHAIN + 1)
			if(user)
				to_chat(user, span_warning("That train is long enough already."))
			return
	. = ..()
	refresh_train()

/obj/vehicle/train/cargo/unattach(mob/user, silent = FALSE)
	var/obj/vehicle/train/cargo/was_behind = lead
	. = ..()
	if(QDELETED(src))
		return
	refresh_train()
	if(istype(was_behind) && !QDELETED(was_behind))
		was_behind.refresh_train()

// Dragging one car onto another hitches it on behind, whichever way they face. Doing it again unhitches it.
/obj/vehicle/train/cargo/latch(obj/vehicle/train/T, mob/user, silent = FALSE)
	if(!user)
		return ..()
	if(!istype(T) || !Adjacent(T))
		return FALSE
	if(T.lead == src)
		T.unattach(user, silent)
		return TRUE
	// To the end of the train, not the middle.
	var/obj/vehicle/train/last_car = src
	while(last_car.tow && last_car.tow != T)
		last_car = last_car.tow
	T.attach_to(last_car.Adjacent(T) ? last_car : src, user, silent)
	return T.lead == last_car

/obj/vehicle/train/cargo/Destroy()
	var/obj/vehicle/train/cargo/behind = tow
	behind?.unattach(silent = TRUE)
	if(lead)
		unattach(silent = TRUE)
	return ..()

/*
 * The tug.
 */

/obj/vehicle/train/cargo/engine
	buckle_flags = CAN_BUCKLE
	max_buckled_mobs = 1
	charge_use = 2
	move_delay = 3
	max_integrity = 250

/obj/vehicle/train/cargo/engine/Destroy()
	QDEL_NULL(cell)
	QDEL_NULL(key)
	return ..()

/obj/vehicle/train/cargo/engine/get_car_load()
	return 0

/obj/vehicle/train/cargo/engine/examine(mob/user)
	. = ..()
	. += span_notice("Drag yourself onto it to drive, and drag a trolley onto it to hitch it on. Right-click it for the engine and the keys.")

/obj/vehicle/train/cargo/engine/on_train_changed()
	// Up to three times as slow once it's pulling far more than it should.
	move_delay = initial(move_delay) * (1 + clamp(train_load * TRAILER_ROLLING_DRAG / TUG_PULL, 0, 2))

/obj/vehicle/train/cargo/engine/turn_on()
	if(on || !key || !cell || cell.charge < charge_use)
		return
	on = TRUE
	. = ..()
	playsound(src, 'sound/machines/click.ogg', 40, TRUE)

/obj/vehicle/train/cargo/engine/turn_off()
	on = FALSE
	return ..()

/obj/vehicle/train/cargo/engine/post_buckle_mob(mob/living/M)
	. = ..()
	add_occupant(M)

/obj/vehicle/train/cargo/engine/post_unbuckle_mob(mob/living/M)
	. = ..()
	remove_occupant(M)

/obj/vehicle/train/cargo/engine/relaydrive(mob/living/user, direction)
	if(!COOLDOWN_FINISHED(src, cooldown_vehicle_move) || user.incapacitated())
		return FALSE
	if(!on)
		turn_on()
	if(!on)
		if(TIMER_COOLDOWN_FINISHED(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(user, span_warning((key ? "[src] is out of power." : "[src] has no key in it.")))
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	COOLDOWN_START(src, cooldown_vehicle_move, move_delay)
	set_glide_size(DELAY_TO_GLIDE_SIZE(move_delay))
	. = Move(get_step(src, direction), direction)
	if(.)
		cell.use(charge_use)

/obj/vehicle/train/cargo/engine/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/cell))
		if(cell)
			to_chat(user, span_warning("[src] already has a power cell. A crowbar gets it out."))
			return TRUE
		if(user.transferItemToLoc(I, src))
			cell = I
			to_chat(user, span_notice("You put [I] into [src]."))
		return TRUE
	return ..()

/obj/vehicle/train/cargo/engine/crowbar_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(!cell)
		to_chat(user, span_warning("[src] has no power cell."))
		return
	if(!tool.use_tool(src, user, 2 SECONDS, volume = 50) || !cell)
		return
	turn_off()
	to_chat(user, span_notice("You pry [cell] out of [src]."))
	cell.forceMove(drop_location())
	cell.update_appearance()
	user.put_in_hands(cell)
	cell = null

/*
 * The trolley.
 */

/obj/vehicle/train/cargo/trolley
	desc = "A flat trolley with a drawbar. Hitch it to a tug, another trolley or an exosuit, and strap something big to it."
	max_integrity = 250
	/// What's strapped to it. One thing at a time.
	var/atom/movable/cargo
	/// Weight of that.
	var/cargo_weight = 0
	/// It's on its side.
	var/rolled = FALSE
	/// Exosuit it's hitched to, if it's the first trolley.
	var/obj/vehicle/sealed/mecha/modular/hauler

/obj/vehicle/train/cargo/trolley/Destroy()
	hauler?.unhitch_trailer(silent = TRUE)
	var/turf/here = get_turf(src)
	if(here && !QDELETED(cargo))
		cargo.forceMove(here)
	cargo = null
	return ..()

/obj/vehicle/train/cargo/trolley/examine(mob/user)
	. = ..()
	if(rolled)
		. += span_warning("It's on its side. You could push it back onto its wheels with your hands.")
		return
	if(cargo)
		. += span_notice("Strapped to it: \a [cargo]. Click it with an empty hand to unload it.")
	else
		. += span_notice("Drag something big onto it to load it.")
	if(hauler || lead)
		. += span_notice("It's hitched to [hauler || lead]. Click it with an empty hand to unhitch it.")
	else
		. += span_notice("Drag it onto a tug, another trolley or an exosuit to hitch it on.")

/obj/vehicle/train/cargo/trolley/get_tow_mass()
	return ..() + cargo_weight

/obj/vehicle/train/cargo/trolley/get_towed_drag()
	return get_tow_mass() * (rolled ? 1.3 : TRAILER_ROLLING_DRAG)

/obj/vehicle/train/cargo/trolley/update_car()
	anchored = !!(lead || tow || hauler)

/obj/vehicle/train/cargo/trolley/on_train_changed()
	hauler?.set_trailer_load(train_load)

/obj/vehicle/train/cargo/trolley/update_overlays()
	. = ..()
	if(!cargo)
		return
	var/mutable_appearance/look = new(cargo)
	look.pixel_x = 0
	look.pixel_y = 0
	look.pixel_z = 5
	look.layer = layer + 0.02
	. += look

/// TRUE if `thing` can be strapped on.
/obj/vehicle/train/cargo/trolley/proc/can_load(atom/movable/thing)
	if(rolled || cargo || !isobj(thing) || thing.anchored || !isturf(thing.loc) && !istype(thing.loc, /obj/item/mecha_parts/mecha_equipment))
		return FALSE
	if(iseffect(thing) || isvehicle(thing) || LAZYLEN(thing.buckled_mobs) || thing.bound_width > ICON_SIZE_X || thing.bound_height > ICON_SIZE_Y)
		return FALSE
	if(isitem(thing))
		var/obj/item/item = thing
		return item.w_class >= WEIGHT_CLASS_HUGE
	return !istype(thing, /obj/structure/crate_rack)

/obj/vehicle/train/cargo/trolley/proc/load_cargo(atom/movable/thing)
	if(!can_load(thing))
		return FALSE
	thing.pulledby?.stop_pulling()
	thing.forceMove(src)
	cargo = thing
	cargo_weight = thing.get_physical_weight()
	update_appearance()
	refresh_train()
	return TRUE

/obj/vehicle/train/cargo/trolley/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != cargo)
		return
	cargo = null
	cargo_weight = 0
	if(QDELING(src))
		return
	update_appearance()
	refresh_train()

/obj/vehicle/train/cargo/trolley/proc/can_be_worked_by(mob/living/user)
	return isliving(user) && !user.incapacitated() && !isxeno(user) && Adjacent(user)

/obj/vehicle/train/cargo/trolley/MouseDrop_T(atom/movable/C, mob/user)
	if(istype(C, /obj/vehicle/train) || !isobj(C))
		return ..()
	if(!can_be_worked_by(user) || !user.Adjacent(C))
		return
	if(!can_load(C))
		to_chat(user, span_warning((cargo ? "[src] already has [cargo] on it." : "[C] won't fit on [src].")))
		return
	if(do_after(user, TROLLEY_USE_TIME, NONE, C, BUSY_ICON_GENERIC) && Adjacent(C) && load_cargo(C))
		user.visible_message(span_notice("[user] straps [C] to [src]."), span_notice("You strap [C] to [src]."))
		playsound(src, 'sound/effects/metalhit.ogg', 25, TRUE)

/obj/vehicle/train/cargo/trolley/attack_hand(mob/living/user)
	. = ..()
	if(. || !can_be_worked_by(user))
		return
	if(rolled)
		user.visible_message(span_notice("[user] starts pushing [src] back onto its wheels."), span_notice("You start pushing [src] back onto its wheels."))
		if(do_after(user, TROLLEY_RIGHT_TIME, NONE, src, BUSY_ICON_GENERIC))
			set_rolled(FALSE)
		return TRUE
	// A generator can be run where it stands.
	var/obj/machinery/power/port_gen/generator = cargo
	var/list/choices = list()
	if(istype(generator))
		choices[generator.active ? "turn off" : "turn on"] = "switch"
	if(cargo)
		choices["unload"] = "unload"
	if(hauler || lead)
		choices["unhitch"] = "unhitch"
	if(!length(choices))
		return
	var/atom/movable/was_aboard = cargo
	var/choice = length(choices) == 1 ? choices[choices[1]] : modular_mech_pick(user, src, choices)
	if(choice && can_be_worked_by(user) && (choice == "unhitch" || was_aboard == cargo))
		do_by_hand(choice, user)
	return TRUE

/// Does what `user` picked: "switch" a generator, "unload" or "unhitch".
/obj/vehicle/train/cargo/trolley/proc/do_by_hand(choice, mob/living/user)
	switch(choice)
		if("unhitch")
			unattach(user)
		if("switch")
			var/obj/machinery/power/port_gen/generator = cargo
			if(!istype(generator))
				return
			if(!generator.active && !generator.HasFuel())
				to_chat(user, span_warning("[generator] has no fuel."))
				return
			generator.TogglePower()
			user.visible_message(span_notice("[user] turns [generator] [generator.active ? "on" : "off"]."))
		if("unload")
			var/atom/movable/unloading = cargo
			if(!unloading || !do_after(user, TROLLEY_USE_TIME, NONE, src, BUSY_ICON_GENERIC) || unloading != cargo)
				return
			unloading.forceMove(get_turf(user))
			user.visible_message(span_notice("[user] unloads [unloading] from [src]."), span_notice("You unload [unloading] from [src]."))

// Off whatever's pulling it, an exosuit included.
/obj/vehicle/train/cargo/trolley/unattach(mob/user, silent = FALSE)
	if(hauler)
		return hauler.unhitch_trailer(user, silent)
	return ..()

// The exosuit's crew can do it from inside.
/obj/vehicle/train/cargo/trolley/AltClick(mob/living/user)
	if(!(hauler || lead) || !can_be_worked_by(user) && !(user in hauler?.occupants))
		return ..()
	unattach(user)

/obj/vehicle/train/cargo/trolley/accept_from_clamp(atom/movable/thing)
	return load_cargo(thing)

/obj/vehicle/train/cargo/trolley/get_clamp_cargo()
	return cargo

/*
 * Following along, and rolling over.
 */

/obj/vehicle/train/cargo/trolley/Move(atom/newloc, direction, glide_size_override)
	var/old_dir = dir
	var/atom/movable/puller = lead || hauler
	if(puller)
		glide_size_override ||= puller.glide_size
	. = ..()
	if(!. || rolled || !cargo_weight || !puller || dir == old_dir || dir == REVERSE_DIR(old_dir))
		return
	// Top-heavy in a corner.
	if(prob(TROLLEY_TIP_CHANCE * min(cargo_weight / TROLLEY_TOP_HEAVY, 2)))
		roll_over(old_dir)

/obj/vehicle/train/cargo/trolley/proc/set_rolled(new_state)
	rolled = new_state
	animate(src, transform = rolled ? matrix().Turn(pick(80, -80)) : matrix(), time = 0.3 SECONDS, easing = rolled ? (BOUNCE_EASING | EASE_OUT) : SINE_EASING)

/// Rolls over towards `roll_dir`. Its cargo may come off, and it comes off its hitch.
/obj/vehicle/train/cargo/trolley/proc/roll_over(roll_dir)
	if(rolled || !isturf(loc))
		return FALSE
	roll_dir ||= pick(GLOB.cardinals)
	if(ISDIAGONALDIR(roll_dir))
		roll_dir &= pick(NORTH|SOUTH, EAST|WEST)
	visible_message(span_danger("[src] rolls over!"), blind_message = span_hear("You hear a heavy crash!"))
	playsound(src, 'sound/effects/bang.ogg', 60, TRUE)
	set_rolled(TRUE)
	hauler?.unhitch_trailer(silent = TRUE)
	if(lead)
		unattach(silent = TRUE)
	var/obj/vehicle/train/cargo/behind = tow
	behind?.unattach(silent = TRUE)
	var/turf/beside = get_step(src, roll_dir)
	if(beside && !beside.density)
		crush_people(beside, src, 25 + cargo_weight / 300)
	if(cargo && prob(TROLLEY_SPILL_CHANCE))
		var/obj/thing = cargo
		thing.forceMove(loc)
		if(istype(thing, /obj/structure/closet/crate))
			drop_crate(thing, roll_dir, 1)
		else
			hurl(thing, beside || loc, 2, 3, 25)
			thing.take_damage(thing.max_integrity * 0.15, BRUTE)
	take_damage(20, BRUTE)
	return TRUE

/obj/vehicle/train/cargo/trolley/ex_act(severity)
	. = ..()
	if(!QDELETED(src) && prob((EXPLODE_WEAK - severity) * 25))
		roll_over(pick(GLOB.cardinals))

/obj/vehicle/train/cargo/trolley/hitby(atom/movable/AM, speed = 5)
	. = ..()
	if(!QDELETED(src) && prob(clamp(AM.get_physical_weight() * speed / 5 / get_tow_mass() * 40, 0, 80)))
		roll_over(AM.dir)

/*
 * Behind an exosuit.
 */

/obj/vehicle/sealed/mecha/modular
	/// First trailer hitched on behind.
	var/obj/vehicle/train/cargo/trolley/hitched_trailer
	/// Weight of the whole train behind it.
	var/trailer_load = 0
	/// More than its legs can pull.
	var/trailer_too_heavy = FALSE

/obj/vehicle/sealed/mecha/modular/MouseDrop_T(atom/movable/dropping, mob/user)
	if(!istype(dropping, /obj/vehicle/train/cargo/trolley))
		return ..()
	if(!isliving(user) || user.incapacitated() || !user.Adjacent(src) || !user.Adjacent(dropping))
		return
	if(dropping == hitched_trailer)
		unhitch_trailer(user)
		return
	hitch_trailer(dropping, user)

/// Hitches `trailer`, and whatever's behind it, on behind the exosuit.
/obj/vehicle/sealed/mecha/modular/proc/hitch_trailer(obj/vehicle/train/cargo/trolley/trailer, mob/user)
	var/problem
	if(hitched_trailer)
		problem = "[src] is already pulling [hitched_trailer]. Hitch the next one on behind that."
	else if(trailer.lead || trailer.hauler)
		problem = "[trailer] is already hitched to something."
	else if(trailer.rolled)
		problem = "[trailer] is on its side."
	else if(flipped)
		problem = "[src] has fallen over."
	else if(get_dist(src, trailer) != 1)
		problem = "[trailer] is too far from [src]."
	if(problem)
		if(user)
			to_chat(user, span_warning(problem))
		return FALSE
	hitched_trailer = trailer
	trailer.hauler = src
	trailer.RegisterSignal(src, COMSIG_MOVABLE_MOVED, TYPE_PROC_REF(/obj/vehicle/train/cargo/trolley, on_hauler_moved))
	visible_message(span_notice("[user || src] hitches [trailer] to [user ? src : "itself"]."))
	if(user)
		to_chat(user, span_notice("Click [trailer] with an empty hand to unhitch it again."))
	playsound(src, 'sound/items/ratchet.ogg', 40, TRUE)
	trailer.refresh_train()
	return TRUE

/obj/vehicle/sealed/mecha/modular/proc/unhitch_trailer(mob/user, silent = FALSE, message)
	var/obj/vehicle/train/cargo/trolley/trailer = hitched_trailer
	if(!trailer)
		return FALSE
	hitched_trailer = null
	trailer.hauler = null
	trailer.UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
	set_trailer_load(0)
	if(!QDELETED(trailer))
		trailer.refresh_train()
	if(!silent)
		visible_message(span_notice((message || "[trailer] is unhitched from [src].")))
		playsound(src, 'sound/items/ratchet.ogg', 40, TRUE)
	return TRUE

/obj/vehicle/train/cargo/trolley/proc/on_hauler_moved(obj/vehicle/sealed/mecha/modular/source, atom/old_loc)
	SIGNAL_HANDLER
	ASYNC
		source.pull_trailer(old_loc)

/// Brings the train along after a step.
/obj/vehicle/sealed/mecha/modular/proc/pull_trailer(atom/old_loc)
	if(!hitched_trailer)
		return
	if(!isturf(loc))
		unhitch_trailer(message = "[hitched_trailer] comes off its hitch!")
		return
	if(get_dist(src, hitched_trailer) <= 1 && loc.z == hitched_trailer.z)
		return
	if(isturf(old_loc) && get_dist(hitched_trailer, old_loc) <= 1)
		hitched_trailer.Move(old_loc, get_dir(hitched_trailer, old_loc))
	// Stuck on something, or left behind.
	if(hitched_trailer && (get_dist(src, hitched_trailer) > 1 || loc.z != hitched_trailer.z))
		unhitch_trailer(message = "[hitched_trailer] is wrenched off its hitch!")

/obj/vehicle/sealed/mecha/modular/proc/set_trailer_load(new_load)
	trailer_load = new_load
	if(!QDELING(src))
		refresh_movement()

// The more it's pulling for its size, the slower it goes, until it can't at all.
/obj/vehicle/sealed/mecha/modular/refresh_movement()
	. = ..()
	trailer_too_heavy = FALSE
	if(!trailer_load)
		return
	var/strain = trailer_load * TRAILER_ROLLING_DRAG / max(get_tow_mass() * get_leg_traction(), 1)
	trailer_too_heavy = strain > 1.5
	move_delay *= 1 + min(strain, 1.5)

/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(trailer_too_heavy)
		if(!TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(occupants, "[icon2html(src, occupants)][span_warning("[src] can't pull that much weight. Unhitch or unload a trailer.")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	return ..()

// Going down, it can take the trailer with it.
/obj/vehicle/sealed/mecha/modular/fall_over(side, cause = "topples")
	. = ..()
	if(. && !QDELETED(src) && hitched_trailer && prob(35))
		hitched_trailer.roll_over(flip_dir)

/obj/vehicle/sealed/mecha/modular/examine(mob/user)
	. = ..()
	if(hitched_trailer)
		. += span_notice("It's pulling [hitched_trailer.train_cars] trailer\s.")

/obj/vehicle/sealed/mecha/modular/Destroy()
	unhitch_trailer(silent = TRUE)
	return ..()

/// The trailer it could hitch up right now, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_trailer_in_reach()
	for(var/obj/vehicle/train/cargo/trolley/trailer in orange(1, src))
		if(!trailer.lead && !trailer.hauler && !trailer.rolled)
			return trailer

#undef TROLLEY_USE_TIME
#undef TROLLEY_TIP_CHANCE
#undef TROLLEY_TOP_HEAVY
#undef TROLLEY_SPILL_CHANCE
#undef TROLLEY_RIGHT_TIME
#undef TUG_PULL
