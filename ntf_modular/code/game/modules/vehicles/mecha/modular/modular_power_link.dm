/*
 * The power coupling every exosuit has: a cable reel for plugging it into things. Someone outside drags the
 * exosuit onto an APC or a portable generator to plug it in, and again to unplug it. An APC either charges the
 * exosuit from its cell or gets charged by it: the pilot picks with the PLUG button, which also unplugs.
 * Generators don't have to be bolted down to run: the exosuit charges for as long as one's on. It works with
 * the exosuit's power off, so a dead one can still be plugged in. The cable reaches MECH_LINK_RANGE tiles.
 *
 * Walking off with a loose generator plugged in drags it along, which knocks it about and can pull the
 * exosuit off its feet. Strapped to a trailer it just rides behind.
 */

/// How far the cable reaches, and how far it stretches along a train of trailers.
#define MECH_LINK_RANGE 3
#define MECH_LINK_TRAILER_RANGE 8
/// Time to plug it in or unplug it by hand.
#define MECH_LINK_PLUG_TIME (1.5 SECONDS)
/// Charge moved to or from an APC per second.
#define MECH_LINK_RATE 60
/// Percent chance per tile that a dragged generator gets damaged, and the damage.
#define MECH_LINK_DRAG_DAMAGE_CHANCE 15
#define MECH_LINK_DRAG_DAMAGE 12
/// Percent chance per tile that a dragged generator trips the exosuit, before stability.
#define MECH_LINK_DRAG_TOPPLE 6

/obj/vehicle/sealed/mecha/modular
	var/datum/mech_power_link/power_link

/obj/vehicle/sealed/mecha/modular/Initialize(mapload)
	power_link = new(src)
	return ..()

/obj/vehicle/sealed/mecha/modular/Destroy()
	QDEL_NULL(power_link)
	return ..()

/obj/vehicle/sealed/mecha/modular/examine(mob/user)
	. = ..()
	if(power_link?.linked)
		. += span_notice("It's plugged into [power_link.linked]. Drag it there again to unplug it.")
	else
		. += span_notice("Drag it onto an APC or a portable generator to plug it in.")

/obj/vehicle/sealed/mecha/modular/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	var/obj/machinery/power/socket = power_link?.get_socket(over)
	if(!socket || !isliving(usr) || (usr in occupants))
		return ..()
	if(!is_out_of_reach(usr) && usr.modular_mech_can_reach(src))
		INVOKE_ASYNC(power_link, TYPE_PROC_REF(/datum/mech_power_link, plug_by_hand), socket, usr)

/datum/mech_power_link
	/// The exosuit it's part of.
	var/obj/vehicle/sealed/mecha/modular/mech
	/// The APC or generator it's plugged into.
	var/obj/machinery/power/linked
	/// MECH_LINK_DRAW or MECH_LINK_GIVE.
	var/mode = MECH_LINK_DRAW
	var/datum/beam/cable
	/// Charge moved in the last tick, for the HUD.
	var/last_flow = 0
	COOLDOWN_DECLARE(message_cooldown)

/datum/mech_power_link/New(obj/vehicle/sealed/mecha/modular/new_mech)
	mech = new_mech

/datum/mech_power_link/Destroy()
	unplug()
	mech = null
	return ..()

/datum/mech_power_link/proc/tell_pilots(message)
	if(LAZYLEN(mech.occupants))
		to_chat(mech.occupants, "[icon2html(mech, mech.occupants)][message]")

/datum/mech_power_link/proc/update_mech_hud()
	if(!QDELING(mech))
		mech.update_hud()

/// The generator or APC `target` is or holds, or null.
/datum/mech_power_link/proc/get_socket(atom/target)
	if(istype(target, /obj/machinery/power/apc) || istype(target, /obj/machinery/power/port_gen))
		return target
	// A generator on a trailer.
	if(istype(target, /obj/vehicle/train/cargo/trolley))
		return locate(/obj/machinery/power/port_gen) in target
	return null

/// TRUE if `socket` is on one of the trailers this exosuit is pulling.
/datum/mech_power_link/proc/is_on_own_trailer(obj/machinery/power/socket)
	var/obj/vehicle/train/car = socket.loc
	if(!istype(car))
		return FALSE
	var/obj/vehicle/train/pulled = mech.hitched_trailer
	while(pulled)
		if(pulled == car)
			return TRUE
		pulled = pulled.tow
	return FALSE

/datum/mech_power_link/proc/is_in_reach(obj/machinery/power/socket)
	return get_dist(mech, socket) <= (is_on_own_trailer(socket) ? MECH_LINK_TRAILER_RANGE : MECH_LINK_RANGE)

/// Why it can't be plugged into `socket`, or null if it can.
/datum/mech_power_link/proc/get_plug_problem(obj/machinery/power/socket)
	if(!is_in_reach(socket) || !(is_on_own_trailer(socket) || (get_turf(socket) in view(MECH_LINK_RANGE, mech))))
		return "[socket] is out of the cable's reach."
	if(!mech.is_wired())
		return "[mech]'s wiring is broken."
	var/obj/machinery/power/apc/apc = socket
	if(istype(apc) && (!apc.cell || (apc.machine_stat & (BROKEN|MAINT))))
		return "[apc] isn't working."
	return null

/// `user`, outside, runs the cable to `socket`, or takes it back out.
/datum/mech_power_link/proc/plug_by_hand(obj/machinery/power/socket, mob/living/user)
	var/problem = socket == linked ? null : get_plug_problem(socket)
	if(problem)
		to_chat(user, span_warning(problem))
		return FALSE
	var/unplugging = socket == linked
	if(!do_after(user, MECH_LINK_PLUG_TIME, NONE, mech, BUSY_ICON_GENERIC) || QDELETED(src) || QDELETED(socket) || mech.flying)
		return FALSE
	if(unplugging)
		if(socket != linked)
			return FALSE
		user.visible_message(span_notice("[user] unplugs [mech] from [socket]."), span_notice("You unplug [mech] from [socket]."))
		unplug("Unplugged from [socket].")
		return TRUE
	return plug_into(socket, user)

/datum/mech_power_link/proc/plug_into(obj/machinery/power/socket, mob/living/user)
	var/problem = get_plug_problem(socket)
	if(problem)
		if(user)
			to_chat(user, span_warning(problem))
		return FALSE
	unplug()
	linked = socket
	RegisterSignal(linked, COMSIG_QDELETING, PROC_REF(on_socket_lost))
	RegisterSignal(linked, COMSIG_MOVABLE_MOVED, PROC_REF(on_socket_moved))
	RegisterSignal(mech, COMSIG_MOVABLE_MOVED, PROC_REF(on_mech_moved))
	draw_cable()
	START_PROCESSING(SSobj, src)
	playsound(mech, 'sound/machines/click.ogg', 50, TRUE)
	var/obj/machinery/power/port_gen/generator = linked
	user?.visible_message(span_notice("[user] plugs [mech] into [linked]."), span_notice("You plug [mech] into [linked].[istype(generator) && !generator.active ? " It needs turning on." : ""]"))
	if(!istype(generator))
		tell_pilots(span_notice((mode == MECH_LINK_DRAW ? "Drawing power from [linked]." : "Giving power to [linked].")))
	else
		tell_pilots(span_notice((generator.active ? "Charging from [generator]." : "Plugged into [generator]. It needs turning on.")))
	update_mech_hud()
	return TRUE

/datum/mech_power_link/proc/draw_cable()
	QDEL_NULL(cable)
	if(!linked)
		return
	// Beams go between things on the map: one on a trailer is drawn to the trailer.
	var/atom/end = isturf(linked.loc) ? linked : linked.loc
	cable = mech.beam(end, icon = 'ntf_modular/icons/effects/power_cable.dmi', icon_state = "cable", max_distance = MECH_LINK_TRAILER_RANGE + 2)

/datum/mech_power_link/proc/unplug(reason)
	if(!linked)
		return
	UnregisterSignal(linked, list(COMSIG_QDELETING, COMSIG_MOVABLE_MOVED))
	UnregisterSignal(mech, COMSIG_MOVABLE_MOVED)
	linked = null
	last_flow = 0
	QDEL_NULL(cable)
	STOP_PROCESSING(SSobj, src)
	playsound(mech, 'sound/machines/click.ogg', 50, TRUE)
	if(reason)
		tell_pilots(span_notice(reason))
	update_mech_hud()

/datum/mech_power_link/proc/on_socket_lost()
	SIGNAL_HANDLER
	unplug("The other end of the power cable is gone.")

/// The cable stays in the generator as it's loaded onto a trailer or taken off one, and comes out if it's put
/// in anything else or carried out of reach.
/datum/mech_power_link/proc/on_socket_moved(obj/machinery/power/source, atom/old_loc)
	SIGNAL_HANDLER
	if(!isturf(source.loc) && !istype(source.loc, /obj/vehicle/train/cargo/trolley) || !is_in_reach(source))
		unplug("The power cable came unplugged.")
	else if(source.loc != old_loc && !(isturf(source.loc) && isturf(old_loc)))
		INVOKE_ASYNC(src, PROC_REF(draw_cable))

/*
 * Moving about with it plugged in.
 */

/datum/mech_power_link/proc/on_mech_moved()
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(follow_mech))

/// Drags a loose generator after the exosuit, and pulls the plug out of anything that can't follow.
/datum/mech_power_link/proc/follow_mech()
	if(!linked || QDELETED(mech))
		return
	if(istype(linked, /obj/machinery/power/port_gen) && isturf(linked.loc) && !linked.anchored && !mech.flying && get_dist(mech, linked) > 1)
		if(get_dist(mech, linked) <= MECH_LINK_RANGE && step_towards(linked, mech))
			knock_about_generator()
	if(linked && !is_in_reach(linked))
		mech.visible_message(span_warning("The power cable is yanked out of [linked]."))
		unplug("The power cable came unplugged.")

/datum/mech_power_link/proc/knock_about_generator()
	var/obj/machinery/power/port_gen/generator = linked
	if(prob(30))
		playsound(generator, 'sound/effects/metal_crash.ogg', 20, TRUE)
	if(prob(MECH_LINK_DRAG_DAMAGE_CHANCE))
		generator.visible_message(span_warning("[generator] bangs along the ground behind [mech]."))
		generator.take_damage(MECH_LINK_DRAG_DAMAGE, BRUTE, 0)
	if(!QDELETED(generator))
		mech.try_topple(MECH_LINK_DRAG_TOPPLE, "is dragged off balance by [generator]", MECH_FLIP_BACK)

/*
 * Moving power.
 */

/datum/mech_power_link/process(seconds_per_tick)
	if(!linked)
		return PROCESS_KILL
	if(!mech.is_wired())
		unplug("The exosuit's wiring is broken.")
		return PROCESS_KILL
	if(!is_in_reach(linked))
		unplug("The power cable came unplugged.")
		return PROCESS_KILL
	last_flow = 0
	if(istype(linked, /obj/machinery/power/port_gen))
		charge_from_generator(linked, seconds_per_tick)
	else
		trade_with_apc(linked, seconds_per_tick)
	update_mech_hud()

/datum/mech_power_link/proc/charge_from_generator(obj/machinery/power/port_gen/generator, seconds_per_tick)
	// One wired to the grid is already spending its power there.
	if(!generator.active || generator.powernet)
		return
	// Generators make their output once every machine tick, which is two seconds.
	last_flow = charge_mech(generator.power_gen * generator.power_output * GLOB.CELLRATE * seconds_per_tick / 2)

/// Puts up to `amount` into the exosuit's cells. Returns how much went in.
/datum/mech_power_link/proc/charge_mech(amount)
	amount = min(amount, mech.get_recharge_room())
	return amount > 0 && mech.give_power(amount) ? amount : 0

/datum/mech_power_link/proc/trade_with_apc(obj/machinery/power/apc/apc, seconds_per_tick)
	if(!apc.cell || (apc.machine_stat & (BROKEN|MAINT)))
		unplug("[apc] has stopped working.")
		return
	var/amount = MECH_LINK_RATE * seconds_per_tick
	if(mode == MECH_LINK_DRAW)
		amount = min(amount, apc.cell.charge)
		var/taken = amount > 0 ? charge_mech(amount) : 0
		if(taken)
			apc.cell.use(taken)
			last_flow = taken
		else if(amount <= 0)
			tell_pilots_slowly("[apc]'s cell is empty.")
		else
			unplug("Fully charged.")
		apc.queue_icon_update()
		return
	amount = min(amount, apc.cell.maxcharge - apc.cell.charge)
	if(amount <= 0)
		unplug("[apc] is fully charged.")
		return
	if(!mech.use_power(amount))
		unplug("Not enough power left to give.")
		return
	apc.cell.give(amount)
	last_flow = amount
	apc.queue_icon_update()

/datum/mech_power_link/proc/tell_pilots_slowly(message)
	if(!COOLDOWN_FINISHED(src, message_cooldown))
		return
	COOLDOWN_START(src, message_cooldown, 20 SECONDS)
	tell_pilots(span_warning(message))

/*
 * HUD.
 */

/// Green while power's moving, amber while it's only plugged in.
/atom/movable/screen/modular_mech/toggle/power_link
	name = "power coupling"
	label = "PLUG"

/atom/movable/screen/modular_mech/toggle/power_link/is_on()
	return owner.power_link?.last_flow > 0

/atom/movable/screen/modular_mech/toggle/power_link/update()
	. = ..()
	if(owner.power_link?.linked && !is_on())
		set_glow("#ffb000")

/atom/movable/screen/modular_mech/toggle/power_link/on_click(mob/user, list/modifiers)
	INVOKE_ASYNC(owner.power_link, TYPE_PROC_REF(/datum/mech_power_link, open_menu), user)

/// The cockpit's side of it. Plugging in is done from outside.
/datum/mech_power_link/proc/open_menu(mob/user)
	if(!linked)
		to_chat(user, "[icon2html(mech, user)][span_notice("Not plugged in. Someone outside has to drag the exosuit onto an APC or a portable generator.")]")
	var/list/choices = list("APC: [mode == MECH_LINK_DRAW ? "draw" : "give"]" = "mode")
	if(linked)
		choices["unplug from [linked.name]"] = "unplug"
	var/picked = modular_mech_pick(user, mech, choices)
	if(!picked || QDELETED(src) || !(user in mech.occupants) || user.incapacitated(TRUE))
		return
	switch(picked)
		if("unplug")
			unplug("Unplugged.")
		if("mode")
			mode = mode == MECH_LINK_DRAW ? MECH_LINK_GIVE : MECH_LINK_DRAW
			to_chat(user, "[icon2html(mech, user)][span_notice((mode == MECH_LINK_DRAW ? "APCs now charge the exosuit." : "The exosuit now charges APCs."))]")
	update_mech_hud()

/*
 * Portable generators run without being bolted down. They only feed the grid when they are.
 */

/obj/machinery/power/port_gen/process()
	if(!active || anchored)
		return ..()
	if(!HasFuel())
		TogglePower()
		return
	UseFuel()
	SEND_SIGNAL(src, COMSIG_PORTGEN_PROCESS)

/obj/machinery/power/port_gen/pacman/ui_data()
	. = ..()
	.["ready_to_boot"] = HasFuel()

/obj/machinery/power/port_gen/examine(mob/user)
	. = ..()
	. += span_notice("It runs without being bolted down, but only feeds the power grid when it is. Drag an exosuit onto it to charge the exosuit from it. If you have to take it with you, a trailer is kinder to it than dragging.")

#undef MECH_LINK_RANGE
#undef MECH_LINK_TRAILER_RANGE
#undef MECH_LINK_PLUG_TIME
#undef MECH_LINK_RATE
#undef MECH_LINK_DRAG_DAMAGE_CHANCE
#undef MECH_LINK_DRAG_DAMAGE
#undef MECH_LINK_DRAG_TOPPLE
