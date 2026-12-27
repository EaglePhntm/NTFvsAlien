// Base R&D machine: factions, bolting and linking. Unclaimed machines join the faction of whoever first bolts or uses them.

/obj/machinery/rnd
	icon = 'icons/obj/machines/research.dmi'
	density = TRUE
	anchored = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 50
	active_power_usage = 500
	interaction_flags = INTERACT_MACHINE_TGUI
	resistance_flags = XENO_DAMAGEABLE
	/// Faction whose techweb this uses, null until claimed
	faction = null
	/// Whether it can link to a console or server
	var/linkable = FALSE
	/// The console or server it's linked to.
	var/obj/machinery/linked_host
	/// Machine kind used by the UI
	var/rnd_kind

/obj/machinery/rnd/Destroy()
	unlink()
	return ..()

/obj/machinery/rnd/examine(mob/user)
	. = ..()
	. += span_notice(faction ? "It belongs to [faction]." : "It hasn't been claimed. Bolt it down or use it to claim it for your faction.")
	if(!anchored)
		. += span_notice("It isn't bolted down.")

/obj/machinery/rnd/proc/get_techweb()
	RETURN_TYPE(/datum/rnd_techweb)
	return get_rnd_techweb(faction)

/// Claims an unowned machine for the user's faction.
/obj/machinery/rnd/proc/claim(mob/user)
	if(faction || !user?.faction || isobserver(user))
		return
	set_faction(user.faction)
	balloon_alert(user, "claimed for [user.faction]")

/obj/machinery/rnd/proc/set_faction(new_faction)
	faction = new_faction

/obj/machinery/rnd/wrench_act(mob/living/user, obj/item/I)
	playsound(loc, 'sound/items/ratchet.ogg', 25, TRUE)
	setAnchored(!anchored)
	balloon_alert(user, anchored ? "bolted down" : "unbolted")
	if(anchored)
		claim(user)
	update_appearance()
	return TRUE

/obj/machinery/rnd/ui_interact(mob/user, datum/tgui/ui)
	claim(user)
	return ..()

/// TRUE if the user is from a different faction with its own supply points
/proc/rnd_is_rival(mob/user, faction)
	if(!user || !faction || isobserver(user) || !user.faction)
		return FALSE
	if(user.faction == faction)
		return FALSE
	return (user.faction in SSpoints.supply_points)

// --- UI input, these can be any type ---

/// Returns the value if it's text of 64 characters or less, else null
/proc/rnd_param_text(value)
	if(!istext(value) || !length(value) || length(value) > 64)
		return null
	return value

/// Returns the value as a whole number clamped to [low, high], or `default` if it isn't a number
/proc/rnd_param_number(value, low, high, default)
	if(istext(value))
		value = text2num(value)
	if(!isnum(value) || value != value) // NaN check
		return default
	return clamp(round(value), low, high)

/// Decodes a name for tgui, which does its own escaping. Encode it again before sending it to chat.
/proc/rnd_plain_text(text)
	return istext(text) ? strip_improper(html_decode(text)) : null

// --- Hosts (consoles and servers) ---

/// TRUE for machines lathes can link to.
/obj/machinery/proc/is_rnd_host()
	return FALSE

/// The techweb a host gives its lathes.
/obj/machinery/proc/rnd_host_techweb()
	return null

/// The machines (lathes, analyzers) linked to a host.
/obj/machinery/proc/rnd_host_machines()
	return null

/// TRUE if the lathe is in range and sight of the host
/proc/rnd_in_link_range(obj/machinery/host, obj/machinery/lathe)
	var/turf/host_turf = get_turf(host)
	var/turf/lathe_turf = get_turf(lathe)
	if(!host_turf || !lathe_turf || host_turf.z != lathe_turf.z)
		return FALSE
	if(get_dist(host_turf, lathe_turf) > RND_LINK_RANGE)
		return FALSE
	return line_of_sight(host_turf, lathe_turf, RND_LINK_RANGE, TRUE)

/proc/rnd_host_faction(obj/machinery/host)
	var/datum/rnd_techweb/web = host?.rnd_host_techweb()
	return web?.faction

/// Links all unlinked friendly or unclaimed machines in range. Returns how many were linked.
/proc/rnd_link_nearby(obj/machinery/host)
	. = 0
	var/host_faction = rnd_host_faction(host)
	if(!host_faction)
		return
	for(var/obj/machinery/rnd/machine in range(RND_LINK_RANGE, host))
		if(!machine.linkable || machine.linked_host == host)
			continue
		if(machine.faction && machine.faction != host_faction)
			continue
		if(machine.linked_host && !machine.link_problem())
			continue // Has a working link
		if(!rnd_in_link_range(host, machine))
			continue
		if(!machine.faction)
			machine.set_faction(host_faction)
		machine.link_to(host)
		.++

/// UI data for a host's linked machines
/proc/rnd_machine_ui_list(obj/machinery/host)
	. = list()
	for(var/obj/machinery/rnd/machine AS in host.rnd_host_machines())
		. += list(machine.link_summary())

/// Unlinks one of the host's machines by REF
/proc/rnd_unlink_by_ref(obj/machinery/host, ref)
	ref = rnd_param_text(ref)
	if(!ref)
		return FALSE
	var/obj/machinery/rnd/machine = locate(ref) in host.rnd_host_machines()
	if(machine)
		machine.unlink()
		return TRUE
	return FALSE

// --- Linking ---

/obj/machinery/rnd/proc/link_to(obj/machinery/host)
	if(linked_host == host)
		return
	unlink()
	linked_host = host
	var/list/linked = host.rnd_host_machines()
	linked |= src
	RegisterSignal(host, COMSIG_QDELETING, PROC_REF(on_host_deleted))
	SStgui.update_uis(src)

/obj/machinery/rnd/proc/unlink()
	if(!linked_host)
		return
	var/list/linked = linked_host.rnd_host_machines()
	linked?.Remove(src)
	UnregisterSignal(linked_host, COMSIG_QDELETING)
	linked_host = null
	SStgui.update_uis(src)

/obj/machinery/rnd/proc/on_host_deleted(datum/source)
	SIGNAL_HANDLER
	unlink()

/// Links to the closest host. TRUE if it found one.
/obj/machinery/rnd/proc/link_nearest()
	var/obj/machinery/best
	var/best_dist = INFINITY
	for(var/obj/machinery/host in range(RND_LINK_RANGE, src))
		if(!host.is_rnd_host())
			continue
		var/host_faction = rnd_host_faction(host)
		if(!host_faction || (faction && host_faction != faction))
			continue
		var/dist = get_dist(src, host)
		if(dist >= best_dist || !rnd_in_link_range(host, src))
			continue
		best = host
		best_dist = dist
	if(!best)
		return FALSE
	if(!faction)
		set_faction(rnd_host_faction(best))
	link_to(best)
	return TRUE

/// Why the link doesn't work, null if it does
/obj/machinery/rnd/proc/link_problem()
	if(!linked_host || QDELETED(linked_host))
		return "Not linked to a console or server."
	if(!linked_host.is_operational())
		return "[linked_host] isn't working."
	if(!rnd_in_link_range(linked_host, src))
		return "[linked_host] is out of range or out of sight."
	var/datum/rnd_techweb/web = linked_host.rnd_host_techweb()
	if(!web)
		return "[linked_host] hasn't been claimed."
	if(faction && web.faction != faction)
		return "[linked_host] belongs to another faction."
	if(!web.is_online())
		return "No R&D server is running."
	return null

/obj/machinery/rnd/proc/get_linked_techweb()
	RETURN_TYPE(/datum/rnd_techweb)
	return linked_host?.rnd_host_techweb()

/// UI data for the machine list
/obj/machinery/rnd/proc/link_summary()
	return list(
		"name" = rnd_plain_text(name),
		"ref" = REF(src),
		"kind" = rnd_kind,
		"problem" = rnd_plain_text(link_problem()),
		"status" = status_text(),
	)

/// Handles UI actions, also called by the console
/obj/machinery/rnd/proc/handle_action(action, list/params, mob/user)
	return FALSE

/// Short status for the machine list
/obj/machinery/rnd/proc/status_text()
	return is_operational() ? "ready" : "no power"
