/*
 * Colony weather: extras on top of TGMC's own weather (SSweather), which runs as it always has.
 *
 * TGMC's weather picks the events, tells players, draws the rain and does its effects (acid burns, washing,
 * putting out fires). While one of its events is on a ground map, this adds:
 * - Clouds: the daylight dims and greys (or turns sandy, or ashen), easing in as the event starts and out as it ends.
 * - Haze or fog: a screen for players outdoors, thick toward the edge of their view, tinted to match.
 * - Thunder and lightning during storms: the sky flashes, thunder rumbles, and now and then a bolt hits the ground.
 * - Mud: rain makes grass turn to mud faster (moist_grass.dm).
 *
 * It also adds three events of its own to TGMC's weather, on maps whose json has "weather_colony": true (Sector
 * Alpha): a thunderstorm, fog and overcast skies. TGMC's other maps keep their usual events.
 *
 * Admins: Fun > Colony Weather starts any weather the ground map can have, or ends the one going on.
 * TGMC's own Fun > Run Weather still works too.
 */

/// Map trait: the map also gets the colony's own weather events (thunderstorm, fog, overcast).
#define ZTRAIT_COLONY_WEATHER "weather_colony"

/// What a weather event looks and sounds like on the colony, at full strength.
/datum/colony_weather_effects
	/// Multiplies the daylight intensity.
	var/light_multiplier = 1
	/// How far the daylight colour is pulled toward cloud_color, 0 to 1.
	var/cloud_tint = 0
	var/cloud_color = "#7d8590"
	/// Haze/fog screen alpha, 0 for none.
	var/fog_alpha = 0
	/// Fog colour in daylight, or null for plain grey.
	var/fog_color
	/// Rain particles on screen, or null. TGMC's events draw their own rain, so only the thunderstorm uses this.
	var/precipitation
	/// Mud wear multiplier.
	var/mud_multiplier = 1
	/// Seconds between thunderclaps, or 0 for no thunder.
	var/thunder_min = 0
	var/thunder_max = 0
	/// Chance a thunderclap comes with a lightning strike.
	var/strike_chance = 0

/datum/colony_weather_effects/New(light_multiplier = 1, cloud_tint = 0, cloud_color = "#7d8590", fog_alpha = 0, fog_color, mud_multiplier = 1, thunder_min = 0, thunder_max = 0, strike_chance = 0, precipitation)
	src.light_multiplier = light_multiplier
	src.cloud_tint = cloud_tint
	src.cloud_color = cloud_color
	src.fog_alpha = fog_alpha
	src.fog_color = fog_color
	src.mud_multiplier = mud_multiplier
	src.thunder_min = thunder_min
	src.thunder_max = thunder_max
	src.strike_chance = strike_chance
	src.precipitation = precipitation

// ---- The colony's own events, run by TGMC's weather like any other ----

/// A thunderstorm. Rains like TGMC's rain (washes people, puts out fires), plus thunder and lightning.
/datum/weather/acid_rain/harmless/colony_storm
	name = "thunderstorm"
	desc = "Heavy rain, thunder and lightning."
	target_trait = ZTRAIT_COLONY_WEATHER
	probability = 30
	telegraph_duration = 400
	telegraph_message = span_danger("Thunder rumbles in the distance as dark clouds roll in.")
	telegraph_overlay = "rain_med"
	weather_message = span_danger("<i>The storm breaks! Rain lashes down and lightning splits the sky.</i>")
	weather_overlay = "rain_high"
	end_message = span_danger("The storm moves off, leaving a light drizzle.")
	end_overlay = "rain_low"
	weather_duration_lower = 1800
	weather_duration_upper = 3600

/// Weather with nothing drawn on the map: the colony's fog screens and the dimmed daylight are all of it.
/datum/weather/colony_sky
	area_type = /area
	protect_indoors = TRUE
	aesthetic = TRUE
	use_glow = FALSE
	telegraph_duration = 300
	end_duration = 300
	telegraph_overlay = null
	weather_overlay = null
	end_overlay = null

/datum/weather/colony_sky/generate_overlay_cache()
	return list()

/datum/weather/colony_sky/fog
	name = "fog"
	desc = "Thick fog. You can barely see a few metres ahead."
	target_trait = ZTRAIT_COLONY_WEATHER
	probability = 25
	telegraph_message = span_notice("Mist starts to gather along the ground.")
	weather_message = span_notice("A thick fog rolls in. You can barely see a few metres ahead.")
	end_message = span_notice("The fog starts to lift.")
	weather_duration_lower = 2400
	weather_duration_upper = 4800

/datum/weather/colony_sky/overcast
	name = "overcast"
	desc = "Grey clouds cover the sky."
	target_trait = ZTRAIT_COLONY_WEATHER
	probability = 40
	telegraph_message = null
	weather_message = span_notice("Grey clouds roll in and cover the sky.")
	end_message = span_notice("The clouds break up and the sky clears.")
	weather_duration_lower = 3000
	weather_duration_upper = 6000

// ---- The extras ----

SUBSYSTEM_DEF(colony_weather)
	name = "Colony Weather"
	wait = 1 SECONDS
	runlevels = RUNLEVEL_GAME
	/// Weather type -> /datum/colony_weather_effects. Subtypes before their parents: the first match wins.
	var/list/effects_by_type
	/// The ground z-levels. Empty until the first fire.
	var/list/ground_levels
	/// The TGMC weather going on over the ground, if any.
	var/datum/weather/active
	/// 0 to 1: how far in the active weather is (half while it gathers and while it clears).
	var/strength = 0
	/// What the extras are doing right now, worked out from active and strength. The light eases toward its target
	/// a little every second, so clouds darken the sky over half a minute or so instead of all at once.
	var/light_multiplier = 1
	var/cloud_tint = 0
	var/target_light_multiplier = 1
	var/target_cloud_tint = 0
	/// How far light_multiplier and cloud_tint move per second.
	var/light_ease_rate = 0.02
	var/cloud_color = "#7d8590"
	var/fog_alpha = 0
	var/fog_color
	var/precipitation
	/// world.time of the next thunderclap.
	var/next_thunder = 0

/datum/controller/subsystem/colony_weather/Initialize()
	effects_by_type = list(
		/datum/weather/acid_rain/harmless/colony_storm = new /datum/colony_weather_effects(0.45, 0.6, "#6f7682", 70, null, 2.5, 12, 35, 35, /atom/movable/screen/fullscreen/colony_weather/rain/heavy),
		/datum/weather/acid_rain/harmless = new /datum/colony_weather_effects(0.65, 0.45, "#7d8590", 40, null, 2, 45, 90, 0),
		/datum/weather/acid_rain = new /datum/colony_weather_effects(0.55, 0.5, "#7f8c6e", 50, "#c3ccb0", 2, 25, 60, 25),
		/datum/weather/colony_sky/fog = new /datum/colony_weather_effects(0.7, 0.45, "#8a9099", 200, null, 1.3),
		/datum/weather/colony_sky/overcast = new /datum/colony_weather_effects(0.75, 0.35),
		/datum/weather/ash_storm/sand = new /datum/colony_weather_effects(0.6, 0.55, "#b39466", 130, "#cfb48a"),
		/datum/weather/ash_storm = new /datum/colony_weather_effects(0.5, 0.6, "#5c4c46", 110, "#7a6a62"),
		/datum/weather/snow_storm = new /datum/colony_weather_effects(0.6, 0.5, "#c9d1dc", 120, "#e6ecf2"),
	)
	return SS_INIT_SUCCESS

/datum/controller/subsystem/colony_weather/fire(resumed)
	if(isnull(ground_levels))
		ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
		if(!length(ground_levels))
			can_fire = FALSE
			return
	update_active()
	update_viewers()
	var/datum/colony_weather_effects/effects = active && effects_by_type_of(active)
	if(effects?.thunder_min && active.stage == MAIN_STAGE && world.time >= next_thunder)
		next_thunder = world.time + rand(effects.thunder_min, effects.thunder_max) SECONDS
		thunder(prob(effects.strike_chance))

/// The effects for a TGMC weather, or null if it has none.
/datum/controller/subsystem/colony_weather/proc/effects_by_type_of(datum/weather/weather)
	for(var/weather_type in effects_by_type)
		if(istype(weather, weather_type))
			return effects_by_type[weather_type]

/// Finds the TGMC weather going on over the ground and works out what the extras should be doing. If more than one
/// is going on (an admin started one over another), the one that darkens the sky most wins.
/datum/controller/subsystem/colony_weather/proc/update_active()
	var/datum/weather/found
	var/found_darkness = 0
	for(var/datum/weather/weather AS in SSweather.processing)
		var/datum/colony_weather_effects/effects = effects_by_type_of(weather)
		if(weather.stage == END_STAGE || !effects)
			continue
		var/over_ground = FALSE
		for(var/z in weather.impacted_z_levels)
			if(z in ground_levels)
				over_ground = TRUE
				break
		if(!over_ground)
			continue
		var/darkness = (1 - effects.light_multiplier) * stage_strength(weather.stage) + 0.001
		if(darkness > found_darkness)
			found = weather
			found_darkness = darkness
	if(found != active)
		active = found
		if(active?.stage == STARTUP_STAGE || active?.stage == MAIN_STAGE)
			next_thunder = world.time + rand(5 SECONDS, 15 SECONDS)
		log_game("Colony weather: [active ? active.name : "clear"].")
	apply_effects(active)

/// Sets the extras for a weather (null for a clear sky), scaled by how far in it is. The light eases there unless
/// `instant`.
/datum/controller/subsystem/colony_weather/proc/apply_effects(datum/weather/weather, instant = FALSE)
	var/datum/colony_weather_effects/effects = weather && effects_by_type_of(weather)
	strength = stage_strength(weather?.stage)
	if(!effects)
		strength = 0
	target_light_multiplier = LERP(1, effects?.light_multiplier || 1, strength)
	target_cloud_tint = (effects?.cloud_tint || 0) * strength
	if(instant)
		light_multiplier = target_light_multiplier
		cloud_tint = target_cloud_tint
	else
		light_multiplier += clamp(target_light_multiplier - light_multiplier, -light_ease_rate, light_ease_rate)
		cloud_tint += clamp(target_cloud_tint - cloud_tint, -light_ease_rate, light_ease_rate)
	cloud_color = effects?.cloud_color || "#7d8590"
	fog_alpha = round((effects?.fog_alpha || 0) * strength)
	fog_color = effects?.fog_color
	precipitation = strength >= 1 ? effects?.precipitation : null
	GLOB.mud_wear_multiplier = LERP(1, effects?.mud_multiplier || 1, strength)

/// How strongly a weather's extras apply at a stage: half while it gathers and while it clears.
/datum/controller/subsystem/colony_weather/proc/stage_strength(stage)
	switch(stage)
		if(MAIN_STAGE)
			return 1
		if(STARTUP_STAGE, WIND_DOWN_STAGE)
			return 0.5
	return 0

/// TRUE if the turf is out under the sky on the ground map.
/datum/controller/subsystem/colony_weather/proc/is_outdoors(turf/place)
	if(!place || !(place.z in ground_levels))
		return FALSE
	var/area/place_area = get_area(place)
	return place_area && place_area.ceiling < CEILING_GLASS

/// Shows or hides the rain and fog screens for every player, depending on whether they're outdoors.
/datum/controller/subsystem/colony_weather/proc/update_viewers()
	var/daylight = clamp(SSdaylight.current_intensity, 0, 1)
	var/haze_color = color_interpolate("#262b33", fog_color || "#d3d9e0", daylight)
	for(var/mob/viewer AS in GLOB.player_list)
		var/outdoors = is_outdoors(get_turf(viewer))
		var/atom/movable/screen/fullscreen/colony_weather/rain_screen = viewer.fullscreens["colony_rain"]
		if(outdoors && precipitation)
			if(rain_screen?.type != precipitation)
				viewer.overlay_fullscreen("colony_rain", precipitation)
		else if(rain_screen && !rain_screen.removal_timer)
			viewer.clear_fullscreen("colony_rain", 2 SECONDS)
		var/atom/movable/screen/fullscreen/colony_weather/fog/fog_screen = viewer.fullscreens["colony_fog"]
		if(outdoors && fog_alpha)
			if(!fog_screen || fog_screen.removal_timer)
				fog_screen = viewer.overlay_fullscreen("colony_fog", /atom/movable/screen/fullscreen/colony_weather/fog)
				fog_screen.alpha = 0
			if(fog_screen.target_alpha != fog_alpha || fog_screen.color != haze_color)
				fog_screen.target_alpha = fog_alpha
				animate(fog_screen, alpha = fog_alpha, color = haze_color, time = 10 SECONDS)
		else if(fog_screen && !fog_screen.removal_timer)
			viewer.clear_fullscreen("colony_fog", 5 SECONDS)
		CHECK_TICK

/// A lightning flash and a rumble, and with `strike` a bolt hitting the ground.
/datum/controller/subsystem/colony_weather/proc/thunder(strike = FALSE)
	var/obj/wash = SSdaylight.wash_source
	if(!QDELETED(wash))
		var/old_color = wash.color
		var/old_alpha = wash.alpha
		animate(wash, color = "#e6ecff", alpha = 255, time = 1)
		animate(color = old_color, alpha = old_alpha, time = 2)
		animate(color = "#e6ecff", alpha = 230, time = 1)
		animate(color = old_color, alpha = old_alpha, time = 6)
	var/rumble = pick('sound/effects/explosion/far1.ogg', 'sound/effects/explosion/far2.ogg', 'sound/effects/explosion/far3.ogg', 'sound/effects/explosion/far4.ogg')
	for(var/mob/listener AS in GLOB.player_list)
		var/turf/listener_turf = get_turf(listener)
		if(listener_turf && (listener_turf.z in ground_levels))
			listener.playsound_local(listener_turf, rumble, is_outdoors(listener_turf) ? 45 : 25, TRUE)
	if(strike)
		var/turf/strike_turf = pick_strike_turf()
		if(strike_turf)
			lightning_strike(strike_turf)

/// Usually near someone outdoors so it's seen, otherwise anywhere in the open.
/datum/controller/subsystem/colony_weather/proc/pick_strike_turf()
	var/list/outdoor_players = list()
	for(var/mob/living/player AS in GLOB.alive_human_list + GLOB.alive_xeno_list)
		if(player.client && is_outdoors(get_turf(player)))
			outdoor_players += player
	if(length(outdoor_players) && prob(70))
		var/turf/near = get_turf(pick(outdoor_players))
		for(var/i in 1 to 10)
			var/turf/candidate = locate(clamp(near.x + rand(-10, 10), 1, world.maxx), clamp(near.y + rand(-10, 10), 1, world.maxy), near.z)
			if(candidate && !isclosedturf(candidate) && is_outdoors(candidate))
				return candidate
	for(var/i in 1 to 30)
		var/turf/candidate = locate(rand(1, world.maxx), rand(1, world.maxy), pick(ground_levels))
		if(candidate && !isclosedturf(candidate) && !isspaceturf(candidate) && is_outdoors(candidate))
			return candidate

/// A bolt of lightning hits the turf: burns and knocks down whoever is on it, singes those next to it.
/datum/controller/subsystem/colony_weather/proc/lightning_strike(turf/strike_turf)
	new /obj/effect/colony_lightning(strike_turf)
	// Loud enough to make you jump, not to deafen: it falls off quickly with distance.
	playsound(strike_turf, 'sound/effects/lightningbolt.ogg', 65, TRUE, 20, 3)
	for(var/mob/living/victim in range(1, strike_turf))
		if(victim.stat == DEAD)
			continue
		if(get_turf(victim) == strike_turf)
			victim.apply_damage(30, BURN, blocked = ENERGY, updating_health = TRUE)
			victim.Knockdown(3 SECONDS)
			to_chat(victim, span_userdanger("Lightning strikes you!"))
		else
			victim.apply_damage(10, BURN, blocked = ENERGY, updating_health = TRUE)
			victim.Stagger(2 SECONDS)
			to_chat(victim, span_danger("Lightning strikes right next to you!"))
	strike_turf.ignite(8, 10)

/obj/effect/colony_lightning
	name = "lightning"
	icon = 'icons/effects/beam.dmi'
	icon_state = "lightning1"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = ABOVE_TREE_LAYER
	light_system = STATIC_LIGHT
	light_range = 6
	light_power = 3
	light_color = "#cfdcff"

/obj/effect/colony_lightning/Initialize(mapload)
	. = ..()
	icon_state = "lightning[rand(1, 11)]"
	// Stretch the bolt up from the ground into the sky.
	transform = matrix(1.5, 0, 0, 0, 10, 144)
	animate(src, alpha = 0, time = 0.6 SECONDS, easing = EASE_IN)
	QDEL_IN(src, 0.6 SECONDS)

/// Weather screens. Hidden indoors, kept on for the dead and ghosts so observers see the weather too.
/atom/movable/screen/fullscreen/colony_weather
	icon = null
	icon_state = ""
	show_when_dead = TRUE
	/// The alpha it's animating to.
	var/target_alpha = 0

/// The particles are positioned around the middle of the screen, so it isn't anchored at the corner.
/atom/movable/screen/fullscreen/colony_weather/rain
	screen_loc = "CENTER"
	var/particle_type = /particles/colony_weather/rain

/atom/movable/screen/fullscreen/colony_weather/rain/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	particles = new particle_type

/atom/movable/screen/fullscreen/colony_weather/rain/Destroy()
	QDEL_NULL(particles)
	return ..()

/atom/movable/screen/fullscreen/colony_weather/rain/heavy
	particle_type = /particles/colony_weather/rain/heavy

/// Clear around you, thick toward the edge of your view.
/atom/movable/screen/fullscreen/colony_weather/fog
	icon = 'ntf_modular/icons/effects/colony_fog.dmi'
	icon_state = "fog"
	alpha = 0

/particles/colony_weather
	icon = 'ntf_modular/icons/effects/particles/generic.dmi'
	width = 1200
	height = 1000

/particles/colony_weather/rain
	icon_state = list("drop" = 5, "dot" = 1)
	color = "#a9c4dd"
	count = 500
	spawning = 6
	lifespan = 0.8 SECONDS
	fade = 0.2 SECONDS
	position = generator(GEN_BOX, list(-560, 380, 0), list(560, 460, 0))
	velocity = list(-3, -30)
	gravity = list(0, -2)
	drift = generator(GEN_CIRCLE, 0, 1)

/particles/colony_weather/rain/heavy
	count = 900
	spawning = 12
	velocity = list(-8, -36)

/// Clouds dim and tint the daylight.
/datum/controller/subsystem/daylight/get_phase_light_state()
	. = ..()
	var/datum/controller/subsystem/colony_weather/weather = SScolony_weather
	if(!weather || !islist(.))
		return
	.["intensity"] = clamp(.["intensity"] * weather.light_multiplier, 0, 1)
	if(weather.cloud_tint)
		.["color"] = color_interpolate(.["color"], weather.cloud_color, weather.cloud_tint)

ADMIN_VERB(set_colony_weather, R_FUN, "Colony Weather", "Start a weather on the ground map, or end the one going on", ADMIN_CATEGORY_FUN)
	var/list/ground = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(ground))
		to_chat(user, span_warning("There's no ground map."))
		return
	var/datum/weather/active = SScolony_weather.active
	var/list/choices = list()
	if(active)
		choices["End the [active.name]"] = "end"
	for(var/datum/weather/weather_type AS in subtypesof(/datum/weather))
		if(SSmapping.level_trait(ground[1], initial(weather_type.target_trait)))
			choices["Start [initial(weather_type.name)]"] = weather_type
	if(!length(choices))
		to_chat(user, span_warning("This map has no weather."))
		return
	var/picked = tgui_input_list(user, "Weather now: [active ? "[active.name]" : "clear"]. Starting a weather ends the one going on first.", "Colony weather", choices)
	if(!picked)
		return
	var/choice = choices[picked]
	if(active)
		active.wind_down()
	if(choice != "end")
		SSweather.run_weather(choice, ground)
	message_admins("[key_name_admin(user)] used Colony Weather: [picked].")
	log_admin("[key_name(user)] used Colony Weather: [picked].")

#undef ZTRAIT_COLONY_WEATHER
