/*
 * Moist grass: every grass turf on the ground maps wears down into mud as things cross it.
 *
 * Five stages: grassland, worn grass, grass and mud, grassy mud, deep mud. People and animals wear it a little
 * per step, big xenos more, vehicles and mechs a lot; rain and storms make it wear faster (see colony_weather).
 * The muddier it is, the more it slows whatever crosses it, and power armor and vehicles can fall over or
 * get stuck in it.
 *
 * Performance: there is no processing at all. A turf only does work when something steps on it: a couple of
 * numbers change, and its icon changes only when it crosses into a new stage. Mud doesn't grow back during
 * a round.
 *
 * Power armor (the power_armor patch) and modular mechs (the modular_mechs patch) are reached with hascall(),
 * so this compiles and works with or without them.
 */

#define MUD_GRASSLAND 1
#define MUD_WORN 2
#define MUD_GRASS_AND_MUD 3
#define MUD_GRASSY_MUD 4
#define MUD_DEEP 5

/// Wear needed to reach each stage, by stage.
GLOBAL_LIST_INIT(mud_stage_wear, list(0, 25, 60, 110, 170))
/// Wear never goes above this.
#define MUD_MAX_WEAR 200
/// Wear multiplier from the weather: 1 when dry, more when it rains. Set by SScolony_weather.
GLOBAL_VAR_INIT(mud_wear_multiplier, 1)

/// Stage names, by stage.
GLOBAL_LIST_INIT(mud_stage_names, list("grass", "worn grass", "grass and mud", "grassy mud", "deep mud"))
GLOBAL_LIST_INIT(mud_stage_descs, list(
	"Lush, springy grass, damp underfoot.",
	"Grass worn flat by traffic, with bare patches showing through.",
	"Churned grass and soft mud. Slows you down a little.",
	"Mostly mud now, with a few tufts of grass. Heavy going.",
	"Deep, sucking mud. Slow to wade through, and heavy machines bog down in it.",
))
/// Extra movement delay for a mob stepping onto each stage, in deciseconds.
GLOBAL_LIST_INIT(mud_mob_slowdown, list(0, 0, 0.4, 0.9, 1.6))
/// Extra move cooldown for a vehicle or mech entering each stage, in deciseconds.
GLOBAL_LIST_INIT(mud_vehicle_slowdown, list(0, 0, 0.5, 1.5, 3))
/// Percent chance, per step, for a vehicle or mech to bog down for a few seconds, by stage.
GLOBAL_LIST_INIT(mud_vehicle_stuck_chance, list(0, 0, 0, 3, 8))
/// Percent chance, per step, for a modular mech to topple (before its own stability), by stage.
GLOBAL_LIST_INIT(mud_mech_topple_chance, list(0, 0, 0, 2, 5))
/// Percent chance, per step, for someone in power armor to fall over (times the frame's weight), by stage.
GLOBAL_LIST_INIT(mud_power_armor_fall_chance, list(0, 0, 1, 4, 8))
/// Percent chance, per step, for someone in power armor to sink in and get stuck, by stage.
GLOBAL_LIST_INIT(mud_power_armor_stuck_chance, list(0, 0, 0, 4, 10))

/turf/open/ground/grass
	/// FALSE for grass that never turns to mud (beach edges and so on).
	var/moist = TRUE
	/// Accumulated wear from things crossing it.
	var/mud_wear = 0
	/// Current stage, MUD_GRASSLAND to MUD_DEEP.
	var/mud_stage = MUD_GRASSLAND
	/// Stage it starts at, for mapping in mud.
	var/starting_mud_stage = MUD_GRASSLAND
	/// Which of the 4 mud sprite variants this turf uses, picked to match its grass the first time it wears.
	var/mud_variant

/turf/open/ground/grass/beach
	moist = FALSE

/turf/open/ground/grass/Initialize(mapload)
	. = ..()
	if(moist && starting_mud_stage > MUD_GRASSLAND)
		mud_wear = GLOB.mud_stage_wear[starting_mud_stage]
		set_mud_stage(starting_mud_stage)

/turf/open/ground/grass/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(!moist || arrived.throwing)
		return
	var/wear
	if(isliving(arrived))
		var/mob/living/walker = arrived
		if(walker.buckled) // whatever they're buckled to wears it instead
			return
		wear = walker.mob_size >= MOB_SIZE_BIG ? 3 : 1
	else if(isvehicle(arrived))
		if(isarmoredvehicle(arrived))
			wear = 8
		else if(ismecha(arrived))
			wear = 5
		else
			wear = 3
	else
		return
	add_mud_wear(wear * GLOB.mud_wear_multiplier)
	if(mud_stage > MUD_WORN)
		apply_mud_effects(arrived)

/// Adds wear, moving to the next stage when it crosses a threshold.
/turf/open/ground/grass/proc/add_mud_wear(amount)
	if(mud_wear >= MUD_MAX_WEAR)
		return
	mud_wear = min(mud_wear + amount, MUD_MAX_WEAR)
	var/new_stage = mud_stage
	while(new_stage < MUD_DEEP && mud_wear >= GLOB.mud_stage_wear[new_stage + 1])
		new_stage++
	if(new_stage != mud_stage)
		set_mud_stage(new_stage)

/// Changes the stage and the sprite, name and footsteps with it.
/turf/open/ground/grass/proc/set_mud_stage(new_stage)
	new_stage = clamp(new_stage, MUD_GRASSLAND, MUD_DEEP)
	mud_stage = new_stage
	name = GLOB.mud_stage_names[new_stage]
	desc = GLOB.mud_stage_descs[new_stage]
	if(new_stage == MUD_GRASSLAND)
		icon = initial(icon)
		icon_state = initial(icon_state)
		shoefootstep = initial(shoefootstep)
		barefootstep = initial(barefootstep)
		mediumxenofootstep = initial(mediumxenofootstep)
		return
	if(!mud_variant)
		switch(icon_state)
			if("grass1")
				mud_variant = 1
			if("grass2")
				mud_variant = 2
			if("grass3")
				mud_variant = 3
			else
				mud_variant = rand(1, 4)
	icon = 'ntf_modular/icons/turf/moist_grass.dmi'
	icon_state = "mud[new_stage]_[mud_variant]"
	var/footstep = new_stage >= MUD_GRASSY_MUD ? FOOTSTEP_WET : (new_stage == MUD_GRASS_AND_MUD ? FOOTSTEP_DIRT : FOOTSTEP_GRASS)
	shoefootstep = footstep
	barefootstep = footstep
	mediumxenofootstep = footstep

/// Slowdown, and falls and bogging down for power armor and vehicles.
/turf/open/ground/grass/proc/apply_mud_effects(atom/movable/arrived)
	if(isvehicle(arrived))
		mud_vehicle_effects(arrived)
		return
	var/mob/living/walker = arrived
	walker.next_move_slowdown += GLOB.mud_mob_slowdown[mud_stage]
	if(ishuman(walker))
		mud_power_armor_effects(walker)

/turf/open/ground/grass/proc/mud_vehicle_effects(obj/vehicle/vehicle)
	if(!issealedvehicle(vehicle)) // bikes and the like just get slowed by the rider
		return
	COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, GLOB.mud_vehicle_slowdown[mud_stage])
	if(prob(GLOB.mud_vehicle_stuck_chance[mud_stage]))
		COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, rand(2 SECONDS, 4 SECONDS))
		vehicle.visible_message(span_warning("[vehicle] bogs down in the [name], churning it up!"))
		playsound(vehicle, 'sound/effects/squelch1.ogg', 60, TRUE)
		add_mud_wear(10)
		return
	// Modular mechs can lose their footing. Their own stability decides how likely.
	if(hascall(vehicle, "try_topple"))
		call(vehicle, "try_topple")(GLOB.mud_mech_topple_chance[mud_stage], "slips in the mud")

/turf/open/ground/grass/proc/mud_power_armor_effects(mob/living/carbon/human/walker)
	if(!hascall(walker, "get_power_frame") || walker.lying_angle)
		return
	var/datum/frame = call(walker, "get_power_frame")()
	if(!frame)
		return
	var/weight_factor = hascall(frame, "trip_multiplier") ? call(frame, "trip_multiplier")() : 1
	if(prob(GLOB.mud_power_armor_fall_chance[mud_stage] * weight_factor))
		walker.Knockdown(2 SECONDS)
		if(walker.IsKnockdown())
			walker.visible_message(span_danger("[walker]'s armor loses its footing in the [name] and goes down with a splat!"), span_userdanger("Your armored feet slide out from under you in the mud!"))
			playsound(walker, 'sound/effects/squelch2.ogg', 60, TRUE)
		return
	if(prob(GLOB.mud_power_armor_stuck_chance[mud_stage]))
		walker.Immobilize(rand(1.5 SECONDS, 3 SECONDS))
		walker.visible_message(span_warning("[walker]'s armored legs sink into the [name] and stick fast!"), span_warning("Your heavy armor sinks into the mud and you're stuck for a moment!"))
		playsound(walker, 'sound/effects/squelch1.ogg', 60, TRUE)

/// Grass mapped in already worn or muddy.
/turf/open/ground/grass/worn
	starting_mud_stage = MUD_WORN

/turf/open/ground/grass/grass_and_mud
	starting_mud_stage = MUD_GRASS_AND_MUD

/turf/open/ground/grass/grassy_mud
	starting_mud_stage = MUD_GRASSY_MUD

/turf/open/ground/grass/deep_mud
	starting_mud_stage = MUD_DEEP

#undef MUD_GRASSLAND
#undef MUD_WORN
#undef MUD_GRASS_AND_MUD
#undef MUD_GRASSY_MUD
#undef MUD_DEEP
#undef MUD_MAX_WEAR
