/// How often tasks that watch people look at them.
#define TASK_CHECK_INTERVAL (5 SECONDS)
/// How close somebody has to be to a prisoner for them to be that faction's.
#define GUARD_DISTANCE 5

GLOBAL_DATUM_INIT(faction_tasks, /datum/faction_task_list, new)

/// The tasks of every faction in a round. Each one is something to do to another faction's players.
/datum/faction_task_list
	var/list/datum/faction_task/tasks = list()
	/// Whether the round has given out its own tasks. Admins can add more before or after that.
	var/assigned = FALSE
	/// Whether we watch people and tell newcomers
	var/started = FALSE

/// Gives each of these factions its tasks, and tells everybody.
/datum/faction_task_list/proc/assign(list/factions)
	if(assigned)
		return
	assigned = TRUE
	var/governing = get_governing_faction()
	var/list/outsiders = factions - governing - FACTION_XENO_NORMAL
	if(governing != FACTION_ICC)
		outsiders -= FACTION_ICC // The militia is on the government's side.
	// One enemy goes after the colony's files, and the government has to keep them.
	if(place_sensitive_files() && length(outsiders))
		var/thief = pick(outsiders)
		add_task(/datum/faction_task/steal_files, thief, governing)
		add_task(/datum/faction_task/guard_files, governing, thief)
	for(var/faction in factions)
		var/list/enemies = factions - faction
		if(faction == governing || faction == FACTION_ICC)
			enemies -= list(governing, FACTION_ICC)
			enemies -= FACTION_XENO_NORMAL
		else if(faction == FACTION_XENO_NORMAL || faction == FACTION_CULT)
			enemies -= list(FACTION_XENO_NORMAL, FACTION_CULT)
		else
			enemies -= FACTION_XENO_NORMAL
		if(!length(enemies))
			continue
		// The government is after the insurgents first, and they after it.
		var/enemy = pick(enemies)
		if((faction == governing || faction == FACTION_ICC) && (FACTION_CLF in enemies))
			enemy = FACTION_CLF
		else if(faction == FACTION_CLF && (governing in enemies))
			enemy = governing
		add_task(pick(suited_tasks(faction)), faction, enemy)
	start()
	for(var/mob/living/person in GLOB.player_list)
		tell(person)

/// Starts to watch people, and to tell newcomers what their faction is after.
/datum/faction_task_list/proc/start()
	if(started)
		return
	started = TRUE
	RegisterSignals(SSdcs, list(COMSIG_GLOB_PLAYER_LATE_SPAWNED, COMSIG_GLOB_PLAYER_ROUNDSTART_SPAWNED), PROC_REF(on_spawn), override = TRUE)
	addtimer(CALLBACK(src, PROC_REF(check_people)), TASK_CHECK_INTERVAL, TIMER_LOOP)

/// The kinds of task that fit a faction.
/datum/faction_task_list/proc/suited_tasks(faction)
	switch(faction)
		if(FACTION_XENO_NORMAL, FACTION_CULT, FACTION_VSD)
			return list(/datum/faction_task/take_prisoners)
		if(FACTION_SOM, FACTION_CLF)
			return list(/datum/faction_task/take_prisoners, /datum/faction_task/kill_enemies, /datum/faction_task/get_leader)
	return list(/datum/faction_task/take_prisoners, /datum/faction_task/get_leader)

/datum/faction_task_list/proc/add_task(task_type, faction, enemy, amount)
	var/datum/faction_task/task = new task_type(faction, enemy, amount)
	tasks += task
	log_game("[faction] has the task: [task.text]")
	return task

/datum/faction_task_list/proc/tasks_of(faction)
	. = list()
	for(var/datum/faction_task/task AS in tasks)
		if(task.faction == faction)
			. += task

/datum/faction_task_list/proc/on_spawn(datum/source, mob/living/newcomer)
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(tell), newcomer), 5 SECONDS) // Their mind is still on the way.

/// Tells somebody what their faction is after. Colonists live under the militia, but don't work for it.
/datum/faction_task_list/proc/tell(mob/living/person)
	if(QDELETED(person) || !person.mind)
		return
	var/mob/living/carbon/human/worker = person
	if(ishuman(worker) && worker.get_true_faction() == FACTION_ICC && !is_faction_fighter(worker))
		return
	var/list/lines = list()
	for(var/datum/faction_task/task AS in tasks_of(person.get_true_faction()))
		lines += "- [task.text]"
	if(!length(lines))
		return
	var/text = "<b>What [person.get_true_faction()] wants done here:</b><br>[lines.Join("<br>")]"
	person.mind.store_memory(text)
	to_chat(person, "<div class='boxed_message'>[text]<br>[span_notice(isxeno(person) ? "You can see how it is going in the Status tab." : "Your faction's objectives computer shows how it is going.")]</div>")

/datum/faction_task_list/proc/check_people()
	for(var/datum/faction_task/task AS in tasks)
		task.check_people()

/datum/faction_task_list/proc/report()
	if(!length(tasks))
		return null
	var/list/lines = list("<span class='header'>The factions' tasks were:</span>")
	for(var/datum/faction_task/task AS in tasks)
		lines += "<b>[task.faction]</b>: [task.text] ([task.count_text()]) [task.is_done() ? span_greentext("Success!") : span_redtext("Fail.")]"
	return "<div class='panel redborder'>[lines.Join("<br>")]</div>"

/datum/faction_task
	var/faction
	var/enemy
	/// What members are told.
	var/text
	/// A few words for the objectives computer.
	var/short_text
	var/progress = 0
	var/amount = 1

/datum/faction_task/New(new_faction, new_enemy, new_amount)
	faction = new_faction
	enemy = new_enemy
	if(new_amount)
		amount = new_amount
	prepare()

/datum/faction_task/proc/prepare()
	return

/datum/faction_task/proc/is_done()
	return progress >= amount

/datum/faction_task/proc/count_text()
	return "[progress] of [amount]"

/datum/faction_task/proc/status_text()
	return "[short_text] ([is_done() ? "done" : count_text()])"

/datum/faction_task/proc/check_people()
	return

/datum/faction_task/proc/add_progress()
	if(is_done())
		return
	progress++
	for(var/mob/living/person in GLOB.player_list)
		if(person.get_true_faction() == faction)
			to_chat(person, span_notice("<b>Task:</b> [status_text()]"))

/// Everybody of a faction who is worth doing something to.
/proc/get_faction_people(faction)
	. = list()
	for(var/mob/living/carbon/person AS in GLOB.alive_human_list + GLOB.alive_xeno_list)
		if(person.get_true_faction() == faction && person.mind && person.stat != DEAD && (!ishuman(person) || is_faction_fighter(person)))
			. += person

// ---- Prisoners ----

/datum/faction_task/take_prisoners
	amount = 2
	/// Minds of the people who have been prisoners.
	var/list/taken = list()

/datum/faction_task/take_prisoners/prepare()
	var/how = faction == FACTION_XENO_NORMAL ? "Get them into your nests" : "Cuff them, and keep an eye on them"
	text = "Take [amount] members of [enemy] prisoner, alive. [how]."
	short_text = "take prisoners from [GLOB.faction_to_acronym[enemy] || enemy]"

/datum/faction_task/take_prisoners/check_people()
	if(is_done())
		return
	for(var/mob/living/carbon/person AS in get_faction_people(enemy))
		if((person.mind in taken) || (!person.handcuffed && !istype(person.buckled, /obj/structure/bed/nest)))
			continue
		for(var/mob/living/carbon/guard in range(GUARD_DISTANCE, person))
			if(guard.get_true_faction() != faction || guard.stat != CONSCIOUS || guard.handcuffed || !guard.ckey)
				continue
			taken += person.mind
			add_progress()
			break

// ---- Kills ----

/datum/faction_task/kill_enemies
	amount = 3

/datum/faction_task/kill_enemies/prepare()
	text = "Kill [amount] members of [enemy]."
	short_text = "kill members of [GLOB.faction_to_acronym[enemy] || enemy]"
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))

/datum/faction_task/kill_enemies/proc/on_death(datum/source, mob/living/carbon/human/dead)
	SIGNAL_HANDLER
	if(!ishuman(dead) || !dead.mind || dead.get_true_faction() != enemy || !is_faction_fighter(dead))
		return
	var/mob/living/killer = dead.get_killer()
	if(killer?.get_true_faction() == faction)
		add_progress()

// ---- Somebody in charge ----

/datum/faction_task/get_leader
	/// Mind of the person they are after. Nobody, until there is somebody in charge.
	var/datum/mind/wanted
	var/wanted_name
	var/datum/weakref/body

/datum/faction_task/get_leader/prepare()
	text = "Kill or capture whoever leads [enemy] here. You'll hear a name once we know it."
	short_text = "kill or capture the leader of [GLOB.faction_to_acronym[enemy] || enemy]"
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))

/// Here because there may be no body left at the next look.
/datum/faction_task/get_leader/proc/on_death(datum/source, mob/living/dead)
	SIGNAL_HANDLER
	if(dead == body?.resolve())
		add_progress()

/// Whether they are in charge of anything.
/datum/faction_task/get_leader/proc/leads(mob/living/carbon/human/person)
	return ishuman(person) && ((person.job.job_flags & JOB_FLAG_ISCOMMAND) || istype(person.job, /datum/job/clf/leader) || istype(person.job, /datum/job/cult/leader) || istype(person.job, /datum/job/vsd_squad/leader) || istype(person.job, /datum/job/icc_squad/leader) || istype(person.job, /datum/job/som/squad/leader) || istype(person.job, /datum/job/terragov/squad/leader))

/datum/faction_task/get_leader/check_people()
	if(is_done())
		return
	var/mob/living/carbon/human/leader = body?.resolve()
	if(leader)
		if(leader.stat == DEAD || is_captive(leader))
			add_progress()
		return
	var/list/leaders = list()
	for(var/mob/living/carbon/human/person in get_faction_people(enemy))
		if(leads(person) && !is_captive(person))
			leaders += person
	if(!length(leaders))
		return
	leader = pick(leaders)
	wanted = leader.mind
	wanted_name = leader.real_name
	body = WEAKREF(leader)
	text = "Kill or capture [wanted_name], the [leader.job.title] of [enemy]."
	short_text = "kill or capture [wanted_name]"
	for(var/mob/living/person in GLOB.player_list)
		if(person.get_true_faction() == faction)
			to_chat(person, span_notice("<b>Task:</b> [text]"))

// ---- The colony's files ----

/datum/faction_task/steal_files/prepare()
	amount = max(1, length(GLOB.sensitive_files) - 1)
	var/list/places = list()
	for(var/obj/item/sensitive_file/file AS in GLOB.sensitive_files)
		places |= get_area_name(file, TRUE)
	text = "Steal [amount] of the colony's sensitive files, and still have them at the end. They are in locked safes in [english_list(places)]."
	short_text = "hold the colony's sensitive files"

/datum/faction_task/steal_files/is_done()
	return count_files(faction) >= amount

/datum/faction_task/steal_files/count_text()
	return "[count_files(faction)] of [amount]"

/datum/faction_task/guard_files/prepare()
	var/list/places = list()
	for(var/obj/item/sensitive_file/file AS in GLOB.sensitive_files)
		places |= get_area_name(file, TRUE)
	text = "Keep the colony's sensitive files from [enemy] and everybody else. They are in safes in [english_list(places)]. If one is taken, get it back, or burn it."
	short_text = "no sensitive files in enemy hands"

/datum/faction_task/guard_files/proc/lost_files()
	. = 0
	for(var/obj/item/sensitive_file/file AS in GLOB.sensitive_files)
		if(file.holder_faction && file.holder_faction != faction && file.holder_faction != FACTION_ICC && file.is_held_by(file.holder_faction))
			.++

/datum/faction_task/guard_files/is_done()
	return !lost_files()

/datum/faction_task/guard_files/count_text()
	return "[lost_files()] taken"

/datum/faction_task/guard_files/status_text()
	return "[short_text] ([count_text()])"

#undef TASK_CHECK_INTERVAL
#undef GUARD_DISTANCE
