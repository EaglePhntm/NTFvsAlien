#define TESLA_TURRET_MAX_RANGE 6
///How many targets it can hit per activation
#define TESLA_TURRET_MAX_TARGETS 3
#define TESLA_TURRET_COST_PASSIVE 25
#define TESLA_TURRET_COST_ACTIVE 100
///Most charge it puts back in its battery from the power grid per process
#define TESLA_TURRET_RECHARGE 50

/obj/item/tesla_turret
	name = "tesla turret"
	desc = "A turret that drains plasma of nearby xenomorphs."
	icon = 'icons/obj/machines/deployable/sentry/tesla.dmi'
	icon_state = "tesla_coil_handheld"
	max_integrity = 200

	/// Variables to be used by the deployable, are moved into the deployable when deployed and back when undeployed.
	/// Range, duh.
	var/max_range = TESLA_TURRET_MAX_RANGE
	/// Battery to run on
	var/obj/item/cell/battery
	/// Cost for having active but doing nothing
	var/passive_cost = TESLA_TURRET_COST_PASSIVE
	/// Cost PER XENO to drain on shock
	var/active_cost = TESLA_TURRET_COST_ACTIVE

/obj/item/tesla_turret/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/deployable_item, /obj/machinery/deployable/tesla_turret, 2 SECONDS, 4 SECONDS)

/obj/item/tesla_turret/Destroy()
	QDEL_NULL(battery)
	return ..()

/obj/item/tesla_turret/examine(mob/user)
	. = ..()
	if(!in_range(src, user))
		return
	if(!battery)
		. += span_warning("It lacks a battery and will not turn on.")
		return
	. += span_notice("There is \a [battery] inside. [battery.charge]/[battery.maxcharge] left.")
	. += span_notice("Cell energy : [DisplayEnergyFrac(battery.charge * (2/GLOB.CELLRATE), battery.maxcharge * (2/GLOB.CELLRATE))]")
	. += span_notice("<b>Use</b> inhand or <b>Right-click</b> to remove it.")

/obj/item/tesla_turret/get_mechanics_info()
	. = ..()
	. += "<blockquote style='outline: #9ebcd8 solid 1px; padding-left:3px'>"
	. += "It has a range of <b>[max_range]</b> tile\s."
	. += "<br>"
	. += "It can affect a maximum of <b>[TESLA_TURRET_MAX_TARGETS]</b> xeno\s at a time."
	. += "<br>"
	. += "It passively uses <b>[passive_cost]</b> power."
	. += "<br>"
	. += "It will drain <b>[active_cost]</b> power per xenomorph hit."
	. += "</blockquote>"

/obj/item/tesla_turret/attack_self(mob/living/user)
	. = ..()
	if(!in_range(src, user))
		return
	if(!battery)
		balloon_alert(user, "no battery!")
		return
	user.put_in_hands(battery)
	balloon_alert(user, "removed battery")
	battery = null

/obj/item/tesla_turret/attack_hand_alternate(mob/living/user)
	. = ..()
	if(!in_range(src, user))
		return
	if(!battery)
		balloon_alert(user, "no battery!")
		return
	user.put_in_hands(battery)
	balloon_alert(user, "removed battery")
	battery = null

/obj/item/tesla_turret/attackby(obj/item/cell/inserting_item, mob/user, params)
	. = ..()
	if(!istype(inserting_item))
		return
	if(istype(inserting_item, /obj/item/cell/lasgun))
		balloon_alert(user, "won't fit!")
		return
	if(battery)
		balloon_alert(user, "already has one!")
		return
	if(!user.temporarilyRemoveItemFromInventory(inserting_item))
		return

	battery = inserting_item
	battery.moveToNullspace()
	return TRUE

/obj/machinery/deployable/tesla_turret
	icon = 'icons/obj/machines/deployable/sentry/tesla.dmi'
	icon_state = "defense_base_off"
	base_icon_state = "defense_base"
	density = TRUE
	anchored = TRUE
	resistance_flags = XENO_DAMAGEABLE
	allow_pass_flags = PASSABLE
	hud_possible = list(MACHINE_HEALTH_HUD, MACHINE_AMMO_HUD)
	/// Range, duh.
	var/max_range = TESLA_TURRET_MAX_RANGE
	/// Battery to run on
	var/obj/item/cell/battery
	/// Is this running
	VAR_PRIVATE/active = FALSE
	/// Cost for having active but doing nothing
	var/passive_cost = TESLA_TURRET_COST_PASSIVE
	/// Cost PER XENO to drain on shock
	var/active_cost = TESLA_TURRET_COST_ACTIVE

/obj/machinery/deployable/tesla_turret/Initialize(mapload, obj/item/tesla_turret/internal_item, mob/deployer)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	if(internal_item)
		max_range = internal_item.max_range
		passive_cost = internal_item.passive_cost
		active_cost = internal_item.active_cost

		battery = internal_item.battery
		internal_item.battery = null
	// Cables under it are drawn with a node.
	GLOB.wire_node_generating_types[type] = TRUE
	update_cable_icons_on_turf(get_turf(src))
	update_appearance(UPDATE_ICON)

/obj/machinery/deployable/tesla_turret/Destroy()
	QDEL_NULL(battery)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(update_cable_icons_on_turf), get_turf(src)), 3)
	return ..()

/// The power cable under it, or null.
/obj/machinery/deployable/tesla_turret/proc/get_wire()
	var/turf/below = get_turf(src)
	var/obj/structure/cable/wire = below?.get_cable_node()
	return wire?.powernet ? wire : null

/// Charge the cable under it can spare right now, in battery units.
/obj/machinery/deployable/tesla_turret/proc/get_wire_charge()
	var/obj/structure/cable/wire = get_wire()
	var/datum/powernet/grid = wire?.powernet
	return grid ? max(grid.avail - grid.load - grid.delayedload, 0) * GLOB.CELLRATE : 0

/// Everything it has to run on: the grid, then the battery.
/obj/machinery/deployable/tesla_turret/proc/get_total_charge()
	return get_wire_charge() + (battery ? battery.charge : 0)

/// Uses `amount` of charge, from the grid first. Returns FALSE, using nothing, if there isn't enough.
/obj/machinery/deployable/tesla_turret/proc/draw_charge(amount)
	if(get_total_charge() < amount)
		return FALSE
	var/from_grid = draw_from_wire(amount)
	if(amount > from_grid)
		battery.use(amount - from_grid)
	return TRUE

/// Takes up to `amount` of charge off the grid. Returns how much it got.
/obj/machinery/deployable/tesla_turret/proc/draw_from_wire(amount)
	. = min(amount, get_wire_charge())
	if(. > 0)
		var/obj/structure/cable/wire = get_wire()
		wire.add_delayedload(. / GLOB.CELLRATE)

/obj/machinery/deployable/tesla_turret/examine(mob/user)
	. = ..()
	if(!in_range(src, user))
		return
	if(get_wire())
		. += span_notice("It's wired to the power grid, which [get_wire_charge() >= passive_cost ? "can run it" : "doesn't have the power to run it"].")
	else
		. += span_notice("It could run off the power grid, with a powered cable under it. Use a cable coil on it to lay one.")
	if(active)
		. += span_warning("It is currently active.")
	if(!battery)
		. += span_warning("It has no battery.")
		return
	. += span_notice("There is \a [battery] inside. [battery.charge]/[battery.maxcharge] left.")
	. += span_notice("Cell energy : [DisplayEnergyFrac(battery.charge * (2/GLOB.CELLRATE), battery.maxcharge * (2/GLOB.CELLRATE))]")
	. += span_notice("<b>Right-click</b> to remove it.")

/obj/machinery/deployable/tesla_turret/get_mechanics_info()
	. = ..()
	. += "<blockquote style='outline: #9ebcd8 solid 1px; padding-left:3px'>"
	. += "It has a range of <b>[max_range]</b> tile\s."
	. += "<br>"
	. += "It can affect a maximum of <b>[TESLA_TURRET_MAX_TARGETS]</b> xeno\s at a time."
	. += "<br>"
	. += "It passively uses <b>[passive_cost]</b> power."
	. += "<br>"
	. += "It will drain <b>[active_cost]</b> power per xenomorph hit."
	. += "<br>"
	. += "On a power cable it takes <b>[DisplayPower(passive_cost / GLOB.CELLRATE)]</b> from the grid, and <b>[DisplayPower(active_cost / GLOB.CELLRATE)]</b> per xenomorph hit, before touching its battery. It charges the battery with what's left over."
	. += "</blockquote>"

/obj/machinery/deployable/tesla_turret/attackby(obj/item/cell/inserting_item, mob/user, params)
	if(iscablecoil(inserting_item))
		var/obj/item/stack/cable_coil/coil = inserting_item
		if(coil.place_turf(get_turf(src), user))
			update_appearance(UPDATE_ICON)
		return TRUE
	. = ..()
	if(!istype(inserting_item))
		return
	if(istype(inserting_item, /obj/item/cell/lasgun))
		balloon_alert(user, "won't fit!")
		return
	if(battery)
		balloon_alert(user, "already has one!")
		return
	if(!user.temporarilyRemoveItemFromInventory(inserting_item))
		return

	battery = inserting_item
	battery.moveToNullspace()
	update_appearance(UPDATE_ICON)
	return TRUE

/obj/machinery/deployable/tesla_turret/attack_hand_alternate(mob/living/user)
	. = ..()
	if(!in_range(src, user))
		return
	if(!battery)
		balloon_alert(user, "no battery!")
		return
	if(active)
		balloon_alert(user, "turn it off first!")
		return
	user.put_in_hands(battery)
	battery = null
	balloon_alert(user, "removed battery")
	update_appearance(UPDATE_ICON)

/obj/machinery/deployable/tesla_turret/interact(mob/user)
	. = ..()
	if(isdead(user))
		return
	if(!active && !battery && !get_wire())
		balloon_alert(user, "no battery or cable!")
		return
	if(!active && get_total_charge() < passive_cost)
		balloon_alert(user, "no power!")
		return
	toggle(!active)

/obj/machinery/deployable/tesla_turret/proc/toggle(state, silent = FALSE)
	if(state)
		active = TRUE
		START_PROCESSING(SSobj, src)
		if(!silent)
			balloon_alert_to_viewers("turned on")
	else
		active = FALSE
		STOP_PROCESSING(SSobj, src)
		if(!silent)
			balloon_alert_to_viewers("turned off")
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/deployable/tesla_turret/process()
	if(!active || !draw_charge(passive_cost))
		balloon_alert_to_viewers("shuts off")
		toggle(FALSE, TRUE)
		return
	/// Needs to have enough charge to hit at least one xeno
	var/max_zap_targets = clamp(trunc(get_total_charge() / active_cost), 0, TESLA_TURRET_MAX_TARGETS)
	var/xeno_amount = max_zap_targets ? length(zap_beam(src, max_range, max_targets = max_zap_targets)) : 0
	if(xeno_amount)
		draw_charge(active_cost * xeno_amount)
		playsound(src, 'sound/weapons/guns/fire/tesla.ogg', 60, TRUE)
	if(battery && battery.charge < battery.maxcharge)
		battery.give(draw_from_wire(min(TESLA_TURRET_RECHARGE, battery.maxcharge - battery.charge)))
	update_appearance(UPDATE_ICON)

/// I found out people have been turning it on during undeploy, grabbing some use out of it.
/obj/machinery/deployable/tesla_turret/can_disassemble(mob/user)
	if(active)
		balloon_alert(user, "interrupted by reactivation")
		return FALSE
	return ..()

/obj/machinery/deployable/tesla_turret/disassemble(mob/marine)
	if(!active)
		return ..()
	if(shock(marine, 70))
		to_chat(marine, span_userdanger("You're shocked by \the [src]!"))
		return
	balloon_alert(marine, "turn it off first!")

/obj/machinery/deployable/tesla_turret/post_disassemble(mob/user)
	. = ..()
	if(!.)
		return

	var/obj/item/tesla_turret/internal = internal_item.resolve()
	if(!internal)
		return
	internal.max_range = max_range
	internal.passive_cost = passive_cost
	internal.active_cost = active_cost

	internal.battery = battery
	battery = null

/obj/machinery/deployable/tesla_turret/update_icon_state()
	. = ..()
	icon_state = "[base_icon_state][(battery || get_wire()) ? "" : "_off"]"
	hud_set_tesla_battery()

/obj/machinery/deployable/tesla_turret/update_overlays()
	. = ..()
	. += "tesla_coil[active ? "_on" : ""]"
	hud_set_tesla_battery()

/// I hate this so much, thank you for having a flag called pass_projectile but it only does so up to proj.ammo.barricade_clear_distance
/obj/machinery/deployable/tesla_turret/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(src != proj.original_target)
		return FALSE

	return ..()

#undef TESLA_TURRET_MAX_RANGE
#undef TESLA_TURRET_COST_PASSIVE
#undef TESLA_TURRET_COST_ACTIVE
#undef TESLA_TURRET_RECHARGE
