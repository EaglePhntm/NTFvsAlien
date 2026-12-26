/*
 * What vehicles and bullets need to go over a map crossing. See outerlands_seam.dm.
 *
 * Bikes and exosuits are stopped before the step if they may not cross. Tanks move without checking their next tile,
 * so they're put back instead.
 */

/// Everything that crosses along with something: riders, whatever they pull, and what an exosuit has on its towline.
/datum/controller/subsystem/outerlands_seam/proc/crossing_group(atom/movable/arrived)
	. = arrived.get_z_move_affected(ZMOVE_ALLOW_BUCKLED|ZMOVE_INCLUDE_PULLED)
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = get_towing_winch(arrived)
	if(winch)
		. |= winch.hooked.get_z_move_affected(ZMOVE_ALLOW_BUCKLED|ZMOVE_INCLUDE_PULLED)

/// The winch of an exosuit that has something in tow that can come along. Things that are fixed down or several tiles wide tear loose.
/proc/get_towing_winch(obj/vehicle/sealed/mecha/exosuit)
	if(!ismecha(exosuit))
		return null
	for(var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch in exosuit.flat_equipment)
		if(!winch.hooked || winch.hooked.anchored)
			continue
		var/obj/vehicle/load = winch.hooked
		if(!istype(load) || !load.hitbox)
			return winch

/// Whether all of these may go over to this tile, with everyone inside them.
/datum/controller/subsystem/outerlands_seam/proc/may_all_cross(list/group, turf/target)
	for(var/atom/movable/member AS in group)
		var/list/everyone = list(member)
		if(isvehicle(member))
			var/obj/vehicle/carrier = member
			if(carrier.occupants) // Adding a list that's null would add a null.
				everyone += carrier.occupants
			if(carrier.hitbox?.tank_desants)
				everyone += carrier.hitbox.tank_desants
		for(var/atom/movable/one AS in everyone)
			if(!may_cross(one, target))
				return FALSE
	return TRUE

/// Tells everyone in a vehicle why it stopped.
/datum/controller/subsystem/outerlands_seam/proc/tell_stopped(obj/vehicle/stopped)
	if(!isvehicle(stopped) || !TIMER_COOLDOWN_FINISHED(stopped, "seam_stopped"))
		return
	TIMER_COOLDOWN_START(stopped, "seam_stopped", 3 SECONDS)
	for(var/mob/rider AS in stopped.occupants)
		to_chat(rider, span_warning("[stopped] can't go any further here."))

/obj/vehicle/Move(atom/newloc, direction, glide_size_override)
	if(SSouterlands_seam?.ready && isturf(newloc) && istype(newloc.loc, /area/outerlands/seam))
		var/turf/target = SSouterlands_seam.across(newloc)
		if(target && !SSouterlands_seam.may_all_cross(SSouterlands_seam.crossing_group(src), target))
			SSouterlands_seam.tell_stopped(src)
			return FALSE
	return ..()

/// The crossing already took the riders along. Trying again would fail, and count as the whole step failing.
/atom/movable/handle_buckled_mob_movement(newloc, direct, glide_size_override)
	for(var/mob/living/rider AS in buckled_mobs)
		if(rider.loc != newloc)
			return ..()
	return TRUE

// ---- Tanks ----

/// Whether the whole hull has room if its middle goes to this tile.
/datum/controller/subsystem/outerlands_seam/proc/hull_fits(obj/vehicle/sealed/armored/tank, turf/target)
	if(!isarmoredvehicle(tank) || !tank.hitbox)
		return TRUE
	for(var/turf/part AS in tank.hitbox.locs)
		var/turf/spot = locate(part.x - tank.hitbox.x + target.x, part.y - tank.hitbox.y + target.y, target.z)
		if(!spot || spot.density || isspaceturf(spot))
			return FALSE
		for(var/obj/thing in spot)
			if(!thing.density || (thing.pass_flags & PASS_TANK) || thing.CanPass(tank))
				continue
			var/obj/effect/abstract/seam_copy/copy = thing
			if(istype(copy) && copy.original == tank)
				continue
			return FALSE
	return TRUE

/// Rams whoever stands where the hull goes. Returns where on the hull people are, from its middle.
/datum/controller/subsystem/outerlands_seam/proc/clear_hull_way(obj/vehicle/sealed/armored/tank, turf/target, direction)
	. = list()
	if(!isarmoredvehicle(tank) || !tank.hitbox)
		return
	var/obj/hitbox/hull = tank.hitbox
	for(var/atom/movable/rider AS in hull.tank_desants)
		.[rider] = list(rider.x - hull.x, rider.y - hull.y)
	var/list/drivers = tank.return_drivers()
	for(var/turf/part AS in hull.locs)
		var/turf/spot = locate(part.x - hull.x + target.x, part.y - hull.y + target.y, target.z)
		for(var/mob/living/person in spot)
			if(person.density)
				person.vehicle_collision(tank, direction, length(drivers) ? drivers[1] : null)

/// Puts people back where they stood on the hull. It takes them along to its middle when it changes level.
/datum/controller/subsystem/outerlands_seam/proc/keep_aboard(obj/vehicle/sealed/armored/tank, list/aboard)
	for(var/atom/movable/rider AS in aboard)
		if(QDELETED(rider) || !(rider in tank.hitbox?.tank_desants))
			continue
		var/list/place = aboard[rider]
		var/turf/spot = locate(tank.x + place[1], tank.y + place[2], tank.z)
		if(spot && rider.loc != spot)
			rider.forceMove(spot)

/// Whoever gets off onto a copy goes to the real tile.
/obj/hitbox/remove_desant(atom/movable/desant)
	. = ..()
	if(SSouterlands_seam?.ready && isturf(desant.loc) && istype(get_area(desant), /area/outerlands/seam))
		SSouterlands_seam.cross(desant)

/// People across the line are in the way of vehicles like they would be here.
/obj/effect/abstract/seam_copy/CanAllowThrough(atom/movable/mover, turf/target)
	if(isvehicle(mover) && isliving(original) && original.density)
		return FALSE
	return ..()

/obj/effect/abstract/seam_copy/vehicle_collision(obj/vehicle/sealed/armored/veh, facing, mob/pilot, ram_damage = veh.ram_damage)
	original?.vehicle_collision(veh, facing, pilot, ram_damage)

/// Damage to a wall that's only shown here goes to the real one. The copy changes with it.
/turf/closed/wall/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, armour_penetration = 0, mob/living/blame_mob)
	if(istype(loc, /area/outerlands/seam))
		var/turf/closed/wall/real = SSouterlands_seam.across(src)
		if(istype(real))
			return real.take_damage(damage_amount, damage_type, armor_type, armour_penetration, blame_mob)
	return ..()

// ---- Bullets ----

/// The tile as many rows further as the line shifts things, or null past the edge of the map.
/proc/shift_over_seam(turf/spot, rows, new_z)
	return spot && locate(spot.x, spot.y + rows, new_z)

/// Bullets count in pixels from the edge of the map, so those have to move along.
/datum/controller/subsystem/outerlands_seam/proc/carry_projectile(atom/movable/projectile/shot, turf/target)
	var/rows = target.y - shot.y
	shot.apy += rows * world.icon_size
	shot.starting_turf = shift_over_seam(shot.starting_turf, rows, target.z) || shot.starting_turf
	shot.original_target_turf = shift_over_seam(shot.original_target_turf, rows, target.z) || shot.original_target_turf
	shot.forceMove(target)

/// Hits what's really there instead of the copies.
/atom/movable/projectile/scan_a_turf(turf/turf_to_scan, cardinal_move)
	if(!istype(turf_to_scan.loc, /area/outerlands/seam))
		return ..()
	var/turf/real = SSouterlands_seam.across(turf_to_scan)
	if(!real)
		return ..()
	var/turf/fired_from = starting_turf
	starting_turf = shift_over_seam(fired_from, real.y - turf_to_scan.y, real.z) || fired_from // Whether it has a clear line is checked from here.
	. = ..(real, cardinal_move)
	if(!QDELETED(src))
		starting_turf = fired_from
