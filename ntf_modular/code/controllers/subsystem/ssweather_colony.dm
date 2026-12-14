/*
 * Colony weather: clear, overcast, rain, fog and thunderstorms on the ground map, on top of NTF's day/night
 * cycle (SSdaylight).
 *
 * - The weather drifts from one state to the next every few minutes (clear -> overcast -> rain -> storm...).
 * - Clouds dim and grey the daylight through one hook on SSdaylight, so day and night keep working.
 * - Rain/snow and fog are screen effects shown only to players who are outdoors on the ground map:
 *   one particle screen and one fog screen per player, checked once a second. No per-turf work.
 * - Rain makes grass turn to mud faster (moist_grass.dm) and puts out burning people outdoors.
 * - Thunderstorms flash the sky, rumble, and now and then a bolt of lightning hits the ground.
 * - On snow maps, rain falls as snow.
 *
 * Admins: Fun > Set Colony Weather picks a state and holds it, or hands it back to the automatic cycle.
 */

#define COLONY_WEATHER_CLEAR "Clear"
#define COLONY_WEATHER_OVERCAST "Overcast"
#define COLONY_WEATHER_RAIN "Rain"
#define COLONY_WEATHER_FOG "Fog"
#define COLONY_WEATHER_STORM "Thunderstorm"

/datum/colony_weather_state
	var/name = "Weather"
	/// Said to everyone on the ground map when this weather starts.
	var/start_message
	/// Said instead on snow maps, if set.
	var/start_message_snow
	/// Multiplies the daylight intensity.
	var/light_multiplier = 1
	/// How far the daylight colour is pulled toward cloud grey, 0 to 1.
	var/cloud_tint = 0
	/// Rain (or snow) particle screen type, or null.
	var/precipitation
	/// Fog screen alpha, 0 for none.
	var/fog_alpha = 0
	/// Mud wear multiplier while this weather lasts.
	var/mud_multiplier = 1
	/// Lightning and thunder.
	var/thunder = FALSE
	/// How long it lasts.
	var/min_duration = 5 MINUTES
	var/max_duration = 10 MINUTES
	/// What it can turn into next -> weight.
	var/list/next_states = list()

/datum/colony_weather_state/clear
	name = COLONY_WEATHER_CLEAR
	start_message = "The clouds break up and the sky clears."
	min_duration = 8 MINUTES
	max_duration = 15 MINUTES
	next_states = list(COLONY_WEATHER_OVERCAST = 6, COLONY_WEATHER_FOG = 2)

/datum/colony_weather_state/overcast
	name = COLONY_WEATHER_OVERCAST
	start_message = "Grey clouds roll in and cover the sky."
	light_multiplier = 0.75
	cloud_tint = 0.35
	next_states = list(COLONY_WEATHER_CLEAR = 3, COLONY_WEATHER_RAIN = 4, COLONY_WEATHER_FOG = 2)

/datum/colony_weather_state/rain
	name = COLONY_WEATHER_RAIN
	start_message = "It starts to rain."
	start_message_snow = "It starts to snow."
	light_multiplier = 0.6
	cloud_tint = 0.5
	precipitation = /atom/movable/screen/fullscreen/colony_weather/rain
	fog_alpha = 50
	mud_multiplier = 2
	next_states = list(COLONY_WEATHER_OVERCAST = 4, COLONY_WEATHER_STORM = 2, COLONY_WEATHER_FOG = 1)

/datum/colony_weather_state/fog
	name = COLONY_WEATHER_FOG
	start_message = "A thick fog rolls in. You can barely see a few metres ahead."
	light_multiplier = 0.7
	cloud_tint = 0.45
	fog_alpha = 200
	mud_multiplier = 1.3
	min_duration = 4 MINUTES
	max_duration = 8 MINUTES
	next_states = list(COLONY_WEATHER_CLEAR = 3, COLONY_WEATHER_OVERCAST = 3)

/datum/colony_weather_state/storm
	name = COLONY_WEATHER_STORM
	start_message = "Thunder rumbles overhead as the rain turns into a storm."
	start_message_snow = "Thunder rumbles overhead as the snow turns into a blizzard."
	light_multiplier = 0.45
	cloud_tint = 0.6
	precipitation = /atom/movable/screen/fullscreen/colony_weather/rain/heavy
	fog_alpha = 70
	mud_multiplier = 2.5
	thunder = TRUE
	min_duration = 3 MINUTES
	max_duration = 6 MINUTES
	next_states = list(COLONY_WEATHER_RAIN = 5, COLONY_WEATHER_OVERCAST = 1)

SUBSYSTEM_DEF(colony_weather)
	name = "Colony Weather"
	wait = 1 SECONDS
	runlevels = RUNLEVEL_GAME
	/// Weather name -> /datum/colony_weather_state.
	var/list/states = list()
	var/datum/colony_weather_state/current
	/// world.time the weather changes next.
	var/next_change = 0
	/// Set by an admin: the weather stays as it is.
	var/locked = FALSE
	/// The ground z-levels. Empty until the first fire.
	var/list/ground_levels
	/// TRUE on snow maps: precipitation falls as snow.
	var/snowy = FALSE
	/// world.time of the next thunder clap.
	var/next_thunder = 0
	/// Counts fires, for things done every few seconds.
	var/fire_count = 0

/datum/controller/subsystem/colony_weather/Initialize()
	for(var/state_type in subtypesof(/datum/colony_weather_state))
		var/datum/colony_weather_state/state = new state_type
		states[state.name] = state
	return SS_INIT_SUCCESS

/datum/controller/subsystem/colony_weather/fire(resumed)
	if(isnull(ground_levels))
		ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
		if(!length(ground_levels))
			can_fire = FALSE
			return
		snowy = length(SSmapping.levels_by_trait(ZTRAIT_SNOWSTORM)) > 0
	if(!current)
		set_weather(pickweight(list(COLONY_WEATHER_CLEAR = 5, COLONY_WEATHER_OVERCAST = 3, COLONY_WEATHER_FOG = 1)), announce = FALSE)
	else if(!locked && world.time >= next_change)
		set_weather(pickweight(current.next_states))
	fire_count++
	update_viewers()
	if(current.thunder && world.time >= next_thunder)
		next_thunder = world.time + rand(12 SECONDS, 35 SECONDS)
		thunder()
	if(current.precipitation && !(fire_count % 5))
		douse_fires()

/// Changes the weather.
/datum/controller/subsystem/colony_weather/proc/set_weather(state_name, announce = TRUE)
	var/datum/colony_weather_state/new_state = states[state_name]
	if(!new_state)
		return
	current = new_state
	next_change = world.time + rand(new_state.min_duration, new_state.max_duration)
	next_thunder = world.time + rand(5 SECONDS, 15 SECONDS)
	GLOB.mud_wear_multiplier = new_state.mud_multiplier
	refresh_daylight()
	log_game("Colony weather is now [new_state.name].")
	if(!announce)
		return
	var/message = (snowy && new_state.start_message_snow) || new_state.start_message
	for(var/mob/listener AS in GLOB.player_list)
		var/turf/listener_turf = get_turf(listener)
		if(listener_turf && (listener_turf.z in ground_levels))
			to_chat(listener, span_notice(message))

/// Re-lights the daylight with the new cloud cover, over 30 seconds, unless an admin has fixed the time of day.
/datum/controller/subsystem/colony_weather/proc/refresh_daylight()
	if(!SSdaylight.initialized || SSdaylight.manual_time >= 0 || SSdaylight.time_locked || SSdaylight.cycle_locked)
		return
	var/list/light_state = SSdaylight.get_phase_light_state()
	SSdaylight.set_target(light_state["intensity"], light_state["color"], 30 SECONDS)

/// TRUE if the turf is out under the sky on the ground map.
/datum/controller/subsystem/colony_weather/proc/is_outdoors(turf/place)
	if(!place || !(place.z in ground_levels))
		return FALSE
	var/area/place_area = get_area(place)
	return place_area && place_area.ceiling < CEILING_GLASS

/// Shows or hides the rain and fog screens for every player, depending on whether they're outdoors.
/datum/controller/subsystem/colony_weather/proc/update_viewers()
	var/fog_color = color_interpolate("#262b33", "#d3d9e0", clamp(SSdaylight.current_intensity, 0, 1))
	var/rain_type = current.precipitation
	if(rain_type && snowy)
		rain_type = /atom/movable/screen/fullscreen/colony_weather/snow
	for(var/mob/viewer AS in GLOB.player_list)
		var/outdoors = is_outdoors(get_turf(viewer))
		var/atom/movable/screen/fullscreen/colony_weather/rain_screen = viewer.fullscreens["colony_rain"]
		if(outdoors && rain_type)
			if(rain_screen?.type != rain_type)
				viewer.overlay_fullscreen("colony_rain", rain_type)
		else if(rain_screen && !rain_screen.removal_timer)
			viewer.clear_fullscreen("colony_rain", 2 SECONDS)

		var/atom/movable/screen/fullscreen/colony_weather/fog/fog_screen = viewer.fullscreens["colony_fog"]
		if(outdoors && current.fog_alpha)
			if(!fog_screen || fog_screen.removal_timer)
				fog_screen = viewer.overlay_fullscreen("colony_fog", /atom/movable/screen/fullscreen/colony_weather/fog)
				fog_screen.alpha = 0
			if(fog_screen.target_alpha != current.fog_alpha || fog_screen.color != fog_color)
				fog_screen.target_alpha = current.fog_alpha
				animate(fog_screen, alpha = current.fog_alpha, color = fog_color, time = 3 SECONDS)
		else if(fog_screen && !fog_screen.removal_timer)
			viewer.clear_fullscreen("colony_fog", 3 SECONDS)
		CHECK_TICK

/// Rain puts out people burning in the open.
/datum/controller/subsystem/colony_weather/proc/douse_fires()
	for(var/mob/living/burning AS in GLOB.alive_human_list + GLOB.alive_xeno_list)
		if(burning.on_fire && is_outdoors(get_turf(burning)))
			burning.ExtinguishMob()
			to_chat(burning, span_notice("The rain puts out the flames."))

/// A lightning flash, a rumble, and sometimes a strike.
/datum/controller/subsystem/colony_weather/proc/thunder()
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
			listener.playsound_local(listener_turf, rumble, is_outdoors(listener_turf) ? 60 : 30, TRUE)
	if(prob(35))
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
	playsound(strike_turf, 'sound/effects/lightningbolt.ogg', 100, TRUE, 20)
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

/atom/movable/screen/fullscreen/colony_weather/snow
	screen_loc = "CENTER"

/atom/movable/screen/fullscreen/colony_weather/snow/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	particles = new /particles/colony_weather/snow

/atom/movable/screen/fullscreen/colony_weather/snow/Destroy()
	QDEL_NULL(particles)
	return ..()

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

/particles/colony_weather/snow
	icon_state = list("dot" = 3, "cross" = 2)
	color = "#f2f7ff"
	count = 500
	spawning = 4
	lifespan = 3 SECONDS
	fade = 1 SECONDS
	position = generator(GEN_BOX, list(-560, 380, 0), list(560, 460, 0))
	velocity = list(-1, -8)
	gravity = list(0, -0.6)
	drift = generator(GEN_CIRCLE, 0, 3)
	spin = generator(GEN_NUM, -6, 6)

/// Clouds dim and grey the daylight.
/datum/controller/subsystem/daylight/get_phase_light_state()
	. = ..()
	var/datum/colony_weather_state/weather = SScolony_weather?.current
	if(!weather || !islist(.))
		return
	.["intensity"] = clamp(.["intensity"] * weather.light_multiplier, 0, 1)
	if(weather.cloud_tint)
		.["color"] = color_interpolate(.["color"], "#7d8590", weather.cloud_tint)

ADMIN_VERB(set_colony_weather, R_FUN, "Set Colony Weather", "Set the weather on the ground map, or let it change on its own again", ADMIN_CATEGORY_FUN)
	var/list/choices = list("Automatic") + SScolony_weather.states
	var/choice = tgui_input_list(user, "Current weather: [SScolony_weather.current?.name || "none yet"][SScolony_weather.locked ? " (held)" : ""]. Pick one to hold it, or Automatic.", "Colony weather", choices)
	if(!choice)
		return
	if(choice == "Automatic")
		SScolony_weather.locked = FALSE
		SScolony_weather.next_change = world.time
	else
		SScolony_weather.locked = TRUE
		SScolony_weather.set_weather(choice)
	message_admins("[key_name_admin(user)] set the colony weather to [choice].")
	log_admin("[key_name(user)] set the colony weather to [choice].")

#undef COLONY_WEATHER_CLEAR
#undef COLONY_WEATHER_OVERCAST
#undef COLONY_WEATHER_RAIN
#undef COLONY_WEATHER_FOG
#undef COLONY_WEATHER_STORM
