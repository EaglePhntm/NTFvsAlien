/*
 * Shared R&D machine code: factions, bolting down, and linking lathes to a console or server.
 *
 * Every R&D machine belongs to a faction, whose techweb it uses. A machine that belongs to no
 * faction yet (one from a supply crate or a machine frame) joins the faction of the first person
 * who bolts it down or uses it. Mappers can set `faction` directly.
 */

/obj/machinery/rnd
	icon = 'icons/obj/machines/research.dmi'
	density = TRUE
	anchored = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 50
	active_power_usage = 500
	interaction_flags = INTERACT_MACHINE_TGUI
	resistance_flags = XENO_DAMAGEABLE
	/// Faction whose techweb this uses (the atom's own faction var). Null until claimed.
	faction = null
	/// Whether it can be linked to a console or server (lathes, the destructive analyzer).
	var/linkable = FALSE
	/// The console or server it's linked to.
	var/obj/machinery/linked_host
	/// Short name of what kind of machine it is, for the console's pages.
	var/rnd_kind

/obj/machinery/rnd/Destroy()
	unlink()
	return ..()

/obj/machinery/rnd/examine(mob/user)
	. = ..()
	. += span_notice(faction ? "It belongs to [faction]." : "It doesn't belong to anyone yet. Bolt it down or use it to claim it for your side.")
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

/// TRUE if the user belongs to another real faction than the machine (one with its own supply budget).
/proc/rnd_is_rival(mob/user, faction)
	if(!user || !faction || isobserver(user) || !user.faction)
		return FALSE
	if(user.faction == faction)
		return FALSE
	return (user.faction in SSpoints.supply_points)

// --- Player input. UI payloads are JSON from the client: any value can be a number, list or null. ---

/// A text id from the UI, or null if it isn't short text.
/proc/rnd_param_text(value)
	if(!istext(value) || !length(value) || length(value) > 64)
		return null
	return value

/// A whole number (rounded down) from the UI within [low, high]. Junk text, lists and null give `default`; infinities clamp.
/proc/rnd_param_number(value, low, high, default)
	if(istext(value))
		value = text2num(value)
	if(!isnum(value) || value != value) // value != value is only true for NaN, as a backstop
		return default
	return clamp(round(value), low, high)

/**
 * A name as plain text, for the UI. Names players typed (labels) are stored HTML-encoded, and the UI escapes
 * text itself, so they'd show as "Bob&#39;s". Encode it again before putting it in chat.
 */
/proc/rnd_plain_text(text)
	return istext(text) ? strip_improper(html_decode(text)) : null

// --- Linking: consoles and servers are "hosts"; lathes link to one host within sight. ---

/// TRUE for machines lathes can link to.
/obj/machinery/proc/is_rnd_host()
	return FALSE

/// The techweb a host gives its lathes.
/obj/machinery/proc/rnd_host_techweb()
	return null

/// The machines (lathes, analyzers) linked to a host.
/obj/machinery/proc/rnd_host_machines()
	return null

/// TRUE if `lathe` can reach `host`: same z-level, in range, and a clear line of sight.
/proc/rnd_in_link_range(obj/machinery/host, obj/machinery/lathe)
	var/turf/host_turf = get_turf(host)
	var/turf/lathe_turf = get_turf(lathe)
	if(!host_turf || !lathe_turf || host_turf.z != lathe_turf.z)
		return FALSE
	if(get_dist(host_turf, lathe_turf) > RND_LINK_RANGE)
		return FALSE
	return line_of_sight(host_turf, lathe_turf, RND_LINK_RANGE, TRUE)

/// The faction a host's lathes have to belong to. Null for an unclaimed host.
/proc/rnd_host_faction(obj/machinery/host)
	var/datum/rnd_techweb/web = host?.rnd_host_techweb()
	return web?.faction

/// Links every free linkable machine of the host's faction (or unclaimed) in range and sight. Returns how many were linked.
/proc/rnd_link_nearby(obj/machinery/host)
	. = 0
	var/host_faction = rnd_host_faction(host)
	if(!host_faction)
		return
	for(var/obj/machinery/rnd/machine in range(RND_LINK_RANGE, host))
		if(!machine.linkable || machine.linked_host == host)
			continue
		if(machine.faction && machine.faction != host_faction)
			continue // Another faction's machine.
		if(machine.linked_host && !machine.link_problem())
			continue // Already linked to another host that works.
		if(!rnd_in_link_range(host, machine))
			continue
		if(!machine.faction)
			machine.set_faction(host_faction)
		machine.link_to(host)
		.++

/// Summary entries for a host's linked machines.
/proc/rnd_machine_ui_list(obj/machinery/host)
	. = list()
	for(var/obj/machinery/rnd/machine AS in host.rnd_host_machines())
		. += list(machine.link_summary())

/// Handles a host UI's "unlink" action. Only machines linked to this host can be found.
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

/// Links to the closest host in range and sight. TRUE if it found one.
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

/// What's wrong with its link, as text (a lathe can't print, the console can't reach it). Null if nothing.
/obj/machinery/rnd/proc/link_problem()
	if(!linked_host || QDELETED(linked_host))
		return "Not linked to a console or server."
	if(!linked_host.is_operational())
		return "[linked_host] isn't working."
	if(!rnd_in_link_range(linked_host, src))
		return "[linked_host] is out of range or out of sight."
	var/datum/rnd_techweb/web = linked_host.rnd_host_techweb()
	if(!web)
		return "[linked_host] doesn't belong to anyone."
	if(faction && web.faction != faction)
		return "[linked_host] belongs to another faction."
	if(!web.is_online())
		return "No R&D server is running."
	return null

/obj/machinery/rnd/proc/get_linked_techweb()
	RETURN_TYPE(/datum/rnd_techweb)
	return linked_host?.rnd_host_techweb()

/// A line about this machine for the console's dashboard and machine list.
/obj/machinery/rnd/proc/link_summary()
	return list(
		"name" = rnd_plain_text(name),
		"ref" = REF(src),
		"kind" = rnd_kind,
		"problem" = rnd_plain_text(link_problem()),
		"status" = status_text(),
	)

/// Its UI actions, apart from the tgui checks. The console's machine pages send them here too.
/obj/machinery/rnd/proc/handle_action(action, list/params, mob/user)
	return FALSE

/// One or two words on what it's doing, for summaries.
/obj/machinery/rnd/proc/status_text()
	return is_operational() ? "ready" : "no power"
