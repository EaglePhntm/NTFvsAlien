// Artillery barrage: after a warning, shells rain down on one zone of the colony map. Each shell has a big
// blast and throws a ring of high-damage shrapnel.

/datum/round_event_control/colony_disaster/artillery
	name = "Artillery barrage"
	typepath = /datum/round_event/colony_artillery
	earliest_start = 30 MINUTES
	/// Set by an admin forcing the event: the barrage centres here instead of on a random zone.
	var/turf/admin_center

/datum/round_event_control/colony_disaster/artillery/admin_setup(mob/admin)
	admin_center = null
	if(!admin?.client)
		return
	if(tgui_alert(admin, "Centre the barrage where you are standing? No picks a random zone on the colony.", "Artillery barrage", list("Yes", "No")) != "Yes")
		return
	var/turf/here = get_turf(admin)
	if(here && (here.z in SSmapping.levels_by_trait(ZTRAIT_GROUND)))
		admin_center = here
	else
		to_chat(admin, span_warning("You aren't on the colony map, so the barrage picks a random zone."))

/datum/round_event/colony_artillery
	/// The middle of the shelled zone.
	var/turf/center
	/// How far from the centre shells land.
	var/zone_radius = 7
	/// Time between the warning and the first shell.
	var/warning_time = 30 SECONDS
	/// Time between a shell's whistle and its impact.
	var/fall_time = 3 SECONDS
	/// How many shells the barrage fires.
	var/shell_count = 12
	var/shells_fired = 0
	var/shells_landed = 0

/datum/round_event/colony_artillery/start()
	var/datum/round_event_control/colony_disaster/artillery/artillery_control = control
	if(artillery_control?.admin_center)
		center = artillery_control.admin_center
		artillery_control.admin_center = null
	else
		center = pick_zone()
	if(!center)
		qdel(src)
		return
	shell_count = clamp(10 + round(current_players / 5), 10, 24)
	var/area/zone = get_area(center)
	colony_disaster_radio(colony_disaster_human_factions(), "Sensor Network", "Counter-battery RADAR detecting possible shells inbound to [zone.name], impact in [warning_time / 10] seconds. Seek shelter.")
	colony_disaster_hive_message("The sky screams. Fire is about to rain on [zone.name].", center)
	notify_ghosts("Artillery is about to shell [zone.name]!", source = center, action = NOTIFY_JUMP, header = "Artillery barrage")
	addtimer(CALLBACK(src, PROC_REF(fire_shell)), warning_time)

/datum/round_event/colony_artillery/Destroy(force, ...)
	center = null
	return ..()

/// Usually near someone standing in the open on the colony, sometimes anywhere.
/datum/round_event/colony_artillery/proc/pick_zone()
	var/list/z_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(z_levels))
		return null
	if(prob(70))
		var/list/candidates = list()
		for(var/mob/living/living AS in GLOB.alive_human_list + GLOB.alive_xeno_list)
			var/turf/living_turf = get_turf(living)
			if(living_turf && (living_turf.z in z_levels) && colony_disaster_open_sky(living_turf))
				candidates += living_turf
		if(length(candidates))
			var/turf/near = pick(candidates)
			var/turf/shifted = locate(clamp(near.x + rand(-6, 6), 1, world.maxx), clamp(near.y + rand(-6, 6), 1, world.maxy), near.z)
			return colony_disaster_shellable(shifted) ? shifted : near
	return colony_disaster_random_turf()

/// A random shellable turf in the zone, or the centre.
/datum/round_event/colony_artillery/proc/pick_impact_turf()
	for(var/i in 1 to 15)
		var/turf/candidate = locate(clamp(center.x + rand(-zone_radius, zone_radius), 1, world.maxx), clamp(center.y + rand(-zone_radius, zone_radius), 1, world.maxy), center.z)
		if(colony_disaster_shellable(candidate))
			return candidate
	return center

/datum/round_event/colony_artillery/proc/fire_shell()
	shells_fired++
	var/turf/impact = pick_impact_turf()
	var/obj/effect/overlay/blinking_laser/marker = new(impact)
	playsound(impact, 'sound/weapons/guns/misc/howitzer_whistle.ogg', 80, TRUE, 15)
	addtimer(CALLBACK(src, PROC_REF(shell_impact), impact, marker), fall_time)
	if(shells_fired < shell_count)
		addtimer(CALLBACK(src, PROC_REF(fire_shell)), rand(1.5 SECONDS, 4 SECONDS))

/datum/round_event/colony_artillery/proc/shell_impact(turf/impact, obj/effect/overlay/blinking_laser/marker)
	qdel(marker)
	colony_artillery_detonate(impact)
	shells_landed++
	if(shells_landed >= shell_count)
		qdel(src)

/// One artillery shell going off: a big blast plus a ring of shrapnel.
/proc/colony_artillery_detonate(turf/impact, shrapnel_count = 24)
	for(var/obj/machinery/deployable/mounted/sentry/ads_system/ads in range(GLOB.ads_intercept_range,impact))
		if(!COOLDOWN_FINISHED(ads, intercept_cooldown))
			continue
		if(ads.try_intercept(impact, null, 0.5, 5))
			return
	explosion(impact, 1, 3, 6, 8, 7, adminlog = FALSE)
	var/datum/ammo/shrapnel_ammo = GLOB.ammo_list[/datum/ammo/bullet/colony_artillery_shrapnel]
	var/offset = rand(0, 359)
	for(var/i in 1 to shrapnel_count)
		var/atom/movable/projectile/shard = new(impact)
		shard.generate_bullet(shrapnel_ammo)
		var/angle = round(offset + (i - 1) * (360 / shrapnel_count) + rand(-6, 6)) % 360
		if(angle < 0)
			angle += 360
		shard.fire_at(null, null, impact, shrapnel_ammo.max_range, shrapnel_ammo.shell_speed, angle, TRUE, loc_override = impact, scan_loc = TRUE)

/datum/ammo/bullet/colony_artillery_shrapnel
	name = "artillery shrapnel"
	icon_state = "flechette"
	ammo_behavior_flags = AMMO_BALLISTIC
	accuracy_variation = 10
	max_range = 8
	damage = 60
	penetration = 25
	sundering = 5
	damage_falloff = 2
	shrapnel_chance = 30
