// The cult is part of the hivemind: cultists hear what the hive says to each other, and can answer.
// They use the same key as xenomorphs, :a or .a

/datum/saymode/xeno/handle_message(mob/living/user, message, datum/language/language)
	if(ishuman(user) && HAS_TRAIT(user, TRAIT_CULTIST))
		var/mob/living/carbon/human/cultist = user
		cultist.cult_hivemind_talk(message)
		return FALSE
	return ..()

/mob/living/carbon/xenomorph/hivemind_talk(message)
	. = ..()
	if(. && get_xeno_hivenumber() == XENO_HIVE_NORMAL)
		send_to_cultists("[hivemind_start()][span_message(" hisses, <b>'[render_hivemind_message(message)]'</b>")][hivemind_end()]")

/// Shows a finished hivemind message to every cultist who's awake to hear it.
/proc/send_to_cultists(rendered)
	for(var/mob/living/carbon/human/cultist AS in GLOB.alive_human_list)
		if(cultist.stat == CONSCIOUS && HAS_TRAIT(cultist, TRAIT_CULTIST))
			cultist.show_message(rendered, 2)

/// Speaks to the normal hive and the rest of the cult through the hivemind.
/mob/living/carbon/human/proc/cult_hivemind_talk(message)
	if(!message || stat != CONSCIOUS)
		return
	var/datum/hive_status/hive = GLOB.hive_datums[XENO_HIVE_NORMAL]
	if(!hive)
		return
	// It goes quiet after the ruler dies, for them like for the xenomorphs.
	var/conduit_timer = hive.get_hivemind_conduit_death_timer()
	if(!hive.living_xeno_ruler && conduit_timer && timeleft(conduit_timer) > hive.get_total_hivemind_conduit_time() * 0.5)
		to_chat(src, span_warning("The ruler is dead. The hivemind is weakened. Despair!"))
		return

	if(!hive.can_speak_hivemind())
		to_chat(src, span_warning("Our thoughts reach nobody. The hivemind needs a ruler or a hive core."))
		return

	log_talk(message, LOG_HIVEMIND)
	var/rendered = "<span class='hivemind'>Hivemind, <b>[span_name("[job?.title || "Cultist"] [real_name]")]</b>[span_message(" whispers, <b>'[message]'</b>")]</span>"

	for(var/mob/dead/observer/ghost AS in GLOB.observer_list)
		if(ghost?.client?.prefs && (ghost.client.prefs.toggles_chat & CHAT_GHOSTHIVEMIND))
			ghost.show_message("[FOLLOW_LINK(ghost, src)] [rendered]", 2)
	for(var/mob/living/carbon/xenomorph/sister AS in hive.get_all_xenos())
		sister.show_message(rendered, 2)
	send_to_cultists(rendered)
	return TRUE
