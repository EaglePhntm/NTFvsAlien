///How long one round of CPR takes.
#define CPR_DURATION (4 SECONDS)
///How often CPR can help the same corpse, no matter how many people are working on it.
#define CPR_CORPSE_COOLDOWN (7 SECONDS)
///How many dead ticks a round of CPR takes off a corpse.
#define CPR_DEAD_TICKS_RESTORED 5
///Percent chance for each round of CPR to restart the heart of a fresh corpse.
#define CPR_REVIVE_CHANCE 5
///A corpse is fresh until this much of the time before DNR has passed. Same as the first stage of the medical HUD's dead icon.
#define CPR_FRESH_CORPSE_FRACTION 0.4
///How far above the death threshold CPR brings someone back. Still deep in crit.
#define CPR_REVIVE_HEALTH_MARGIN 25
///How far past the death threshold a corpse's wounds can be, not counting oxygen loss, for CPR to still work.
#define CPR_REVIVE_MAX_OVERKILL 30

///Whether user can give us CPR right now. Tells them why not.
/mob/living/carbon/human/proc/can_receive_cpr(mob/living/carbon/human/user)
	if(HAS_TRAIT(src, TRAIT_UNDEFIBBABLE))
		to_chat(user, span_boldnotice("Can't help this one. Body has gone cold."))
		return FALSE

	if(species?.species_flags & ROBOTIC_LIMBS)
		to_chat(user, span_boldnotice("You can't help this one, [p_they()] [p_have()] no lungs!"))
		return FALSE

	if((head && (head.inventory_flags & COVERMOUTH)) || (wear_mask && (wear_mask.inventory_flags & COVERMOUTH)))
		to_chat(user, span_boldnotice("Remove [p_their()] mask!"))
		return FALSE

	if((user.head && (user.head.inventory_flags & COVERMOUTH)) || (user.wear_mask && (user.wear_mask.inventory_flags & COVERMOUTH)))
		to_chat(user, span_boldnotice("Remove your mask!"))
		return FALSE

	return TRUE

///Gives us CPR over and over, until user moves away or changes intent, or we no longer need it.
/mob/living/carbon/human/proc/receive_cpr(mob/living/carbon/human/user)
	if(user.do_actions)
		return

	user.visible_message(span_danger("[user] starts performing CPR on [src]!"),
		span_notice("You start performing CPR on [src]. You will keep going until you move away or change intent."), null, 4)
	if(stat == DEAD && is_fresh_corpse() && !can_cpr_revive())
		to_chat(user, span_warning("[p_their(TRUE)] injuries are too severe for CPR alone to bring [p_them()] back, but it will buy [p_them()] time."))

	while(TRUE)
		//Corpses can only be helped so often, so pace ourselves to that instead of wasting every other round.
		var/duration = CPR_DURATION
		if(stat == DEAD)
			duration = max(duration, S_TIMER_COOLDOWN_TIMELEFT(src, COOLDOWN_CPR) + 1)
		if(!do_after(user, duration, NONE, src, BUSY_ICON_FRIENDLY, BUSY_ICON_MEDICAL))
			return
		if(user.a_intent != INTENT_HELP || !can_receive_cpr(user))
			return
		if(stat != DEAD && health >= get_crit_threshold())
			to_chat(user, span_notice("[src] no longer needs CPR."))
			return
		perform_cpr_round(user)
		stoplag(1) //do_after doesn't sleep if something makes it instant.
		if(QDELETED(src) || QDELETED(user))
			return

///The effects of one finished round of CPR.
/mob/living/carbon/human/proc/perform_cpr_round(mob/living/carbon/human/user)
	if(stat != DEAD)
		adjustOxyLoss(-min(getOxyLoss(), 5))
		updatehealth()
		visible_message(span_warning("[user] performs CPR on [src]!"),
			span_boldnotice("You feel a breath of fresh air enter your lungs. It feels good."),
			vision_distance = 3)
		return

	if(TIMER_COOLDOWN_RUNNING(src, COOLDOWN_CPR)) //Someone else got there first. We'll take turns.
		return
	S_TIMER_COOLDOWN_START(src, COOLDOWN_CPR, CPR_CORPSE_COOLDOWN)
	visible_message(span_warning("[user] performs CPR on [src]!"), vision_distance = 3)
	if(is_fresh_corpse() && prob(CPR_REVIVE_CHANCE) && cpr_revive(user))
		return
	dead_ticks = max(0, dead_ticks - CPR_DEAD_TICKS_RESTORED)
	to_chat(user, span_warning("The patient gains a little more time."))

///Whether we died recently enough for CPR to possibly restart our heart.
/mob/living/carbon/human/proc/is_fresh_corpse()
	return dead_ticks <= CPR_FRESH_CORPSE_FRACTION * GLOB.time_before_dnr

///Whether our body is intact enough for CPR to bring us back.
/mob/living/carbon/human/proc/can_cpr_revive()
	if(stat != DEAD || HAS_TRAIT(src, TRAIT_CRIT_IS_DEATH))
		return FALSE
	if(health + getOxyLoss() + CPR_REVIVE_MAX_OVERKILL <= get_death_threshold()) //check_defib() skips this for some species.
		return FALSE
	var/healable = getOxyLoss() + getBruteLoss() + getFireLoss() + getToxLoss()
	if(health + healable < get_death_threshold() + CPR_REVIVE_HEALTH_MARGIN)
		return FALSE
	return check_defib(CPR_REVIVE_MAX_OVERKILL) == DEFIB_POSSIBLE

///Brings us back to life in crit. Returns TRUE if it worked.
/mob/living/carbon/human/proc/cpr_revive(mob/living/carbon/human/user)
	updatehealth()
	if(!can_cpr_revive())
		return FALSE

	//Heal only as much as it takes to be alive: oxygen loss first, then the rest in proportion.
	var/to_heal = get_death_threshold() + CPR_REVIVE_HEALTH_MARGIN - health
	if(to_heal > 0)
		var/oxy_healed = min(getOxyLoss(), to_heal)
		adjustOxyLoss(-oxy_healed)
		to_heal -= oxy_healed
	if(to_heal > 0)
		var/brute = getBruteLoss()
		var/burn = getFireLoss()
		var/tox = getToxLoss()
		var/ratio = min(1, to_heal / (brute + burn + tox))
		adjustToxLoss(-tox * ratio)
		heal_overall_damage(brute * ratio, burn * ratio, TRUE)
	updatehealth()

	var/mob/dead/observer/ghost = get_ghost(TRUE)
	ghost?.reenter_corpse()
	to_chat(src, span_notice("<i><font size=4>Your heart stutters back to life under someone's hands, dragging you back to the mortal plane...</font></i>"))
	resuscitate()
	emote("gasp")
	apply_effect(10, EFFECT_EYE_BLUR)
	apply_effect(20 SECONDS, EFFECT_UNCONSCIOUS)
	visible_message(span_boldnotice("[src] gasps as [p_their()] heart starts beating again!"))
	to_chat(user, span_boldnotice("[src] has a pulse! [p_they(TRUE)] still need[p_s()] urgent treatment."))
	log_combat(user, src, "revived", addition = "with CPR")
	after_resuscitation(user)
	return TRUE

///Bookkeeping for when user brings us back to life, by defibrillator or CPR.
/mob/living/carbon/human/proc/after_resuscitation(mob/living/carbon/human/user)
	var/mob/dead/observer/ghost = get_ghost(TRUE) // just in case they re-entered their body
	if(ghost) // register a signal to bring them into their body on reconnect
		ghost.RegisterSignal(ghost, COMSIG_MOB_LOGIN, TYPE_PROC_REF(/mob/dead/observer, revived_while_away), override = TRUE)

	//Checks if the patient is wearing a camera. Then it turns it on if it's off.
	if(istype(wear_ear, /obj/item/radio/headset/mainship))
		var/obj/item/radio/headset/mainship/cam_headset = wear_ear
		if(cam_headset.camera && !(cam_headset.camera.camera_flags & CAMERA_TURNED_ON))
			cam_headset.camera.toggle_cam()
	if(user.client)
		var/datum/personal_statistics/personal_statistics = GLOB.personal_statistics_list[user.ckey]
		personal_statistics.revives++
		personal_statistics.mission_revives++
	GLOB.round_statistics.total_human_revives[faction]++
	SSblackbox.record_feedback("tally", "round_statistics", 1, "total_human_revives[faction]")

	if(CHECK_BITFIELD(status_flags, XENO_HOST))
		for(var/obj/item/alien_embryo/friend in src)
			START_PROCESSING(SSobj, friend)

	notify_ghosts("<b>[user]</b> has brought <b>[name]</b> back to life!", source = src, action = NOTIFY_ORBIT)

#undef CPR_DURATION
#undef CPR_CORPSE_COOLDOWN
#undef CPR_DEAD_TICKS_RESTORED
#undef CPR_REVIVE_CHANCE
#undef CPR_FRESH_CORPSE_FRACTION
#undef CPR_REVIVE_HEALTH_MARGIN
#undef CPR_REVIVE_MAX_OVERKILL
