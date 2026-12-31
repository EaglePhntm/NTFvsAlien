/// How near a fight an attack has to be to count as part of it, in tiles.
#define FIGHT_REACH 12
/// How many different "who hit whom with what" lines a fight keeps.
#define FIGHT_LINES_MAX 400
/// How many fights are kept in total.
#define FIGHTS_MAX 500
/// How many moments a fight remembers.
#define FIGHT_MOMENTS_MAX 200
#define EXPLOSIONS_MAX 500
/// Keep the exact recent target positions bounded independently of the fight summaries.
#define COMBAT_SAMPLE_LIMIT 4096

/datum/controller/subsystem/round_history
	/// Oldest first. Each row is fight id, target x, target y, tick and area. Z belongs to the fight.
	var/list/attack_samples = list()
	var/samples_trimmed = FALSE

/**
 * A burst of attacks close together in place and time.
 * The attack logs hold every single hit. This is what they add up to.
 */
/datum/fight
	var/id
	var/first_time
	var/last_time
	var/z
	/// The corners of the ground it covered.
	var/x_min
	var/x_max
	var/y_min
	var/y_max
	/// Last actual target, or the death tile for a death without any attacks.
	var/list/last_target
	/// Area name = attacks there.
	var/list/areas = list()
	/// One entry per active round minute, retained with the fight when heat samples expire.
	var/list/minute_activity = list()
	var/attacks = 0
	var/own_side_attacks = 0
	var/deaths = 0
	/// Whether anyone in it was ever played.
	var/has_players = FALSE
	/// Unique id = /datum/fighter
	var/list/datum/fighter/fighters = list()
	/// Same attacker, victim, weapon and kind of attack: one line with a count.
	var/list/lines = list()
	/// The moments that matter, oldest first: who started it, downs, deaths and explosions.
	var/list/moments = list()

/datum/fighter
	var/id
	var/name
	var/ckey
	var/key
	var/role
	var/faction
	var/dealt = 0
	var/taken = 0
	var/health_first
	var/health_last
	/// "Died", "Blown apart" or null.
	var/fate
	/// The /datum/body_record id, if it has one.
	var/body_id

GENERAL_PROTECT_DATUM(/datum/fight)
GENERAL_PROTECT_DATUM(/datum/fighter)
GENERAL_PROTECT_DATUM(/datum/explosion_record)

/datum/fight/New(turf/where)
	var/static/next_id = 1
	id = next_id++
	first_time = world.time
	z = where.z
	x_min = x_max = where.x
	y_min = y_max = where.y
	SSround_history.fights += src
	SSround_history.open_fights += src
	if(length(SSround_history.fights) > FIGHTS_MAX)
		SSround_history.drop_smallest_fight()

/datum/fight/proc/distance_to(turf/where)
	if(where.z != z)
		return INFINITY
	return max(x_min - where.x, where.x - x_max, y_min - where.y, where.y - y_max, 0)

/datum/fight/proc/stretch_to(turf/where)
	x_min = min(x_min, where.x)
	x_max = max(x_max, where.x)
	y_min = min(y_min, where.y)
	y_max = max(y_max, where.y)
	last_time = world.time

/datum/fight/proc/get_fighter(atom/who)
	var/mob/who_mob = ismob(who) ? who : null
	var/fighter_id = who_mob ? who_mob.tag : "[REF(who)][who.name]"
	var/datum/fighter/fighter = fighters[fighter_id]
	if(!fighter)
		fighters[fighter_id] = fighter = new
		fighter.id = fighter_id
	if(!who_mob)
		fighter.name = who.name
		fighter.role = "Machine"
		return fighter
	fighter.name = who_mob.real_name || who_mob.name
	fighter.role = describe_mob_role(who_mob)
	fighter.faction = who_mob.faction
	fighter.body_id = who_mob.body_record?.id
	if(who_mob.key && !fighter.ckey)
		// An "@" marks a body whose admin is out of it as a ghost.
		fighter.key = replacetext(who_mob.key, "@", "")
		fighter.ckey = replacetext(who_mob.ckey, "@", "")
		has_players = TRUE
	return fighter

/datum/fight/proc/add_moment(kind, text, atom/where)
	moments += list(list("time" = world.time, "kind" = kind, "text" = text) + place_data(where))
	if(length(moments) > FIGHT_MOMENTS_MAX)
		moments.Cut(2, 3) // Not the first: that says who started it.

/// A bounding box can span walls and rooms that nobody fought in.
/datum/fight/proc/summary_place()
	if(last_target)
		return list("area" = last_target[5], "x" = last_target[2], "y" = last_target[3], "z" = z)
	if(!length(moments))
		return list()
	var/list/first = moments[1]
	return list("area" = first["area"], "x" = first["x"], "y" = first["y"], "z" = z)

/datum/controller/subsystem/round_history/proc/sample_attack(datum/fight/fight, turf/where)
	var/area_name = get_area_name(where, TRUE)
	fight.areas[area_name]++
	fight.last_target = list(fight.id, where.x, where.y, world.time, area_name)
	// Discard a batch at a time so a busy round doesn't shift the list on every hit.
	if(length(attack_samples) >= COMBAT_SAMPLE_LIMIT)
		attack_samples.Cut(1, 257)
		samples_trimmed = TRUE
	attack_samples += list(fight.last_target)

/// One explosion, so that gibbed bodies can be matched with what blew them up.
/datum/explosion_record
	var/time
	var/list/place
	/// How far it could hurt.
	var/reach
	/// Heavier than a grenade.
	var/heavy
	var/cause
	var/blame
	var/blame_key

/datum/explosion_record/proc/describe()
	return "explosion ([cause])[blame ? ", caused by [blame][blame_key ? " ([blame_key])" : ""]" : ""]"

/// The open fight nearest to `where`, if any is near enough.
/datum/controller/subsystem/round_history/proc/find_fight(turf/where)
	var/best_distance = FIGHT_REACH + 1
	for(var/datum/fight/fight AS in open_fights)
		if(fight.last_time + FIGHT_TIMEOUT < world.time)
			continue
		var/distance = fight.distance_to(where)
		// The first exact match wins ties. A closer fight cannot exist.
		if(!distance)
			return fight
		if(distance < best_distance)
			best_distance = distance
			. = fight

/datum/controller/subsystem/round_history/proc/drop_smallest_fight()
	var/datum/fight/smallest
	for(var/datum/fight/fight AS in fights - open_fights)
		if(!smallest || fight.has_players < smallest.has_players || (fight.has_players == smallest.has_players && fight.attacks < smallest.attacks))
			smallest = fight
	if(!smallest)
		smallest = fights[1]
		open_fights -= smallest
	fights -= smallest

/// Minute, attacks, deaths, friendly fire, last event x, y and area. See FightMinute in combat.ts.
/datum/fight/proc/record_minute(turf/where, area_name, death = FALSE, friendly = FALSE, minute = null)
	if(isnull(minute))
		if(!SSticker.HasRoundStarted())
			return
		minute = round((world.time - SSticker.round_start_time) / (1 MINUTES))
		if(minute < 0)
			return
	var/list/bucket
	if(length(minute_activity))
		bucket = minute_activity[length(minute_activity)]
	if(!bucket || bucket[1] != minute)
		bucket = list(minute, 0, 0, 0, where.x, where.y, area_name)
		minute_activity += list(bucket)
	else
		bucket[5] = where.x
		bucket[6] = where.y
		bucket[7] = area_name
	if(death)
		bucket[3]++
	else
		bucket[2]++
		if(friendly)
			bucket[4]++

/// Called for everything log_combat() logs. Keeps only one living thing or vehicle attacking another.
/datum/controller/subsystem/round_history/proc/record_attack(atom/attacker, atom/victim, what_done, atom/object, addition)
	if(attacker == victim || !istype(attacker) || (!isliving(victim) && !isvehicle(victim)) || !is_attack(what_done))
		return
	if(isliving(victim) && !isbrain(victim))
		var/mob/living/living_victim = victim
		if(living_victim.stat == DEAD)
			return
	var/turf/where = get_turf(victim)
	if(!where)
		return

	var/weapon
	if(istype(object, /atom/movable/projectile))
		var/atom/movable/projectile/shot = object
		weapon = shot.shot_from ? shot.shot_from.name : shot.name
	else if(isatom(object))
		weapon = object.name
	var/missed = findtext("[istext(object) ? object : ""][addition]", "missed") || findtext(addition, "FAILED") || findtext(what_done, "missed")

	var/datum/fight/fight = find_fight(where)
	if(!fight)
		fight = new(where)
		fight.add_moment("start", "[attacker.name] [what_done] [victim.name][weapon ? " with [weapon]" : ""] first", where)
	fight.stretch_to(where)
	sample_attack(fight, where)
	fight.attacks++

	var/datum/fighter/attacking = fight.get_fighter(attacker)
	var/datum/fighter/attacked = fight.get_fighter(victim)
	var/own_side = isliving(attacker) && isliving(victim) && attacking.faction && attacking.faction == attacked.faction
	fight.record_minute(where, fight.last_target[5], friendly = own_side)
	if(own_side)
		fight.own_side_attacks++
	if(!missed)
		attacking.dealt++
		attacked.taken++
	if(isliving(victim))
		var/mob/living/living_victim = victim
		if(isnull(attacked.health_first))
			attacked.health_first = living_victim.health
		attacked.health_last = living_victim.health
		if(!missed)
			living_victim.body_record?.note_attacker(attacking.name, attacking.key, weapon, what_done, own_side)

	var/line_id = "[attacking.id]|[attacked.id]|[weapon]|[what_done]"
	var/list/line = fight.lines[line_id]
	if(!line)
		if(length(fight.lines) >= FIGHT_LINES_MAX)
			return
		fight.lines[line_id] = line = list("from" = attacking.id, "to" = attacked.id, "weapon" = weapon, "verb" = what_done, "hits" = 0, "misses" = 0, "own_side" = own_side, "first" = world.time)
	line["last"] = world.time
	line[missed ? "misses" : "hits"]++

/// log_combat() also logs handing over items, first aid, building and so on.
/datum/controller/subsystem/round_history/proc/is_attack(what_done)
	var/static/list/harmless = list(
		"linked" = TRUE, "deployed" = TRUE, "deconstructed" = TRUE, "claimed" = TRUE, "corrupted" = TRUE, "decorrupted" = TRUE,
		"stopped drilling" = TRUE, "revived" = TRUE, "psychically cured" = TRUE, "unbuckled" = TRUE, "buckled" = TRUE,
		"begun to buckle" = TRUE, "cryoed" = TRUE, "begun to cryo" = TRUE, "fullcryoed" = TRUE, "attempted to fullcryo" = TRUE,
		"grabbed" = TRUE, "pulled from" = TRUE, "fed" = TRUE, "injected" = TRUE, "wrapped" = TRUE, "implanted" = TRUE, "used" = TRUE,
		"released" = TRUE, "activated" = TRUE, "thrown" = TRUE, "threw" = TRUE, "obtained a hive target reward from" = TRUE,
		"placed" = TRUE, "removed a cell from" = TRUE, "added a cell to" = TRUE, "turned on" = TRUE, "turned off" = TRUE,
	)
	if(!istext(what_done) || harmless[what_done])
		return FALSE
	return !findtext(what_done, "removed ", 1, 9) && !findtext(what_done, "attempted to remove", 1, 20)

/datum/controller/subsystem/round_history/proc/note_fight_death(mob/living/victim, how)
	var/turf/where = get_turf(victim)
	if(!where)
		return
	var/datum/fight/fight = find_fight(where)
	if(!fight)
		if(!victim.body_record?.current_ckey)
			return // Only players' deaths are worth a fight of their own.
		fight = new(where)
	var/datum/fighter/fighter = fight.get_fighter(victim)
	if(!fighter.fate)
		fight.deaths++
		var/area_name = get_area_name(where, TRUE)
		fight.areas[area_name] += 0
		fight.record_minute(where, area_name, death = TRUE)
	fighter.fate = how || "Died"
	fighter.health_last = victim.health
	fight.stretch_to(where)
	var/cause = victim.body_record?.find_cause(victim)
	fight.add_moment("death", "[fighter.name] [how ? "was [LOWER_TEXT(how)]" : "died"][cause ? ". Likely cause: [cause]" : ""]", where)

/datum/controller/subsystem/round_history/proc/record_explosion(turf/where, devastation_range, heavy_range, light_range, weak_range, flame_range, atom/cause, mob/blame)
	var/reach = max(devastation_range, heavy_range, light_range, weak_range, flame_range)
	if(!where || reach <= 0)
		return
	var/datum/explosion_record/blast = new
	blast.time = world.time
	blast.place = place_data(where)
	blast.reach = reach
	blast.heavy = devastation_range > 0 || heavy_range > 1
	blast.cause = isatom(cause) ? cause.name : "[cause || "unknown"]"
	if(ismob(blame))
		blast.blame = blame.real_name || blame.name
		blast.blame_key = blame.key
	explosions += blast
	if(length(explosions) > EXPLOSIONS_MAX)
		explosions.Cut(1, 2)
	var/datum/fight/fight = find_fight(where)
	if(fight)
		fight.last_time = world.time
		fight.add_moment("explosion", capitalize(blast.describe()), where)

/// The explosion that most likely just hit `victim`. Explosions reach their victims a moment later.
/datum/controller/subsystem/round_history/proc/find_explosion(mob/victim)
	var/turf/where = get_turf(victim)
	if(!where)
		return
	var/best_distance = INFINITY
	for(var/i in length(explosions) to 1 step -1)
		var/datum/explosion_record/blast = explosions[i]
		if(blast.time + 5 SECONDS < world.time)
			return
		if(blast.place["z"] != where.z)
			continue
		var/distance = max(abs(blast.place["x"] - where.x), abs(blast.place["y"] - where.y))
		if(distance <= blast.reach && distance < best_distance)
			best_distance = distance
			. = blast

#undef FIGHT_REACH
#undef FIGHT_LINES_MAX
#undef FIGHTS_MAX
#undef FIGHT_MOMENTS_MAX
#undef EXPLOSIONS_MAX
#undef COMBAT_SAMPLE_LIMIT
