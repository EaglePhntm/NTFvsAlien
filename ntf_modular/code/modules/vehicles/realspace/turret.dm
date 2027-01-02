/**
 * A turret on the roof of a vehicle, aimed and fired by whoever sits in the gunner's seat.
 *
 * It takes the ordinary tank guns and their ammo. Those expect an armoured vehicle around them, so this only uses their
 * stats and ammo and does the shooting itself.
 */
/obj/structure/realspace/part/turret
	name = "vehicle turret"
	desc = "An armoured turret. The gunner's seat controls it, and it's loaded from inside."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	icon_state = ""
	damaged_icon = null
	outside = TRUE
	has_interior_look = TRUE
	interior_state = "breech"
	max_integrity = 300
	integrity_failure = 100
	/// Icon with a "turret_" state for every direction. The turret turns separately from the vehicle.
	var/turret_icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette_turret.dmi'
	/// Direction the gun points in
	var/facing = SOUTH
	/// Where the picture goes for each facing of the vehicle, as x and y in pixels
	var/list/picture_offsets = list("1" = list(-16, -2), "2" = list(-16, -30), "4" = list(0, -10), "8" = list(-32, -10))
	/// Where the picture goes when the turret is lying around on its own
	var/loose_offset = -16
	/// The gun in it
	var/obj/item/armored_weapon/weapon
	/// Guns which fit
	var/list/permitted_weapons = list(
		/obj/item/armored_weapon,
		/obj/item/armored_weapon/ltaap,
		/obj/item/armored_weapon/tank_autocannon,
	)
	/// Who is holding down the trigger
	var/mob/living/shooter
	/// What they are aiming at
	var/atom/current_target
	/// Next time the gun is ready
	var/next_shot = 0
	/// When the turret is done turning
	var/next_swivel = 0
	var/fire_timer
	/// The trigger was let go before the gun was ready, so it stops after the next shot
	var/last_shot = FALSE
	/// Rounds fired since the trigger was pulled
	var/shots_fired = 0
	/// A bar over the gunner is counting down until the gun is ready
	var/showing_wait = FALSE

/obj/structure/realspace/part/turret/Destroy()
	stop_fire()
	remove_ammo_hud(get_gunner())
	QDEL_NULL(weapon)
	return ..()

/obj/structure/realspace/part/turret/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	if(weapon)
		remove_weapon(drop_location())
	return ..()

/obj/structure/realspace/part/turret/examine(mob/user)
	. = ..()
	if(!weapon)
		. += span_notice("It has no gun. A tank's primary weapon would fit.")
		return
	. += span_notice("It has \a [weapon] with [weapon.ammo ? weapon.ammo.current_rounds : 0] rounds loaded. A crowbar gets the gun out.")

/obj/structure/realspace/part/turret/on_mounted()
	facing = vehicle.dir
	add_ammo_hud(get_gunner())

/obj/structure/realspace/part/turret/setDir(newdir)
	// The turret goes around with the vehicle
	if(vehicle && dir != newdir)
		facing = turn(facing, dir2angle(dir) - dir2angle(newdir))
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/obj/structure/realspace/part/turret/update_overlays()
	. = ..()
	var/mutable_appearance/picture = mutable_appearance(turret_icon, get_picture_state(), REALSPACE_WALL_LAYER + 0.01)
	var/list/offsets = vehicle ? picture_offsets["[dir]"] : null
	picture.pixel_x = offsets ? offsets[1] : loose_offset
	picture.pixel_y = offsets ? offsets[2] : loose_offset
	if(broken)
		picture.color = "#707070"
	. += picture

/obj/structure/realspace/part/turret/proc/get_picture_state()
	return "turret_[facing]"

/obj/structure/realspace/part/turret/obj_break(damage_flag)
	stop_fire()
	return ..()

/obj/structure/realspace/part/turret/unmount(turf/destination)
	stop_fire()
	remove_ammo_hud(get_gunner())
	return ..()

// ---- Gun and ammo ----

/obj/structure/realspace/part/turret/proc/set_weapon(obj/item/armored_weapon/new_weapon)
	weapon = new_weapon
	weapon.forceMove(src)
	add_ammo_hud(get_gunner())
	update_appearance(UPDATE_OVERLAYS)

/obj/structure/realspace/part/turret/proc/remove_weapon(atom/destination)
	stop_fire()
	remove_ammo_hud(get_gunner())
	weapon.forceMove(destination)
	weapon = null
	update_appearance(UPDATE_OVERLAYS)

/obj/structure/realspace/part/turret/proc/is_inside(mob/user)
	return vehicle ? !!vehicle.footprint[user.loc] : TRUE

/obj/structure/realspace/part/turret/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/armored_weapon))
		if(weapon)
			balloon_alert(user, "already has a gun!")
			return TRUE
		if(!(I.type in permitted_weapons))
			balloon_alert(user, "doesn't fit!")
			return TRUE
		if(!do_after(user, 5 SECONDS, TRUE, src, BUSY_ICON_BUILD) || weapon || !user.temporarilyRemoveItemFromInventory(I))
			return TRUE
		set_weapon(I)
		playsound(src, 'sound/items/ratchet.ogg', 25, TRUE)
		return TRUE
	if(!istype(I, /obj/item/ammo_magazine/tank))
		return ..()
	if(!is_inside(user))
		balloon_alert(user, "load it from inside!")
		return TRUE
	if(!weapon || !(I.type in weapon.accepted_ammo))
		balloon_alert(user, "doesn't fit!")
		return TRUE
	INVOKE_ASYNC(src, PROC_REF(load_by_hand), I, user)
	return TRUE

/// Puts a magazine in the gun, and gives them the one that was in it
/obj/structure/realspace/part/turret/proc/load(obj/item/ammo_magazine/tank/magazine, mob/user)
	if(!weapon || !(magazine.type in weapon.accepted_ammo))
		return FALSE
	if(user && !user.temporarilyRemoveItemFromInventory(magazine))
		return FALSE
	var/obj/item/old_magazine = weapon.ammo
	eject()
	if(old_magazine)
		user?.put_in_hands(old_magazine)
	magazine.forceMove(weapon)
	weapon.ammo = magazine
	update_ammo_hud()
	update_appearance()
	return TRUE

/obj/structure/realspace/part/turret/proc/eject()
	if(!weapon?.ammo)
		return
	weapon.ammo.update_appearance()
	weapon.ammo.pixel_x = rand(-6, 6)
	weapon.ammo.pixel_y = rand(-6, 2)
	weapon.ammo.forceMove(drop_location())
	weapon.ammo = null
	update_ammo_hud()
	update_appearance()

/obj/structure/realspace/part/turret/crowbar_act(mob/living/user, obj/item/I)
	if(!weapon)
		return FALSE
	if(vehicle?.speed)
		balloon_alert(user, "it's moving!")
		return TRUE
	balloon_alert_to_viewers("removing gun...")
	if(I.use_tool(src, user, 5 SECONDS, 0, 25, null, BUSY_ICON_BUILD) && weapon)
		remove_weapon(get_turf(user))
	return TRUE

// ---- Aiming and shooting ----

/obj/structure/realspace/part/turret/proc/get_gunner()
	if(!vehicle)
		return null
	for(var/obj/structure/realspace/seat/gunner/seat AS in vehicle.get_pieces(/obj/structure/realspace/seat/gunner))
		if(LAZYLEN(seat.buckled_mobs))
			return seat.buckled_mobs[1]

/// The gunner pulls the trigger. Fires until they let go.
/obj/structure/realspace/part/turret/proc/start_fire(mob/living/user, atom/target)
	if(broken)
		balloon_alert(user, "it's broken!")
		return
	if(!weapon)
		balloon_alert(user, "no gun!")
		return
	if(shooter)
		stop_fire()
	shooter = user
	last_shot = FALSE
	shots_fired = 0
	RegisterSignal(user, COMSIG_MOB_MOUSEUP, PROC_REF(on_mouse_up))
	RegisterSignal(user, COMSIG_MOB_MOUSEDRAG, PROC_REF(on_mouse_drag))
	RegisterSignal(user, COMSIG_QDELETING, PROC_REF(stop_fire))
	set_target(target)
	if(weapon.windup_delay && world.time >= next_shot)
		vehicle?.play_hull_noise(src, weapon.windup_sound, 30, FALSE)
		next_shot = world.time + weapon.windup_delay
	fire_tick()

/obj/structure/realspace/part/turret/proc/stop_fire()
	SIGNAL_HANDLER
	deltimer(fire_timer)
	fire_timer = null
	set_target(null)
	if(!shooter)
		return
	UnregisterSignal(shooter, list(COMSIG_MOB_MOUSEUP, COMSIG_MOB_MOUSEDRAG, COMSIG_QDELETING))
	shooter = null

/obj/structure/realspace/part/turret/proc/set_target(atom/target)
	if(current_target)
		UnregisterSignal(current_target, COMSIG_QDELETING)
	current_target = target
	if(current_target)
		RegisterSignal(current_target, COMSIG_QDELETING, PROC_REF(on_target_deleted), TRUE)

/obj/structure/realspace/part/turret/proc/on_target_deleted(atom/source)
	SIGNAL_HANDLER
	set_target(get_turf(source))

/obj/structure/realspace/part/turret/proc/on_mouse_up(mob/source, atom/object, turf/location, control, params)
	SIGNAL_HANDLER
	// A quick click still fires once, as soon as the turret has turned and the gun is ready
	if(shots_fired || !fire_timer)
		stop_fire()
	else
		last_shot = TRUE

/obj/structure/realspace/part/turret/proc/on_mouse_drag(mob/source, atom/src_object, atom/over_object, turf/src_location, turf/over_location, src_control, over_control, params)
	SIGNAL_HANDLER
	var/atom/target = vehicle?.get_outside_target(source, over_object, params)
	if(target)
		set_target(target)

/// One shot, or a bit of turning. Reschedules itself for as long as the trigger is held.
/obj/structure/realspace/part/turret/proc/fire_tick()
	fire_timer = null
	if(loading || !shooter || shooter != get_gunner() || shooter.incapacitated(TRUE) || !current_target || !weapon)
		stop_fire()
		return
	var/wait = max(next_shot - world.time, 0)
	if(get_cardinal_dir(src, current_target) != facing)
		swivel(get_cardinal_dir(src, current_target))
		wait = max(next_shot - world.time, next_swivel - world.time)
	else if(!wait)
		if(!shoot(current_target, shooter))
			stop_fire()
			return
		shots_fired++
		if(last_shot || weapon.ammo?.current_rounds <= 0)
			stop_fire()
			return
		wait = weapon.projectile_delay
	fire_timer = addtimer(CALLBACK(src, PROC_REF(fire_tick)), max(wait, 1), TIMER_STOPPABLE)

/obj/structure/realspace/part/turret/proc/swivel(new_facing)
	if(new_facing == facing || world.time < next_swivel)
		return FALSE
	next_swivel = world.time + (new_facing == REVERSE_DIR(facing) ? 2 : 1) * REALSPACE_SWIVEL_TIME
	next_shot = max(next_shot, next_swivel)
	facing = new_facing
	if(vehicle)
		vehicle.play_hull_noise(src, 'sound/vehicles/tankswivel.ogg', 60)
	else
		playsound(src, 'sound/vehicles/tankswivel.ogg', 60, TRUE)
	update_appearance(UPDATE_OVERLAYS)
	var/mob/living/gunner = get_gunner()
	if(gunner && vehicle) // the periscope turns with it
		vehicle.refresh_sight(gunner)
		vehicle.update_controls()
	INVOKE_ASYNC(src, PROC_REF(show_wait))
	return TRUE

/// Shows the gunner how long it takes until the gun can fire
/obj/structure/realspace/part/turret/proc/show_wait()
	var/mob/living/gunner = get_gunner()
	if(showing_wait || !gunner?.client)
		return
	showing_wait = TRUE
	var/started = world.time
	var/datum/progressbar/bar = new(gunner, 100, gunner)
	while(next_shot > world.time && !QDELETED(src) && !QDELETED(gunner) && gunner == get_gunner())
		bar.update((world.time - started) / (next_shot - started) * 100) // it can get longer while it's up
		stoplag(1)
	qdel(bar)
	showing_wait = FALSE

/// Fires one round. It passes over our own hull and everybody in it.
/obj/structure/realspace/part/turret/proc/shoot(atom/target, mob/living/user)
	var/obj/item/ammo_magazine/magazine = weapon?.ammo
	if(broken || !vehicle || !magazine || magazine.current_rounds <= 0)
		playsound(src, 'sound/weapons/guns/fire/empty.ogg', 15, TRUE)
		return FALSE
	next_shot = world.time + weapon.projectile_delay
	var/datum/ammo/ammo_type = magazine.default_ammo
	var/projectile_type = (initial(ammo_type.ammo_behavior_flags) & AMMO_HITSCAN) ? /atom/movable/projectile/hitscan : /atom/movable/projectile
	var/atom/movable/projectile/shot = new projectile_type(loc, initial(ammo_type.hitscan_effect_icon))
	shot.generate_bullet(GLOB.ammo_list[GLOB.realspace_fragment_ammo[ammo_type] || ammo_type])
	shot.shot_from = src
	for(var/turf/spot AS in vehicle.footprint)
		shot.hit_atoms += spot.contents
	if(shot.ammo.ammo_behavior_flags & AMMO_IFF)
		shot.iff_signal = user?.get_iff_signal()
	if(user)
		shot.def_zone = user.zone_selected
		log_combat(user, target, "fired at", src, "using [weapon]")
	shot.fire_at(target, user, src, shot.ammo.max_range, shot.ammo.shell_speed, get_angle_with_scatter(src, target, weapon.variance, shot.p_x, shot.p_y))
	vehicle.play_hull_noise(src, islist(weapon.fire_sound) ? pick(weapon.fire_sound) : weapon.fire_sound, GUN_FIRE_SOUND_VOLUME, weapon.fire_sound_vary, FIREARM_SOUND_RANGE)
	if(weapon.projectile_delay >= 1 SECONDS)
		INVOKE_ASYNC(src, PROC_REF(show_wait))
	magazine.current_rounds--
	update_ammo_hud()
	if(magazine.current_rounds <= 0)
		playsound(src, 'sound/weapons/guns/misc/empty_alarm.ogg', 25, TRUE)
		user?.balloon_alert(user, "empty!")
		update_appearance() // the spent one stays in there until it's swapped
	return TRUE

// ---- Ammo counter ----

/obj/structure/realspace/part/turret/proc/get_hud_icons()
	if(!weapon.ammo)
		return list(weapon.hud_state_empty, weapon.hud_state_empty)
	var/datum/ammo/ammo_type = weapon.ammo.default_ammo
	return list(initial(ammo_type.hud_state), initial(ammo_type.hud_state_empty))

/obj/structure/realspace/part/turret/proc/add_ammo_hud(mob/user)
	if(weapon)
		user?.hud_used?.add_ammo_hud(src, get_hud_icons(), weapon.ammo ? weapon.ammo.current_rounds : 0)

/obj/structure/realspace/part/turret/proc/remove_ammo_hud(mob/user)
	user?.hud_used?.remove_ammo_hud(src)

/obj/structure/realspace/part/turret/proc/update_ammo_hud()
	var/mob/living/gunner = get_gunner()
	gunner?.hud_used?.update_ammo_hud(src, get_hud_icons(), weapon.ammo ? weapon.ammo.current_rounds : 0)

// ---- Gunner's seat ----

/// What somebody inside is pointing at on the outside, or null if it's something in here
/datum/realspace_vehicle/proc/get_outside_target(mob/user, atom/target, params)
	target = get_turf_on_clickcatcher(target, user, params)
	if(!target || (!isturf(target) && !isturf(target.loc)))
		return null
	if(!footprint[get_turf(target)])
		return target
	// The darkness and the night vision are stuck to our floor, so the mouse finds that instead of the tile under them
	var/list/modifiers = params2list(params)
	if(!user.client || !modifiers["screen-loc"])
		return null
	var/turf/spot = params2turf(modifiers["screen-loc"], get_turf(user.client.eye || user), user.client)
	if(footprint[spot] || (!sees_outside(user) && is_over_bay(spot, modifiers["screen-loc"])))
		return null
	return spot

/obj/structure/realspace/seat/gunner
	name = "gunner's seat"
	desc = "A seat with a harness and the controls of the turret. Click on something outside to fire at it, and hold to keep firing. Push to a side to turn the turret, and the periscope with it."

/obj/structure/realspace/seat/gunner/proc/get_turret()
	return vehicle ? locate(/obj/structure/realspace/part/turret) in vehicle.pieces : null

/obj/structure/realspace/seat/gunner/post_buckle_mob(mob/living/buckled_mob)
	. = ..()
	RegisterSignal(buckled_mob, COMSIG_MOB_CLICKON, PROC_REF(on_gunner_click))
	RegisterSignal(buckled_mob, COMSIG_MOB_MOUSEDOWN, PROC_REF(on_gunner_mouse_down))
	var/obj/structure/realspace/part/turret/turret = get_turret()
	turret?.add_ammo_hud(buckled_mob)
	turret?.update_appearance()
	station?.set_zoomed_out(TRUE)

/obj/structure/realspace/seat/gunner/post_unbuckle_mob(mob/living/buckled_mob)
	. = ..()
	UnregisterSignal(buckled_mob, list(COMSIG_MOB_CLICKON, COMSIG_MOB_MOUSEDOWN))
	var/obj/structure/realspace/part/turret/turret = get_turret()
	if(!turret)
		return
	turret.remove_ammo_hud(buckled_mob)
	if(turret.shooter == buckled_mob)
		turret.stop_fire()
	turret.update_appearance()

/// What the gunner is aiming at with a click. Anything in the cabin, and in the gunner's hands, works as usual.
/obj/structure/realspace/seat/gunner/proc/get_aimed_at(mob/living/gunner, atom/target, params)
	var/list/modifiers = params2list(params)
	if(modifiers[BUTTON] != LEFT_CLICK || modifiers[SHIFT_CLICK] || modifiers[CTRL_CLICK] || modifiers[ALT_CLICK])
		return null
	return vehicle?.get_outside_target(gunner, target, params)

/// Pulls the trigger. It can't wait for the click, which only comes once the button is let go.
/obj/structure/realspace/seat/gunner/proc/on_gunner_mouse_down(mob/living/source, atom/object, turf/location, control, params)
	SIGNAL_HANDLER
	var/atom/target = get_aimed_at(source, object, params)
	var/obj/structure/realspace/part/turret/turret = get_turret()
	if(!target || !turret || source.incapacitated(TRUE))
		return
	INVOKE_ASYNC(turret, TYPE_PROC_REF(/obj/structure/realspace/part/turret, start_fire), source, target)

/// The click that comes after it shouldn't do anything else
/obj/structure/realspace/seat/gunner/proc/on_gunner_click(mob/living/source, atom/target, params)
	SIGNAL_HANDLER
	if(get_turret() && get_aimed_at(source, target, params))
		return COMSIG_MOB_CLICK_CANCELED
