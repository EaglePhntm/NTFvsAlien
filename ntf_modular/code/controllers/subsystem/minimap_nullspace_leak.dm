/*
 * Fix: minimap markers leaked when the marked atom was removed while it wasn't on a turf.
 *
 * SSminimaps keeps each marker's blip image in lists keyed by z-level: the z-level's
 * /datum/hud_displays (images_assoc, keyed by the marked atom, and images_raw) and every
 * /datum/minimap_updator watching that z-level (raw_blips). remove_marker() and removeimage() find
 * the z-level from the atom itself: `source.z` and `get_turf(target).z`. Both fail once the atom is
 * inside something or already moved to nullspace. That happens, for example, when it's deleted inside
 * a container or mech, or with a miner's owner marker, which /obj/machinery/miner/Destroy() moves to
 * nullspace before removing it.
 * - remove_marker() skips images_assoc when `source.z` is 0, so the atom stays a key there forever.
 * - removeimage() runtimes on `null.z`, so the blip stays in images_raw and in the updators.
 * Neither can be garbage collected, so each is hard deleted (a full reference scan, which stalls
 * the server).
 *
 * When the atom has no z-level, these overrides remove it and its blip from every z-level's lists.
 */
/datum/controller/subsystem/minimaps/remove_marker(atom/source)
	if(removal_cbs[source] && !source.z)
		for(var/level in minimaps_by_z)
			var/datum/hud_displays/display = minimaps_by_z[level]
			if(!display)
				continue
			for(var/flag in GLOB.all_minimap_flags)
				display.images_assoc["[flag]"] -= source
	return ..()

/datum/controller/subsystem/minimaps/removeimage(image/blip, atom/target, hud_flags)
	if(get_turf(target))
		return ..()
	for(var/flag in bitfield2list(hud_flags))
		for(var/level in minimaps_by_z)
			var/datum/hud_displays/display = minimaps_by_z[level]
			if(display)
				display.images_raw["[flag]"] -= blip
		for(var/datum/minimap_updator/updator AS in update_targets["[flag]"])
			updator.raw_blips -= blip
	blip.UnregisterSignal(target, COMSIG_MOVABLE_MOVED)
	removal_cbs -= target

#if defined(UNIT_TESTS)
/// A minimap marker removed while its atom is in nullspace leaves nothing behind in SSminimaps.
/datum/unit_test/minimap_nullspace_leak

/datum/unit_test/minimap_nullspace_leak/Run()
	var/obj/item/marked = allocate(/obj/item)
	var/level = "[marked.z]"
	var/datum/hud_displays/display = SSminimaps.minimaps_by_z[level]
	if(!(display))
		return Fail("No minimap for z [level]")
	var/datum/minimap_updator/updator = new(null, marked.z)
	LAZYADD(SSminimaps.update_targets["[MINIMAP_FLAG_MARINE]"], updator)
	SSminimaps.add_marker(marked, MINIMAP_FLAG_MARINE, image('icons/UI_icons/map_blips.dmi', null, "supply"))
	var/image/blip = SSminimaps.images_by_source[marked]
	if(!(blip))
		return Fail("add_marker made no blip")
	if(!(blip in updator.raw_blips))
		return Fail("The blip didn't reach the updator watching its z-level")
	marked.moveToNullspace()
	SSminimaps.remove_marker(marked)
	LAZYREMOVE(SSminimaps.update_targets["[MINIMAP_FLAG_MARINE]"], updator)
	if(!(!display.images_assoc["[MINIMAP_FLAG_MARINE]"][marked]))
		return Fail("The atom is still a key in images_assoc")
	if(!(!(blip in display.images_raw["[MINIMAP_FLAG_MARINE]"])))
		return Fail("The blip is still in images_raw")
	if(!(!(blip in updator.raw_blips)))
		return Fail("The blip is still in the updator's raw_blips")
	if(!(!SSminimaps.removal_cbs[marked]))
		return Fail("The removal callback is still stored")
#endif
