/// How long a body's trail of places can get.
#define BODY_TRAIL_LENGTH 40
/// How far someone has to move inside one area before their trail gets another point.
#define BODY_TRAIL_DISTANCE 20
/// How many pieces of a body are kept track of.
#define BODY_PIECES_MAX 40
/// How many bodies are remembered. Ones that a player was in are never forgotten.
#define BODIES_MAX 1500
/// How many events a body remembers.
#define BODY_EVENTS_MAX 200
/// How many of the latest attackers a body remembers.
#define BODY_ATTACKERS_MAX 15

/// The body being blown apart or dusted right now, so the mess it leaves can be traced back to it.
GLOBAL_DATUM(gibbing_record, /datum/body_record)
/// When `gibbing_record` was set. It only counts during that same tick.
GLOBAL_VAR(gibbing_record_time)

/**
 * Remembers for the whole round which bodies people played, how those ended, and where the fighting was.
 * Only for the admin windows: nothing in the game itself may depend on it.
 */
SUBSYSTEM_DEF(round_history)
	name = "Round History"
	flags = SS_BACKGROUND
	runlevels = RUNLEVEL_LOBBY | RUNLEVEL_SETUP | RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	wait = 10 SECONDS
	/// Every /datum/body_record this round, oldest first.
	var/list/datum/body_record/bodies = list()
	/// Every /datum/fight this round, oldest first.
	var/list/datum/fight/fights = list()
	/// The fights that new attacks can still join.
	var/list/datum/fight/open_fights = list()
	/// Every explosion worth remembering, oldest first.
	var/list/datum/explosion_record/explosions = list()
	/// Attacks and deaths in each minute of the round: list(list(attacks, deaths), ...)
	var/list/minutes = list()

GENERAL_PROTECT_DATUM(/datum/controller/subsystem/round_history)

/datum/controller/subsystem/round_history/Initialize()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_LOGIN, PROC_REF(on_login))
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_LOGOUT, PROC_REF(on_logout))
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))
	return SS_INIT_SUCCESS

/datum/controller/subsystem/round_history/Recover()
	bodies = SSround_history.bodies
	fights = SSround_history.fights
	open_fights = SSround_history.open_fights
	attack_samples = SSround_history.attack_samples
	samples_trimmed = SSround_history.samples_trimmed
	explosions = SSround_history.explosions
	minutes = SSround_history.minutes

/datum/controller/subsystem/round_history/stat_entry(msg)
	msg = "Bodies:[length(bodies)] Fights:[length(fights)]"
	return ..()

/datum/controller/subsystem/round_history/fire(resumed)
	for(var/mob/player AS in GLOB.player_list)
		player.body_record?.note_place(player)
	for(var/datum/fight/fight AS in open_fights)
		if(fight.last_time + FIGHT_TIMEOUT < world.time)
			open_fights -= fight

/datum/controller/subsystem/round_history/proc/on_login(datum/source, mob/player)
	SIGNAL_HANDLER
	var/datum/player_details/details = GLOB.player_details[player.ckey]
	if(!details)
		return
	details.note_mob(player)
	if(isliving(player))
		player.get_body_record().player_joined(player, details)

/datum/controller/subsystem/round_history/proc/on_logout(datum/source, mob/player)
	SIGNAL_HANDLER
	player.body_record?.player_left(player)

/datum/controller/subsystem/round_history/proc/on_death(datum/source, mob/victim)
	SIGNAL_HANDLER
	if(!isliving(victim) || isbrain(victim) || (!victim.body_record && !iscarbon(victim)))
		return
	victim.get_body_record().note_death(victim)

/datum/controller/subsystem/round_history/proc/drop_oldest_unplayed_body()
	for(var/datum/body_record/record AS in bodies)
		if(!length(record.players))
			bodies -= record
			return

// *** Bodies *** //

/atom/movable
	/// Whose body this is, or was part of.
	var/datum/body_record/body_record

/mob/proc/get_body_record()
	RETURN_TYPE(/datum/body_record)
	if(!body_record)
		body_record = new(src)
	return body_record

/// One body: everyone who played it, what happened to it and where its pieces are. Outlives the mob.
/datum/body_record
	var/id
	var/name
	/// Such as "Squad Marine" or "Runner".
	var/role
	var/faction
	var/mob_type
	var/created
	/// The mob, while it exists.
	var/datum/weakref/body
	/// Who is in it now.
	var/current_ckey
	/// Last known controller, kept separately from the current occupant.
	var/last_ckey
	/// Full cryo and other deliberate removals are not deaths.
	var/removal_reason
	var/removed_at
	var/list/removal_place
	var/hypersleep = FALSE
	/// ckey = list("key", "first", "last", "disconnected" = TRUE if they left by disconnecting)
	var/list/players = list()
	/// What happened to it, oldest first. See add_event().
	var/list/events = list()
	/// Where it has been: list(list("time", "area", "x", "y", "z"), ...)
	var/list/trail = list()
	/// Who hit it last, newest last. See note_attacker().
	var/list/attackers = list()
	/// The mob's own logs. The same list, not a copy, so it's complete even after the mob is gone.
	var/list/logs
	/// Weakrefs to limbs, organs, gibs and so on.
	var/list/datum/weakref/pieces = list()
	var/died_at
	/// "Blown apart" or "Turned to ash".
	var/destroyed_how
	/// Where it died, as place_data() gives it.
	var/list/death_place

GENERAL_PROTECT_DATUM(/datum/body_record)

/datum/body_record/New(mob/owner)
	var/static/next_id = 1
	id = "body[next_id++]"
	created = world.time
	body = WEAKREF(owner)
	logs = owner.logging
	update_identity(owner)
	SSround_history.bodies += src
	if(length(SSround_history.bodies) > BODIES_MAX)
		SSround_history.drop_oldest_unplayed_body()
	RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(on_body_deleted))
	import_history(owner)

/datum/body_record/proc/update_identity(mob/owner)
	name = owner.real_name || owner.name
	role = describe_mob_role(owner)
	faction = owner.faction
	mob_type = owner.type

/datum/body_record/proc/add_event(kind, text, atom/where)
	events += list(list("time" = world.time, "kind" = kind, "text" = text) + place_data(where || body?.resolve()))
	if(length(events) > BODY_EVENTS_MAX) // Going in and out of a body over and over
		events.Cut(1, 2)

/// A mind can move before a client logs in, or while the player is offline.
/// Record the association without inventing a login time or a live occupant.
/datum/body_record/proc/remember_key(player_key)
	var/account = ckey(player_key)
	if(!account)
		return
	var/datum/player_details/details = GLOB.player_details[account]
	if(!players[account])
		players[account] = list("key" = details?.key || player_key)
		SSround_history.bodies |= src
	if(details)
		details.bodies |= src

/datum/body_record/proc/import_history(mob/source)
	for(var/player_key in source.ckey_history)
		remember_key(player_key)
	if(source.ckey)
		remember_key(source.ckey)

/// Prefer the current key. A history list is unique, so its last element is
/// not necessarily the last player when someone has returned to the same mob.
/mob/proc/panel_account(include_history)
	var/account = ckey(src.ckey)
	if(isliving(src) && (body_record || length(ckey_history) || account))
		var/datum/body_record/record = get_body_record()
		record.import_history(src)
		if(!account && include_history)
			account = record.current_ckey || record.last_ckey
			if(!account && length(record.players) == 1)
				account = record.players[1]
	return account && GLOB.player_details[account] ? account : null

/datum/body_record/proc/player_joined(mob/new_body, datum/player_details/details)
	var/ckey = details.ckey
	if(!ckey)
		return
	if(current_ckey && current_ckey != ckey)
		player_left(new_body)
	if(hypersleep)
		end_hypersleep(new_body)
	last_ckey = ckey
	details.last_controlled = src
	if(isbrain(new_body))
		add_event("move", "[details.key] is now in the severed [istype(new_body.loc, /obj/item/limb/head) ? "head" : "brain"]", new_body)
	else
		update_identity(new_body)
	var/list/player = players[ckey]
	if(!player || isnull(player["first"]))
		players[ckey] = player = list("key" = details.key || ckey, "first" = world.time)
		add_event("join", "[details.key] took control", new_body)
	else if(player["disconnected"])
		add_event("join", "[details.key] reconnected after [DisplayTimeText(world.time - player["last"], 1)]", new_body)
	else if(!isbrain(new_body) && current_ckey != ckey)
		add_event("join", "[details.key] came back", new_body)
	player["last"] = null
	player["disconnected"] = FALSE
	current_ckey = ckey
	// A previously unplayed mob can outlive eviction from the NPC history.
	SSround_history.bodies |= src
	details.bodies |= src
	note_place(new_body)

/datum/body_record/proc/player_left(mob/old_body)
	if(!current_ckey)
		return
	var/list/player = players[current_ckey]
	if(!player)
		return
	// Someone who only changed mobs is still in the directory.
	var/disconnected = !GLOB.directory[current_ckey]
	player["last"] = world.time
	player["disconnected"] = disconnected
	add_event("leave", "[player["key"]] [disconnected ? "disconnected" : "left the body"]", old_body)
	current_ckey = null

/datum/body_record/proc/note_place(mob/where)
	var/turf/here = get_turf(where)
	if(!here)
		return
	var/area_name = get_area_name(here, TRUE)
	if(length(trail))
		var/list/last = trail[length(trail)]
		if(last["area"] == area_name && last["z"] == here.z && max(abs(last["x"] - here.x), abs(last["y"] - here.y)) < BODY_TRAIL_DISTANCE)
			return
	trail += list(list("time" = world.time) + place_data(here))
	if(length(trail) > BODY_TRAIL_LENGTH)
		trail.Cut(1, 2)

/// Remembers a hit. Repeated hits by the same attacker with the same weapon are counted together.
/datum/body_record/proc/note_attacker(attacker, attacker_key, weapon, verb_text, own_side)
	if(length(attackers))
		var/list/last = attackers[length(attackers)]
		if(last["name"] == attacker && last["key"] == attacker_key && last["weapon"] == weapon && last["verb"] == verb_text)
			last["hits"]++
			last["time"] = world.time
			return
	attackers += list(list("name" = attacker, "key" = attacker_key, "weapon" = weapon, "verb" = verb_text, "own_side" = own_side, "hits" = 1, "time" = world.time))
	if(length(attackers) > BODY_ATTACKERS_MAX)
		attackers.Cut(1, 2)

/datum/body_record/proc/note_death(mob/living/victim)
	died_at = world.time
	death_place = place_data(victim)
	update_identity(victim) // Xenomorphs change names
	note_place(victim)
	var/cause = destroyed_how ? null : find_cause(victim)
	add_event("death", "Died[cause ? ". Likely cause: [cause]" : ""]", victim)
	SSround_history.note_fight_death(victim, destroyed_how)

/// The mob is about to be blown apart or dusted.
/datum/body_record/proc/note_destroyed(mob/victim, how)
	destroyed_how = how
	death_place = place_data(victim)
	update_identity(victim) // Xenomorphs change names
	var/cause = find_cause(victim)
	add_event("destroyed", "[how][cause ? ". Likely cause: [cause]" : ""]", victim)
	if(died_at)
		SSround_history.note_fight_death(victim, how)

/// The explosion or attacker that most likely did this, or null.
/datum/body_record/proc/find_cause(mob/victim)
	var/datum/explosion_record/blast = SSround_history.find_explosion(victim)
	if(blast)
		return blast.describe()
	if(!length(attackers))
		return
	var/list/last = attackers[length(attackers)]
	// Long enough to bleed out.
	if(last["time"] + 5 MINUTES < world.time)
		return
	return "[last["name"]][last["key"] ? " ([last["key"]])" : ""], [last["verb"]][last["weapon"] ? " with [last["weapon"]]" : ""]"

/datum/body_record/proc/add_piece(atom/movable/piece)
	piece.body_record = src
	if(length(pieces) >= BODY_PIECES_MAX)
		pieces.Cut(1, 2)
	pieces += WEAKREF(piece)

/datum/body_record/proc/start_hypersleep(mob/source)
	if(hypersleep || removal_reason)
		return
	update_identity(source)
	hypersleep = TRUE
	add_event("sleep", "Entered hypersleep", source)

/datum/body_record/proc/end_hypersleep(mob/source)
	if(!hypersleep || removal_reason)
		return
	hypersleep = FALSE
	add_event("wake", "Left hypersleep", source)

/datum/body_record/proc/note_removal(mob/source, reason)
	if(removal_reason)
		return
	import_history(source)
	update_identity(source)
	hypersleep = FALSE
	removal_reason = reason
	removed_at = world.time
	removal_place = place_data(source)
	note_place(source)
	add_event("gone", reason, source)

/datum/body_record/proc/on_body_deleted(mob/source)
	SIGNAL_HANDLER
	player_left(source)
	note_place(source)
	if(!destroyed_how && !removal_reason)
		add_event("gone", "Body removed", source)

/// Every way this body can still be found near `center`: the body, its pieces, and where it died.
/datum/body_record/proc/distance_from(turf/center)
	. = INFINITY
	for(var/datum/weakref/thing AS in pieces + body)
		var/turf/where = get_turf(thing?.resolve())
		if(where?.z == center.z)
			. = min(., max(get_dist(where, center), 0)) // -1 on the same turf
	if(removal_place && removal_place["z"] == center.z)
		. = min(., max(abs(removal_place["x"] - center.x), abs(removal_place["y"] - center.y)))
	if(death_place && death_place["z"] == center.z)
		. = min(., max(abs(death_place["x"] - center.x), abs(death_place["y"] - center.y)))

/// The coordinates and area of `where`, for the admin windows.
/proc/place_data(atom/where)
	var/turf/here = get_turf(where)
	if(!here)
		return list()
	return list("area" = get_area_name(here, TRUE), "x" = here.x, "y" = here.y, "z" = here.z)

/// What someone is, in a few words: their job, caste, or "Ghost".
/proc/describe_mob_role(mob/who)
	if(isnewplayer(who))
		return "In lobby"
	if(isobserver(who))
		return "Ghost"
	if(isxeno(who))
		var/mob/living/carbon/xenomorph/xeno = who
		return xeno.xeno_caste?.caste_name || "Xenomorph"
	if(isAI(who))
		return "AI"
	if(ismonkey(who))
		return "Monkey"
	if(isliving(who))
		var/mob/living/living = who
		if(living.job)
			return living.job.title
	if(isbrain(who))
		return "Severed brain"
	if(ishuman(who))
		var/mob/living/carbon/human/human = who
		return human.species?.name || "Human"
	if(issilicon(who))
		return "Silicon"
	if(isanimal(who))
		return "Animal ([initial(who.name)])"
	return "[initial(who.name)]"

// *** What a body leaves behind *** //

/// Call right before a mob is destroyed. The mess made until `end_gibbing()` is traced back to it.
/mob/proc/begin_gibbing(how)
	if(!isliving(src))
		return
	var/datum/body_record/record = get_body_record()
	record.note_destroyed(src, how)
	GLOB.gibbing_record = record
	GLOB.gibbing_record_time = world.time

/proc/end_gibbing()
	GLOB.gibbing_record = null

/proc/claim_for_gibbing_record(atom/movable/mess)
	if(GLOB.gibbing_record && GLOB.gibbing_record_time == world.time)
		GLOB.gibbing_record.add_piece(mess)

/obj/effect/decal/cleanable/blood/gibs/Initialize(mapload)
	. = ..()
	claim_for_gibbing_record(src)

/obj/effect/decal/cleanable/ash/Initialize(mapload)
	. = ..()
	claim_for_gibbing_record(src)

/obj/effect/decal/remains/Initialize(mapload)
	. = ..()
	claim_for_gibbing_record(src)

/obj/item/limb/Initialize(mapload, mob/living/carbon/human/H)
	. = ..()
	if(istype(H))
		H.get_body_record().add_piece(src)

/obj/item/organ/removed(mob/living/target, mob/living/user)
	. = ..()
	if(ismob(target))
		target.get_body_record().add_piece(src)

/obj/item/organ/brain/replaced(mob/living/target)
	. = ..()
	if(body_record && target.body_record != body_record)
		body_record.add_event("move", "Brain put into [target.real_name]'s body", target)

// *** Players *** //

GENERAL_PROTECT_DATUM(/datum/player_details)

/datum/player_details
	var/ckey
	var/key
	var/ip
	var/cid
	/// When they first connected this round.
	var/first_connected
	var/last_connected
	/// Deciseconds connected before the latest session, excluding gaps between sessions.
	var/previous_connection_time = 0
	/// When they disconnected, or null while they're connected.
	var/disconnected_at
	var/times_connected = 0
	var/rank
	var/account_join_date
	var/player_join_date
	var/related_accounts_cid
	var/related_accounts_ip
	/// The mob they are in, or were in last.
	var/datum/weakref/last_mob
	var/last_name
	var/last_role
	var/last_faction
	/// Where they were when they disconnected, as place_data() gives it.
	var/list/last_place
	/// Re-entering an older body makes it the most recent one without adding another row.
	var/datum/body_record/last_controlled
	/// Every /datum/body_record they played this round.
	var/list/datum/body_record/bodies = list()

/datum/player_details/proc/note_connection(client/player)
	ckey = player.ckey
	key = player.key
	start_session()
	update_account(player)

/datum/player_details/proc/start_session()
	previous_connection_time = round_connection_time()
	if(isnull(first_connected))
		first_connected = world.time
	last_connected = world.time
	disconnected_at = null
	times_connected++

/datum/player_details/proc/round_connection_time()
	if(isnull(last_connected))
		return 0
	var/session_end = isnull(disconnected_at) ? world.time : disconnected_at
	return previous_connection_time + max(0, session_end - last_connected)

/datum/player_details/proc/update_account(client/player)
	ip = player.address
	cid = player.computer_id
	rank = player.holder?.rank?.name
	account_join_date = player.account_join_date
	player_join_date = player.player_join_date
	related_accounts_cid = player.related_accounts_cid
	related_accounts_ip = player.related_accounts_ip

/datum/player_details/proc/note_disconnection(client/player)
	if(GLOB.directory[ckey] && GLOB.directory[ckey] != player)
		return // They already reconnected.
	update_account(player)
	if(player.mob)
		note_mob(player.mob)
		last_place = place_data(player.mob)
	disconnected_at = world.time

/datum/player_details/proc/note_mob(mob/player)
	last_mob = WEAKREF(player)
	last_name = player.real_name || player.name
	last_role = describe_mob_role(player)
	last_faction = player.faction

/// The mob this player is in, or the one they left behind if it still exists.
/datum/player_details/proc/get_mob()
	RETURN_TYPE(/mob)
	var/client/player = GLOB.directory[ckey]
	return player?.mob || last_mob?.resolve()

#undef BODY_TRAIL_LENGTH
#undef BODY_TRAIL_DISTANCE
#undef BODY_PIECES_MAX
#undef BODY_EVENTS_MAX
#undef BODY_ATTACKERS_MAX
#undef BODIES_MAX
