/datum/hive_status
	var/req_jelly_progress_required = 74 // 370 seconds =  6.25 minutes per globule
	var/list/req_jelly_pods = list()
	var/health_multiplier = 1
	var/melee_multiplier = 1
	var/aura_multiplier = 1
	COOLDOWN_DECLARE(silo_shock_cooldown)
	var/queueable = FALSE

/datum/hive_status/post_add(mob/living/carbon/xenomorph/X)
	. = ..()
	X.faction = faction

/datum/hive_status/post_removal(mob/living/carbon/xenomorph/X)
	. = ..()
	X.faction = FACTION_XENO_FORSAKEN

/datum/hive_status/proc/set_health_multiplier(new_health_multiplier)
	health_multiplier = new_health_multiplier
	for(var/mob/living/carbon/xenomorph/xeno AS in GLOB.alive_xeno_list_hive[hivenumber])
		xeno.apply_health_stat_buff()

/datum/hive_status/proc/set_melee_multiplier(new_melee_multiplier)
	melee_multiplier = new_melee_multiplier
	for(var/mob/living/carbon/xenomorph/xeno AS in GLOB.alive_xeno_list_hive[hivenumber])
		xeno.apply_melee_stat_buff()

/datum/hive_status/proc/trigger_silo_shock(obj/structure/xeno/silo/last_silo)
	if(!COOLDOWN_FINISHED(src, silo_shock_cooldown))
		return
	COOLDOWN_START(src, silo_shock_cooldown, 4 MINUTES)
	for(var/mob/living/carbon/xenomorph/xeno AS in GLOB.alive_xeno_list_hive[hivenumber])
		xeno.Paralyze(50 SECONDS) // 10 seconds after xeno stun resistance
		xeno.apply_status_effect(/datum/status_effect/shatter, 60 SECONDS)
		xeno.apply_status_effect(/datum/status_effect/nohealthregen, 40 SECONDS)
	xeno_message("Our last silo [last_silo] is besieged at [AREACOORD_NO_Z(last_silo)]! The shock of sustaining it brings us to our knees!", "xenoannounce", 7, TRUE, last_silo.loc, 'sound/voice/alien/help2.ogg',FALSE, null, /atom/movable/screen/arrow/silo_damaged_arrow)

/datum/hive_status/proc/can_user_banish_xenos(mob/user)
	if(!isxeno(user))
		return FALSE

	var/mob/living/carbon/xenomorph/xeno_user = user
	if(xeno_user.get_hive() != src || xeno_user.get_xeno_hivenumber() != hivenumber || xeno_user.stat == DEAD)
		return FALSE

	if(living_xeno_ruler == xeno_user && (isxenoqueen(xeno_user) || isxenoking(xeno_user) || isxenoshrike(xeno_user)))
		return TRUE
	return xeno_user in xeno_leader_list

/datum/hive_status/proc/can_banish_xeno_target(mob/user, mob/living/carbon/xenomorph/target)
	if(!can_user_banish_xenos(user) || !istype(target) || target == user || target.get_hive() != src \
		|| target.get_xeno_hivenumber() != hivenumber || target.stat == DEAD)
		return FALSE

	if(user != living_xeno_ruler && (isxenoqueen(target) || isxenoking(target) || isxenohivemind(target) || isxenoshrike(target)))
		return FALSE
	return TRUE

/datum/hive_status/proc/banish_xeno_to_forsaken(mob/user, mob/living/carbon/xenomorph/target)
	if(!can_banish_xeno_target(user, target))
		return FALSE

	var/choice = tgui_alert(user, "Banish [target] from the [name] hive?", "Banish Xenomorph", list("Banish", "Cancel"))
	if(choice != "Banish")
		return TRUE

	if(QDELETED(target) || !can_banish_xeno_target(user, target))
		return FALSE

	target.transfer_to_hive(XENO_HIVE_FORSAKEN)
	to_chat(user, span_xenonotice("We have banished [target] to the Forsaken hive."))
	to_chat(target, span_xenowarning("We have been banished from the [name] hive to the Forsaken hive. We--... <b><i>I</i></b> am overtaken with pain as my hivemind forsake me!"))
	target.ParalyzeNoChain(15 SECONDS)
	target.do_jitter_animation(50, 5 SECONDS)
	target.emote("needhelp")
	return TRUE

/mob/living/carbon/xenomorph/proc/sync_forsaken_hive_join_verb(new_hivenumber)
	var/verb_path = /mob/living/carbon/xenomorph/verb/join_another_hive
	if(new_hivenumber == XENO_HIVE_FORSAKEN)
		if(!(verb_path in verbs))
			add_verb(src, verb_path)
		return

	if(verb_path in verbs)
		remove_verb(src, verb_path)

/mob/living/carbon/xenomorph/verb/join_another_hive()
	set name = "Join Another Hive"
	set category = "IC"
	set desc = "Leave the Forsaken hive and join another hive."

	if(hivenumber != XENO_HIVE_FORSAKEN)
		remove_verb(src, /mob/living/carbon/xenomorph/verb/join_another_hive)
		return
	if(stat == DEAD)
		return

	var/list/excluded_hive_numbers = list(XENO_HIVE_NONE, XENO_HIVE_NORMAL, XENO_HIVE_CORRUPTED, XENO_HIVE_FORSAKEN, XENO_HIVE_FALLEN)
	var/list/hive_choices = list()
	for(var/target_hivenumber in GLOB.hive_datums)
		if(target_hivenumber in excluded_hive_numbers)
			continue
		var/datum/hive_status/target_hive = GLOB.hive_datums[target_hivenumber]
		if(target_hive)
			hive_choices += target_hive.name

	var/chosen_hive_name = tgui_input_list(src, "Choose a hive to join.", "Join Another Hive", hive_choices)
	if(!chosen_hive_name || hivenumber != XENO_HIVE_FORSAKEN || stat == DEAD)
		return

	var/datum/hive_status/chosen_hive
	for(var/target_hivenumber in GLOB.hive_datums)
		if(target_hivenumber in excluded_hive_numbers)
			continue
		var/datum/hive_status/target_hive = GLOB.hive_datums[target_hivenumber]
		if(target_hive?.name == chosen_hive_name)
			chosen_hive = target_hive
			break

	if(!chosen_hive || hivenumber != XENO_HIVE_FORSAKEN || hive != GLOB.hive_datums[XENO_HIVE_FORSAKEN])
		return

	transfer_to_hive(chosen_hive.hivenumber)
	to_chat(src, span_xenonotice("We have joined the [chosen_hive.name] hive."))

/datum/hive_status/normal
	queueable = TRUE

/datum/hive_status/corrupted
	health_multiplier = 0.8
	aura_multiplier = 0.95
	req_jelly_progress_required = 148 // 750 seconds = 12.5 minutes per globule
	queueable = TRUE

/datum/hive_status/corrupted/fallen
	queueable = FALSE

/mob/living/proc/transfer_to_hive(_hivenumber)
	hivenumber = _hivenumber
	faction = GLOB.hives_to_factions[_hivenumber] || faction //zombies are not a real hive, so they keep the faction they already have

/mob/living/carbon/xenomorph/finish_evolve(new_mob_type)
	. = ..()
	faction = get_hive()?.faction || faction // The old body is usually gone by now, hive and all.

/mob/living/carbon/xenomorph/New()
	. = ..()
	faction = get_hive().faction
