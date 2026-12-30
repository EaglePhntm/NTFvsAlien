/datum/sex_controller
	/// The user and the owner of the controller
	var/mob/living/user
	/// Target of our actions, can be ourself
	var/mob/living/target
	/// Whether the user desires to stop his current action
	var/desire_stop = FALSE
	/// What is the current performed action
	var/current_action = null
	/// Enum of desired speed
	var/speed = SEX_SPEED_MID
	/// Enum of desired force
	var/force = SEX_FORCE_MID
	/// Enum drain style
	var/drain_style = SEX_DRAIN_STYLE_HEAL_TARGET
	/// Enum of manual arousal state
	var/manual_arousal = SEX_MANUAL_AROUSAL_DEFAULT
	/// Our arousal
	var/arousal = 0
	/// Whether we want to screw until finished, or non stop
	var/do_until_finished = TRUE
	/// Whether actions blocked by missing anatomy should be shown as disabled in the TGUI list.
	var/show_unavailable_part_actions = FALSE
	/// Last proximity state sent to open Mob Interaction UIs.
	var/last_ui_target_adjacent
	var/last_arousal_increase_time = 0
	var/last_ejaculation_time = 0
	var/last_moan = 0
	var/last_pain = 0
	var/msg_signature = ""
	var/last_msg_signature = 0

/datum/sex_controller/New(mob/living/owner)
	user = owner

/datum/sex_controller/Destroy()
	user = null
	set_target(null)
	. = ..()

/datum/sex_controller/proc/on_target_destroy()
	target = null


/proc/do_thrust_animate(atom/movable/user, atom/movable/target, pixels = 4, time = 2.7)
	var/oldx = user.pixel_x
	var/oldy = user.pixel_y
	var/target_x = oldx
	var/target_y = oldy
	var/dir = get_dir(user, target)
	if(user.loc == target.loc)
		dir = user.dir
	switch(dir)
		if(NORTH)
			target_y += pixels
		if(SOUTH)
			target_y -= pixels
		if(WEST)
			target_x -= pixels
		if(EAST)
			target_x += pixels

	animate(user, pixel_x = target_x, pixel_y = target_y, time = time)
	animate(pixel_x = oldx, pixel_y = oldy, time = time)

/datum/sex_controller/proc/do_message_signature(sigkey, show_balloon = TRUE)
	var/properkey = "[speed][force][sigkey]"
	if(show_balloon && prob(10))
		user.balloon_alert_to_viewers(pick("*plap*","*plop*","*slap*","*pap*","*slick*",))
	if(properkey == msg_signature && last_msg_signature + 20 SECONDS >= world.time)
		return FALSE
	msg_signature = properkey
	last_msg_signature = world.time
	return TRUE

/datum/sex_controller/proc/finished_check()
	if(arousal > 100 && !iscarbon(user))
		return TRUE
	if(!do_until_finished)
		return FALSE
	if(!just_ejaculated())
		return FALSE
	return TRUE

/datum/sex_controller/proc/adjust_speed(amt)
	speed = clamp(speed + amt, SEX_SPEED_MIN, SEX_SPEED_MAX)

/datum/sex_controller/proc/adjust_force(amt)
	force = clamp(force + amt, SEX_FORCE_MIN, SEX_FORCE_MAX)

/datum/sex_controller/proc/adjust_drain_style(amt)
	drain_style = clamp(drain_style + amt, SEX_DRAIN_MIN, SEX_DRAIN_MAX)

/datum/sex_controller/proc/adjust_arousal_manual(amt)
	manual_arousal = clamp(manual_arousal + amt, SEX_MANUAL_AROUSAL_MIN, SEX_MANUAL_AROUSAL_MAX)
	update_arousal_appearance()

/atom/movable/screen/fullscreen/love
	icon = 'ntf_modular/icons/mob/screen_full.dmi'
	icon_state = "lovehud"

/atom/movable/screen/fullscreen/love/New(client/C)
	. = ..()
	animate(src, alpha = 255, time = 30)

/datum/sex_controller/proc/update_pink_screen()
	//doesnt work for some reason
	var/severity = 0
	switch(arousal)
		if(0)
			severity = 0
		if(1 to MAX_AROUSAL*0.1)
			severity = 1
		if(MAX_AROUSAL*0.1 to MAX_AROUSAL*0.2)
			severity = 2
		if(MAX_AROUSAL*0.2 to MAX_AROUSAL*0.3)
			severity = 3
		if(MAX_AROUSAL*0.3 to MAX_AROUSAL*0.4)
			severity = 4
		if(MAX_AROUSAL*0.4 to MAX_AROUSAL*0.5)
			severity = 5
		if(MAX_AROUSAL*0.5 to MAX_AROUSAL*0.6)
			severity = 6
		if(MAX_AROUSAL*0.6 to MAX_AROUSAL*0.7)
			severity = 7
		if(MAX_AROUSAL*0.7 to MAX_AROUSAL*0.8)
			severity = 8
		if(MAX_AROUSAL*0.8 to MAX_AROUSAL*0.9)
			severity = 9
		if(MAX_AROUSAL*0.9 to MAX_AROUSAL)
			severity = 10
	if(severity > 0)
		user.overlay_fullscreen("horny", /atom/movable/screen/fullscreen/love, severity)
	else
		user.clear_fullscreen("horny")

/datum/sex_controller/proc/start(mob/living/new_target)
	set_target(new_target)
	show_ui()

/datum/sex_controller/proc/cum_onto(mob/living/blame_mob)
	if(istype(blame_mob))
		log_combat(blame_mob, user, "caused an ejaculation from")
		SEND_SIGNAL(user, COMSIG_CAME_ONTO, blame_mob)
	else
		log_combat(user, target, "was made to ejaculate by")
		SEND_SIGNAL(user, COMSIG_CAME_ONTO_BY, target)
	playsound(target, 'modular_ntf_nsfw/sound/misc/mat/endout.ogg', 50, TRUE, 7, ignore_walls = FALSE)
	if(!isrobot(usr))
		if(usr.gender == MALE)
			new /obj/effect/decal/cleanable/blood/splatter/cum(usr.loc)
		else
			new /obj/effect/decal/cleanable/blood/splatter/girlcum(usr.loc)
	else
		new /obj/effect/decal/cleanable/blood/splatter/robotcum(usr.loc)
	handle_ejaculation_drain(blame_mob)
	after_ejaculation()

/datum/sex_controller/proc/handle_ejaculation_drain(mob/living/blame_mob)
	if(istype(blame_mob) && blame_mob.sexcon && blame_mob != user)
		var/blame_mob_sexskill = 0
		if(blame_mob.skills)
			blame_mob_sexskill = blame_mob.skills.sex
		switch(blame_mob.sexcon.drain_style)
			if(SEX_DRAIN_STYLE_HEAL_TARGET)
				if(ishuman(user))
					user.heal_overall_damage(rand(5, 10)+(10*blame_mob_sexskill), rand(5, 10)+(10*blame_mob_sexskill), TRUE, TRUE)
				else if(isxeno(user))
					var/mob/living/carbon/xenomorph/xeno_user = user
					var/heal_amount = rand(10, 20) + (10*blame_mob_sexskill) + (xeno_user.recovery_aura * xeno_user.maxHealth * 0.01)
					HEAL_XENO_DAMAGE(xeno_user, heal_amount, FALSE)
				if(!isxeno(blame_mob) || SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES)
					user.adjustCloneLoss(-(rand(5,10)+(5*blame_mob_sexskill)))
			if(SEX_DRAIN_STYLE_DRAIN_STAMINA)
				if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_STAMINA_DRAIN))
					to_chat(user, span_warning("You feel weak as [blame_mob] exhausts you through your orgasm."))
					log_combat(blame_mob, user, "drained stamina from", "an orgasm")
					blame_mob.heal_overall_damage(rand(10, 20)+ (10*blame_mob_sexskill), rand(10, 20)+(10*blame_mob_sexskill), TRUE, TRUE)
					to_chat(blame_mob, span_infoplain("You feel healthier as you drain [user]'s stamina through [user.p_their()] orgasm."))
					if(isxeno(user))
						var/mob/living/carbon/xenomorph/xeno_user = user
						xeno_user.use_stun_health(rand(80,160)+(100*blame_mob_sexskill))
					else
						user.adjustStaminaLoss(rand(40,80)+(60*blame_mob_sexskill))
			if(SEX_DRAIN_STYLE_DRAIN_BLOOD_FAST)
				if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_BLOOD_DRAIN))
					to_chat(user, span_userdanger("You feel weak and dizzy as [blame_mob] drains your life force through your orgasm!"))
					log_combat(blame_mob, user, "drained life from", "an orgasm")
					blame_mob.heal_overall_damage(rand(20, 40)+(20*blame_mob_sexskill), rand(20, 40)+(20*blame_mob_sexskill), TRUE, TRUE)
					blame_mob.adjustStaminaLoss(-rand(10,40))
					to_chat(blame_mob, span_infoplain("You feel healthier as you drain [user]'s life force through [user.p_their()] orgasm."))
					if(isxeno(user))
						user.adjustBruteLoss(115+(15*blame_mob_sexskill))
					else
						user.adjust_blood_volume(-(115+(15*blame_mob_sexskill)))
					blame_mob.adjust_blood_volume(20+blame_mob_sexskill)
			if(SEX_DRAIN_STYLE_DRAIN_BLOOD_SLOW)
				if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_BLOOD_DRAIN))
					to_chat(user, span_userdanger("You feel weak and dizzy as [blame_mob] drains your life force through your orgasm!"))
					log_combat(blame_mob, user, "drained life from", "an orgasm")
					blame_mob.heal_overall_damage(rand(20, 40)+(20*blame_mob_sexskill), rand(20, 40)+(20*blame_mob_sexskill), TRUE, TRUE)
					blame_mob.adjustStaminaLoss(-rand(10,40))
					to_chat(blame_mob, span_infoplain("You feel healthier as you drain [user]'s life force through [user.p_their()] orgasm."))
					if(isxeno(user))
						user.adjustBruteLoss(100-(30*blame_mob_sexskill))
					else
						user.adjust_blood_volume(-(100-(30*blame_mob_sexskill)))
					blame_mob.adjust_blood_volume(20)

/datum/sex_controller/proc/cum_into(oral = FALSE, mob/filled)
	if(istype(filled))
		log_combat(filled, user, "caused an ejaculation from")
		SEND_SIGNAL(user, COMSIG_CAME_INTO, filled)
	else
		log_combat(user, target, "was made to ejaculate by")
		SEND_SIGNAL(user, COMSIG_CAME_INTO_BY, target)
	if(!filled)
		filled = target
	if(oral)
		playsound(target, pick(list('modular_ntf_nsfw/sound/misc/mat/mouthend (1).ogg','modular_ntf_nsfw/sound/misc/mat/mouthend (2).ogg')), 100, FALSE, 7, ignore_walls = FALSE)
	else
		playsound(target, 'modular_ntf_nsfw/sound/misc/mat/endin.ogg', 50, TRUE, 7, ignore_walls = FALSE)
	if(user.sexcon.can_use_testicles())
		if(isxenohybrid(user))
			filled?.reagents?.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 10)
			filled?.reagents?.add_reagent(/datum/reagent/toxin/acid/xeno_cum, 3)
		else
			filled?.reagents?.add_reagent(/datum/reagent/consumable/nutriment/cum, 10)
	else
		filled?.reagents?.add_reagent(/datum/reagent/consumable/nutriment/cum/girl, 10)
	handle_ejaculation_drain(filled)
	if(!oral)
		after_intimate_climax()
	after_ejaculation()

/datum/sex_controller/proc/ejaculate(mob/blame_mob)
	if(istype(blame_mob))
		log_combat(blame_mob, user, "caused an ejaculation from")
	else
		log_combat(user, blame_mob, "was made to ejaculate by")
	user.visible_message(span_lovebold("[user] makes a mess!"))
	handle_ejaculation_drain(blame_mob)
	playsound(user, 'modular_ntf_nsfw/sound/misc/mat/endout.ogg', 50, TRUE, 7, ignore_walls = FALSE)
	if(!isrobot(user))
		if(user.gender == MALE)
			new /obj/effect/decal/cleanable/blood/splatter/cum(user.loc)
		else
			new /obj/effect/decal/cleanable/blood/splatter/girlcum(user.loc)
	else
		new /obj/effect/decal/cleanable/blood/splatter/robotcum(user.loc)
	after_ejaculation()

/datum/sex_controller/proc/ejaculate_container(obj/item/reagent_containers/C, mob/blame_mob)
	if(!istype(C, /obj/item/reagent_containers/glass) && !istype(C, /obj/item/reagent_containers/cup))
		return
	if(istype(blame_mob))
		log_combat(blame_mob, user, "caused an ejaculation into a container ([logdetails(C)]) from")
	else
		log_combat(user, blame_mob, "was made to ejaculate into a container ([logdetails(C)]) by")
	user.visible_message(span_lovebold("[user] spills into [C]!"))
	if(ishuman(user))
		C.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum, reagent_amount(blame_mob))
	else if(isxeno(user))
		C.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/strong, reagent_amount(blame_mob))
	handle_ejaculation_drain(blame_mob)
	playsound(user, 'modular_ntf_nsfw/sound/misc/mat/endout.ogg', 50, TRUE, 7, ignore_walls = FALSE)
	after_ejaculation()

/datum/sex_controller/proc/milk_container(obj/item/reagent_containers/C, mob/blame_mob)
	if(!istype(C, /obj/item/reagent_containers/glass) && !istype(C, /obj/item/reagent_containers/cup))
		return
	if(istype(blame_mob))
		log_combat(blame_mob, user, "milked into a container ([logdetails(C)])")
	else
		log_combat(user, blame_mob, "was milked into a container ([logdetails(C)]) by")
	user.visible_message(span_lovebold("[user] lactates into [C]!"))
	if(ishuman(user))
		C.reagents.add_reagent(/datum/reagent/consumable/milk/human, reagent_amount(blame_mob))
	else if(isxeno(user))
		C.reagents.add_reagent(/datum/reagent/consumable/milk/xeno, reagent_amount(blame_mob))
	handle_ejaculation_drain(blame_mob)
	playsound(user, 'modular_ntf_nsfw/sound/misc/mat/endout.ogg', 50, TRUE, 7, ignore_walls = FALSE)
	after_ejaculation()

/datum/sex_controller/proc/reagent_amount(mob/blame_mob)
	var/skill_bonus = 0
	var/production_bonus = 0
	if(ishuman(user))
		production_bonus = user.skills?.sex * 5
	else if(isxeno(user))
		var/mob/living/carbon/xenomorph/xeno_user = user
		production_bonus = xeno_user.get_tier_bonus() * 10
	if(ishuman(blame_mob))
		skill_bonus = blame_mob.skills?.sex * 5
	else if(isxeno(blame_mob))
		var/mob/living/carbon/xenomorph/xeno_blame = blame_mob
		skill_bonus = xeno_blame.get_tier_bonus() * 5
	return (rand(5, 10) + skill_bonus + production_bonus)

/datum/sex_controller/proc/after_ejaculation()
	set_arousal(40)
	var/aphrotoxin_amount =  user.reagents.get_reagent_amount(/datum/reagent/toxin/xeno_aphrotoxin)
	if(aphrotoxin_amount)
		user.reagents.remove_reagent(/datum/reagent/toxin/xeno_aphrotoxin, (aphrotoxin_amount * 0.4) + 10)
	user.emote("sexmoanhvy")
	playsound(user, 'modular_ntf_nsfw/sound/misc/mat/end.ogg', 100, FALSE, 7, ignore_walls = FALSE)
	last_ejaculation_time = world.time
	if(isxeno(user))
		GLOB.round_statistics.xeno_orgasms++
	if(ishuman(user))
		if(ismonkey(user))
			GLOB.round_statistics.monkey_orgasms++
		else
			GLOB.round_statistics.human_orgasms++

/datum/sex_controller/proc/after_intimate_climax()
	if(user == target)
		return

/datum/sex_controller/proc/just_ejaculated()
	return (last_ejaculation_time + 2 SECONDS >= world.time)


/datum/sex_controller/proc/set_arousal(amount)
	if(amount > arousal)
		last_arousal_increase_time = world.time
	arousal = clamp(amount, 0, MAX_AROUSAL)
	update_pink_screen()
	update_arousal_appearance()


/datum/sex_controller/proc/adjust_arousal(amount)
	set_arousal(arousal + amount)

/datum/sex_controller/proc/get_arousal_cock_state(has_storage = FALSE)
	switch(manual_arousal)
		if(SEX_MANUAL_AROUSAL_UNAROUSED)
			return has_storage ? COCK_STATE_STORED : COCK_STATE_FLACCID
		if(SEX_MANUAL_AROUSAL_PARTIAL)
			return COCK_STATE_FLACCID
		if(SEX_MANUAL_AROUSAL_FULL)
			return COCK_STATE_ERECT
	if(arousal >= 151)
		return COCK_STATE_ERECT
	if(has_storage && arousal >= 51)
		return COCK_STATE_FLACCID
	return has_storage ? COCK_STATE_STORED : COCK_STATE_FLACCID

/datum/sex_controller/proc/update_arousal_appearance()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human = user
	if(!human.sexcon_has_penis())
		return
	var/new_cock_state = get_arousal_cock_state(!!human.cock_storage)
	if((new_cock_state in list(COCK_STATE_STORED, COCK_STATE_PARTIAL)) && !human.cock_storage)
		new_cock_state = COCK_STATE_FLACCID
	if(human.cock_state == new_cock_state)
		return
	human.cock_state = new_cock_state
	human.update_genitals(FALSE)

/datum/sex_controller/proc/perform_deepthroat_oxyloss(mob/living/action_target, oxyloss_amt)
	if(action_target.mind && !(action_target.client?.prefs.sex_pref_flags & SEXPREF_CHOKING))
		return FALSE
	var/oxyloss_multiplier = 0
	switch(force)
		if(SEX_FORCE_LOW)
			oxyloss_multiplier = 0
		if(SEX_FORCE_MID)
			oxyloss_multiplier = 0
		if(SEX_FORCE_HIGH)
			oxyloss_multiplier = 1.0
		if(SEX_FORCE_EXTREME)
			oxyloss_multiplier = 2.0
	oxyloss_amt *= oxyloss_multiplier
	if(oxyloss_amt <= 0)
		return FALSE
	if(isxeno(action_target))
		var/mob/living/carbon/xenomorph/xeno_target = action_target
		if(xeno_target.stun_health_damage == xeno_target.health)
			xeno_target.adjustBruteLoss(oxyloss_amt*2)
		else
			xeno_target.use_stun_health(oxyloss_amt*2)
		if(xeno_target.stun_health_damage > xeno_target.health * 0.66)
			action_target.emote(pick(list("gag", "choke", "choke")))
	else
		action_target.adjustOxyLoss(oxyloss_amt)
		// Indicate someone is choking through sex
		if(action_target.getOxyLoss() >= 50 && prob(33))
			action_target.emote(pick(list("gag", "choke", "choke")))
	//To show that they are choking
	var/choke_message = pick("gasps for air!", "chokes!")
	if(prob(33) && oxyloss_amt >= 1)
		action_target.visible_message(span_warning("[action_target] [choke_message]"))
		action_target.emote("gasp")
	return TRUE

/datum/sex_controller/proc/perform_sex_action(mob/living/action_target, arousal_amt, pain_amt, giving)
	var/datum/sex_action/action = SEX_ACTION(current_action)
	var/healing_amount = (action?.can_heal(user, target, action_target)) ? rand(1, 3) : 0
	action_target.sexcon.receive_sex_action(arousal_amt, pain_amt, giving, force, speed, healing_amount, user)

/datum/sex_controller/proc/receive_sex_action(arousal_amt, pain_amt, giving, applied_force, applied_speed, healing_amount, mob/living/blame_mob)
	arousal_amt *= get_force_pleasure_multiplier(applied_force, giving)
	pain_amt *= get_force_pain_multiplier(applied_force)
	pain_amt *= get_speed_pain_multiplier(applied_speed)

	var/blame_mob_sexskill = 0
	if(blame_mob.skills)
		blame_mob_sexskill = blame_mob.skills.sex

	SEND_SIGNAL(user, COMSIG_RECEIVED_SEX, blame_mob)
	if(healing_amount)
		//go go gadget sex healing.. magic?
		if(blame_mob != user && istype(blame_mob) && blame_mob.sexcon)
			switch(blame_mob.sexcon.drain_style)
				if(SEX_DRAIN_STYLE_HEAL_TARGET)
					if(user.buckled || user.lying_angle) //gooder resting
						healing_amount *= 2
					if(ishuman(user))
						user.heal_overall_damage(healing_amount*(1+blame_mob_sexskill), healing_amount*(1+blame_mob_sexskill), TRUE, TRUE)
					if(isxeno(user))
						var/mob/living/carbon/xenomorph/xeno_user = user
						xeno_user.gain_stun_health(5*(1+blame_mob_sexskill), TRUE)
						var/heal_amount = (healing_amount*2)*(1+blame_mob_sexskill) + (xeno_user.recovery_aura * xeno_user.maxHealth * 0.01)
						HEAL_XENO_DAMAGE(xeno_user, heal_amount, FALSE)
				if(SEX_DRAIN_STYLE_DRAIN_STAMINA)
					if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_STAMINA_DRAIN))
						blame_mob.heal_overall_damage((healing_amount*0.5)+(3*blame_mob_sexskill), (healing_amount*0.3)+(3*blame_mob_sexskill), TRUE, TRUE)
						if(isxeno(user))
							var/mob/living/carbon/xenomorph/xeno_user = user
							xeno_user.use_stun_health(healing_amount*(2+blame_mob_sexskill))
						else
							user.adjustStaminaLoss(healing_amount*(1+blame_mob_sexskill))
				if(SEX_DRAIN_STYLE_DRAIN_BLOOD_FAST)
					if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_BLOOD_DRAIN))
						blame_mob.heal_overall_damage(healing_amount*(1+blame_mob_sexskill), healing_amount*(1+blame_mob_sexskill), TRUE, TRUE)
						if(isxeno(user))
							user.adjustBruteLoss(healing_amount/2)
						else
							user.adjust_blood_volume(-healing_amount/2)
				if(SEX_DRAIN_STYLE_DRAIN_BLOOD_SLOW)
					if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_BLOOD_DRAIN))
						blame_mob.heal_overall_damage(healing_amount*(1+blame_mob_sexskill), healing_amount*(1+blame_mob_sexskill), TRUE, TRUE)
						if(isxeno(user))
							user.adjustBruteLoss(healing_amount/2)
						else
							user.adjust_blood_volume(-healing_amount/2)

	adjust_arousal(arousal_amt+blame_mob_sexskill)
	if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_ROUGH_SEX))
		damage_from_pain(pain_amt)
	try_do_moan(arousal_amt, pain_amt, applied_force, giving)
	if((!(user.mind)) || (user.client?.prefs.sex_pref_flags & SEXPREF_ROUGH_SEX))
		try_do_pain_effect(pain_amt, giving)

/datum/sex_controller/proc/damage_from_pain(pain_amt)
	if(pain_amt < PAIN_MINIMUM_FOR_DAMAGE)
		return
	var/damage = (pain_amt / PAIN_DAMAGE_DIVISOR)
	user.adjustBruteLoss(damage, TRUE)

/datum/sex_controller/proc/try_do_moan(arousal_amt, pain_amt, applied_force, giving)
	if(arousal_amt < 1.5)
		return
	if(user.stat != CONSCIOUS)
		return
	if(last_moan + MOAN_COOLDOWN >= world.time)
		return
	if(prob(50))
		return
	var/chosen_emote
	switch(arousal_amt)
		if(0 to 5)
			chosen_emote = "sexmoanlight"
		if(5 to INFINITY)
			chosen_emote = "sexmoanhvy"

	if(pain_amt >= PAIN_MILD_EFFECT)
		if(giving)
			if(prob(30))
				chosen_emote = "groan"
		else
			if(prob(40))
				chosen_emote = "pain"
	if(pain_amt >= PAIN_MED_EFFECT)
		if(giving)
			if(prob(50))
				chosen_emote = "groan"
		else
			if(prob(60))
				// Because males have atrocious whimper noise
				if(user.gender == FEMALE && prob(50))
					chosen_emote = "whimper"
				else
					chosen_emote = "cry"

	last_moan = world.time
	user.emote(chosen_emote)

/datum/sex_controller/proc/try_do_pain_effect(pain_amt, giving)
	if(pain_amt < PAIN_MILD_EFFECT)
		return
	if(last_pain + PAIN_COOLDOWN >= world.time)
		return
	if(prob(50))
		return
	last_pain = world.time
	if(pain_amt >= PAIN_HIGH_EFFECT)
		var/pain_msg = pick(list("IT HURTS!!!", "IT NEEDS TO STOP!!!", "I CAN'T TAKE IT ANYMORE!!!"))
		to_chat(user, span_boldwarning(pain_msg))
		user.flash_pain()
		if(prob(70) && user.stat == CONSCIOUS)
			user.visible_message(span_warning("[user] shudders in pain!"))
	else if(pain_amt >= PAIN_MED_EFFECT)
		var/pain_msg = pick(list("It hurts!", "It pains me!"))
		to_chat(user, span_boldwarning(pain_msg))
		user.flash_pain()
		if(prob(40) && user.stat == CONSCIOUS)
			user.visible_message(span_warning("[user] shudders in pain!"))
	else
		var/pain_msg = pick(list("It hurts a little...", "It stings...", "I'm aching..."))
		to_chat(user, span_warning(pain_msg))

/datum/sex_controller/proc/check_active_ejaculation()
	if(arousal < ACTIVE_EJAC_THRESHOLD)
		return FALSE
	if(!can_ejaculate())
		return FALSE
	return TRUE

/datum/sex_controller/proc/can_ejaculate()
	return TRUE

/datum/sex_controller/proc/handle_passive_ejaculation(mob/blame_mob)
	if(arousal < PASSIVE_EJAC_THRESHOLD)
		return
	if(!can_ejaculate())
		return FALSE
	ejaculate(blame_mob)

/datum/sex_controller/proc/handle_container_ejaculation(mob/blame_mob)
	if(arousal < PASSIVE_EJAC_THRESHOLD)
		return
	if(!can_ejaculate())
		return FALSE
	ejaculate_container(user.get_active_held_item(), blame_mob)

/datum/sex_controller/proc/handle_container_milk(mob/blame_mob)
	if(arousal < PASSIVE_EJAC_THRESHOLD)
		return
	milk_container(user.get_active_held_item(), blame_mob)

/datum/sex_controller/proc/handle_cock_milking(mob/living/carbon/human/milker)
	if(arousal < ACTIVE_EJAC_THRESHOLD)
		return
	if(!can_ejaculate())
		return FALSE
	ejaculate_container(milker.get_active_held_item(), milker)

/datum/sex_controller/proc/handle_breast_milking(mob/living/carbon/human/milker)
	if(arousal < ACTIVE_EJAC_THRESHOLD)
		return
	milk_container(milker.get_active_held_item(), milker)

/datum/sex_controller/proc/can_use_penis()
	if(!user.client)
		return TRUE //return true for clientless shit anyway
	if(isxeno(user))
		var/mob/living/carbon/xenomorph/userxeno = user
		if(userxeno.client?.prefs?.xenogender >= 3)
			return TRUE
	if(ishuman(user))
		if(user.client?.prefs?.genitalia_cock)
			return TRUE
	return FALSE

/datum/sex_controller/proc/can_use_testicles()
	if(!user.client)
		return TRUE //return true for clientless shit anyway
	if(isxeno(user))
		var/mob/living/carbon/xenomorph/userxeno = user
		if(userxeno.client?.prefs?.xenogender >= 3)
			return TRUE
	if(ishuman(user))
		if(user.client?.prefs?.genitalia_testicles)
			return TRUE
	return FALSE

/datum/sex_controller/proc/can_use_vagina()
	if(!user.client)
		return TRUE //return true for clientless shit anyway
	if(ishuman(user))
		if(user.client?.prefs?.genitalia_vagina)
			return TRUE
	return FALSE

/datum/sex_controller/proc/can_use_tail()
	if(!user.client)
		return TRUE //return true for clientless shit anyway
	if(isxeno(user))
		return TRUE
	if(user.client?.prefs?.tail)
		return TRUE
	return FALSE

/datum/sex_controller/proc/can_use_breasts()
	if(!user.client)
		return TRUE //return true for clientless shit anyway
	if(isxeno(target))
		var/mob/living/carbon/xenomorph/userxeno = user
		if(userxeno.client?.prefs?.xenogender == 2 || userxeno.client?.prefs?.xenogender == 4)
			return TRUE
	if(ishuman(user))
		if(user.client?.prefs?.genitalia_boobs)
			return TRUE
	return FALSE

/datum/sex_controller/proc/considered_limp()
	if(arousal >= AROUSAL_HARD_ON_THRESHOLD)
		return FALSE
	return TRUE

/datum/sex_controller/proc/process_sexcon(dt)
	handle_arousal_unhorny(dt)
	handle_passive_ejaculation(user)
	update_proximity_ui()

/datum/sex_controller/proc/update_proximity_ui()
	if(!target)
		return
	var/target_adjacent = user.Adjacent(target)
	if(last_ui_target_adjacent == target_adjacent)
		return
	last_ui_target_adjacent = target_adjacent
	SStgui.update_uis(src)

/datum/sex_controller/proc/handle_arousal_unhorny(dt)
	if(!can_ejaculate())
		adjust_arousal(-dt * IMPOTENT_AROUSAL_LOSS_RATE)
	if(last_arousal_increase_time + AROUSAL_TIME_TO_UNHORNY >= world.time)
		return
	var/rate
	switch(arousal)
		if(-INFINITY to 25)
			rate = AROUSAL_LOW_UNHORNY_RATE
		if(25 to 40)
			rate = AROUSAL_MID_UNHORNY_RATE
		if(40 to INFINITY)
			rate = AROUSAL_HIGH_UNHORNY_RATE
	adjust_arousal(-dt * rate)

/datum/sex_controller/proc/show_ui()
	ui_interact(user)

/datum/sex_controller/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(HAS_TRAIT(user, TRAIT_SEXCON_EXEMPT) || HAS_TRAIT(src, TRAIT_SEXCON_EXEMPT))
		return FALSE
	if(!ui)
		ui = new(user, src, "MobInteraction")
		ui.open()

/datum/sex_controller/ui_state(mob/user)
	return GLOB.always_state

/datum/sex_controller/ui_data(mob/ui_user)
	var/current_action_name
	if(current_action)
		var/datum/sex_action/action = SEX_ACTION(current_action)
		current_action_name = action?.name
	var/list/data = list(
		"targetName" = target ? target.name : "No target",
		"isTargetSelf" = target == user,
		"arousal" = arousal,
		"targetArousal" = target?.sexcon?.arousal || 0,
		"maxArousal" = MAX_AROUSAL,
		"speed" = get_speed_plaintext(),
		"force" = get_force_plaintext(),
		"drainStyle" = get_drain_style_plaintext(),
		"manualArousal" = get_manual_arousal_plaintext(),
		"doUntilFinished" = do_until_finished,
		"showUnavailableParts" = show_unavailable_part_actions,
		"isTargetAdjacent" = !target || user.Adjacent(target),
		"currentAction" = current_action_name,
		"canUseManualArousal" = user.sexcon_has_penis(),
		"actions" = list(),
		"genitals" = get_genital_panel_data(),
		"genitalControls" = get_genital_control_data(),
		"cockStorageVisible" = sexcon_cock_storage_visible(),
	)
	for(var/action_type in GLOB.sex_actions)
		var/datum/sex_action/action = SEX_ACTION(action_type)
		if(!action.shows_on_menu(user, target))
			continue
		var/action_enabled = can_perform_action(action_type)
		var/action_available_if_near = action_enabled || can_perform_action(action_type, FALSE)
		if(!action_enabled && current_action != action_type)
			if(!action_available_if_near && (!show_unavailable_part_actions || !action.is_unavailable_due_to_parts(user, target)))
				continue
		data["actions"] += list(list(
			"name" = action.name,
			"ref" = "[action_type]",
			"enabled" = action_enabled,
			"active" = current_action == action_type,
			"color" = action.menu_color,
			"disabledReason" = action_available_if_near ? "Move closer" : null,
			"sortOrder" = action.menu_priority,
		))
	return data

/datum/sex_controller/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	if(!user || usr != user)
		return
	switch(action)
		if("action")
			var/action_path = text2path(params["action_type"])
			var/datum/sex_action/sex_action = SEX_ACTION(action_path)
			if(!sex_action)
				return TRUE
			try_start_action(action_path)
			return TRUE
		if("stop")
			try_stop_current_action()
			return TRUE
		if("speed_up")
			adjust_speed(1)
			return TRUE
		if("speed_down")
			adjust_speed(-1)
			return TRUE
		if("force_up")
			adjust_force(1)
			return TRUE
		if("force_down")
			adjust_force(-1)
			return TRUE
		if("drain_style_up")
			adjust_drain_style(1)
			return TRUE
		if("drain_style_down")
			adjust_drain_style(-1)
			return TRUE
		if("manual_arousal_up")
			adjust_arousal_manual(1)
			return TRUE
		if("manual_arousal_down")
			adjust_arousal_manual(-1)
			return TRUE
		if("toggle_finished")
			do_until_finished = !do_until_finished
			return TRUE
		if("toggle_unavailable_parts")
			show_unavailable_part_actions = !show_unavailable_part_actions
			return TRUE
		if("toggle_genital_accessibility")
			toggle_genital_accessibility(params["genital"])
			return TRUE
		if("toggle_genital_visibility")
			set_genital_visibility(params["genital"], params["visibility"])
			return TRUE
		if("toggle_genital_arousal")
			set_genital_arousal(params["genital"], params["arousal"])
			return TRUE
		if("genital_dropdown")
			handle_genital_dropdown(params["field"], params["value"])
			return TRUE
		if("genital_size")
			handle_genital_size(params["field"], params["value"])
			return TRUE
		if("genital_reset")
			reset_genital_panel_data()
			return TRUE

/datum/sex_controller/proc/sexcon_cock_storage_visible()
	if(!ishuman(user))
		return FALSE
	var/mob/living/carbon/human/human = user
	return cock_style_supports_storage(human.cock)

/datum/sex_controller/proc/get_genital_option_keys(list/options)
	. = list()
	for(var/entry in options)
		. += entry

/datum/sex_controller/proc/get_genital_control_data()
	. = list()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human = user
	var/list/rows = list(
		list("style" = "cock", "label" = "Penis", "active" = !!human.cock, "can_arouse" = TRUE),
		list("style" = "testicles", "label" = "Testicles", "active" = !!human.testicles && human.testicles_size > 0),
		list("style" = "vagina", "label" = "Vagina", "active" = !!human.vagina),
		list("style" = "boobs", "label" = "Breasts", "active" = !!human.boobs && human.boobs_size > 0),
		list("style" = "ass", "label" = "Butt", "active" = !!human.ass && human.ass_size > 0),
		list("style" = "belly", "label" = "Belly", "active" = !!human.belly && human.belly_size > 0),
	)
	for(var/list/row in rows)
		var/style = row["style"]
		. += list(list(
			"slot" = style,
			"name" = row["label"],
			"active" = row["active"],
			"visibility" = human.sexcon_genital_visibility_mode(style),
			"alwaysAccessible" = human.sexcon_genital_always_accessible(style),
			"canArouse" = row["can_arouse"] || FALSE,
			"aroused" = get_genital_arousal_state(style),
		))

/datum/sex_controller/proc/get_genital_arousal_state(style)
	if(style != "cock")
		return SEX_MANUAL_AROUSAL_UNAROUSED
	switch(manual_arousal)
		if(SEX_MANUAL_AROUSAL_UNAROUSED)
			return SEX_MANUAL_AROUSAL_UNAROUSED
		if(SEX_MANUAL_AROUSAL_PARTIAL)
			return SEX_MANUAL_AROUSAL_PARTIAL
		if(SEX_MANUAL_AROUSAL_FULL)
			return SEX_MANUAL_AROUSAL_FULL
	if(arousal >= 151)
		return SEX_MANUAL_AROUSAL_FULL
	if(arousal >= 51)
		return SEX_MANUAL_AROUSAL_PARTIAL
	return SEX_MANUAL_AROUSAL_UNAROUSED

/datum/sex_controller/proc/toggle_genital_accessibility(style)
	if(!ishuman(user) || !genital_visual_by_style(style))
		return
	var/mob/living/carbon/human/human = user
	human.sexcon_toggle_genital_accessibility(style)

/datum/sex_controller/proc/set_genital_visibility(style, mode)
	if(!ishuman(user) || !genital_visual_by_style(style))
		return
	var/mob/living/carbon/human/human = user
	if(human.sexcon_set_genital_visibility_mode(style, mode))
		human.update_genitals(FALSE)

/datum/sex_controller/proc/set_genital_arousal(style, state)
	if(style != "cock" || !user.sexcon_has_penis())
		return
	switch(state)
		if(SEX_MANUAL_AROUSAL_UNAROUSED, SEX_MANUAL_AROUSAL_PARTIAL, SEX_MANUAL_AROUSAL_FULL)
			manual_arousal = state
		else
			return
	update_arousal_appearance()

/datum/sex_controller/proc/get_genital_panel_data()
	. = list()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human = user
	. += list(list(
		"id" = "cock",
		"label" = "Genitalia",
		"value" = GLOB.possible_cock_sprite_names[human.cock] || "Default",
		"options" = get_genital_option_keys(GLOB.possible_cock_sprites),
	))
	. += list(list(
		"id" = "cockStorage",
		"label" = "Penis Sheath",
		"value" = GLOB.possible_cock_storage_names[human.cock_storage] || "None",
		"options" = get_genital_option_keys(GLOB.possible_cock_storage),
	))
	. += list(list(
		"id" = "cockDisplay",
		"label" = "Penis Display",
		"value" = GLOB.possible_cock_state_names[human.cock_state == COCK_STATE_PARTIAL ? COCK_STATE_FLACCID : human.cock_state] || "Flaccid",
		"options" = get_genital_option_keys(GLOB.possible_cock_states),
	))
	. += list(list(
		"id" = "ass",
		"label" = "Butt",
		"value" = GLOB.possible_ass_sprite_names[human.ass] || "None",
		"options" = get_genital_option_keys(GLOB.possible_ass_sprites),
	))
	. += list(list(
		"id" = "assSize",
		"label" = "Butt Size",
		"size" = human.ass_size,
		"min" = 1,
		"max" = 8,
	))
	. += list(list(
		"id" = "boobs",
		"label" = "Boobs",
		"value" = GLOB.possible_boob_sprite_names[human.boobs] || "None",
		"options" = get_genital_option_keys(GLOB.possible_boob_sprites),
	))
	. += list(list(
		"id" = "boobsSize",
		"label" = "Boob Size",
		"value" = GLOB.breast_number_to_size["[human.boobs_size]"] || "C",
		"sizeOptions" = get_genital_option_keys(GLOB.breast_size_to_number),
	))
	. += list(list(
		"id" = "vagina",
		"label" = "Vagina",
		"value" = GLOB.possible_vagina_sprite_names[human.vagina] || "Default",
		"options" = get_genital_option_keys(GLOB.possible_vagina_sprites),
	))
	. += list(list(
		"id" = "testicles",
		"label" = "Testicles",
		"value" = GLOB.possible_testicle_sprite_names[human.testicles] || "None",
		"options" = get_genital_option_keys(GLOB.possible_testicle_sprites),
	))
	. += list(list(
		"id" = "testiclesSize",
		"label" = "Testicle Size",
		"size" = human.testicles_size,
		"min" = 0,
		"max" = 8,
	))
	. += list(list(
		"id" = "belly",
		"label" = "Belly",
		"value" = GLOB.possible_belly_sprite_names[human.belly] || "None",
		"options" = get_genital_option_keys(GLOB.possible_belly_sprites),
	))
	. += list(list(
		"id" = "bellySize",
		"label" = "Belly Size",
		"size" = human.belly_size,
		"min" = 0,
		"max" = 10,
	))
	. += list(list(
		"id" = "cockSize",
		"label" = "Penis Size",
		"size" = human.cock_size,
		"min" = 1,
		"max" = 7,
	))

/datum/sex_controller/proc/handle_genital_dropdown(field, value)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human = user
	switch(field)
		if("cock")
			if(!(value in GLOB.possible_cock_sprites))
				return
			human.cock = GLOB.possible_cock_sprites[value]
			if(!cock_style_supports_storage(human.cock))
				human.cock_storage = null
				if(human.cock_state in list(COCK_STATE_STORED, COCK_STATE_PARTIAL))
					human.cock_state = COCK_STATE_FLACCID
			human.client?.prefs?.genitalia_cock = human.cock
			human.client?.prefs?.genitalia_cock_storage = human.cock_storage
		if("cockStorage")
			if(!cock_style_supports_storage(human.cock) || !(value in GLOB.possible_cock_storage))
				return
			human.cock_storage = GLOB.possible_cock_storage[value]
			if(!human.cock_storage && (human.cock_state in list(COCK_STATE_STORED, COCK_STATE_PARTIAL)))
				human.cock_state = COCK_STATE_FLACCID
			human.client?.prefs?.genitalia_cock_storage = human.cock_storage
		if("cockDisplay")
			if(!(value in GLOB.possible_cock_states))
				return
			human.cock_state = GLOB.possible_cock_states[value]
			if((human.cock_state in list(COCK_STATE_STORED, COCK_STATE_PARTIAL)) && !human.cock_storage)
				human.cock_state = COCK_STATE_FLACCID
			switch(human.cock_state)
				if(COCK_STATE_STORED)
					manual_arousal = SEX_MANUAL_AROUSAL_UNAROUSED
				if(COCK_STATE_FLACCID, COCK_STATE_PARTIAL)
					manual_arousal = SEX_MANUAL_AROUSAL_PARTIAL
				if(COCK_STATE_ERECT)
					manual_arousal = SEX_MANUAL_AROUSAL_FULL
		if("ass")
			if(!(value in GLOB.possible_ass_sprites))
				return
			human.ass = GLOB.possible_ass_sprites[value]
			human.client?.prefs?.genitalia_ass = human.ass
		if("boobs")
			if(!(value in GLOB.possible_boob_sprites))
				return
			human.boobs = GLOB.possible_boob_sprites[value]
			human.client?.prefs?.genitalia_boobs = human.boobs
		if("vagina")
			if(!(value in GLOB.possible_vagina_sprites))
				return
			human.vagina = GLOB.possible_vagina_sprites[value]
			human.client?.prefs?.genitalia_vagina = human.vagina
		if("testicles")
			if(!(value in GLOB.possible_testicle_sprites))
				return
			human.testicles = GLOB.possible_testicle_sprites[value]
			human.client?.prefs?.genitalia_testicles = human.testicles
		if("belly")
			if(!(value in GLOB.possible_belly_sprites))
				return
			human.belly = GLOB.possible_belly_sprites[value]
			human.client?.prefs?.genitalia_belly = human.belly
		else
			return
	if(field in list("cock", "cockStorage"))
		update_arousal_appearance()
	human.update_genitals()

/datum/sex_controller/proc/handle_genital_size(field, value)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human = user
	switch(field)
		if("assSize")
			human.ass_size = sanitize_integer(value, 1, 8, initial(human.ass_size))
			human.client?.prefs?.genitalia_ass_size = human.ass_size
		if("boobsSize")
			if(!(value in GLOB.breast_size_to_number))
				return
			human.boobs_size = GLOB.breast_size_to_number[value]
			human.client?.prefs?.genitalia_boobs_size = human.boobs_size
		if("cockSize")
			human.cock_size = sanitize_integer(value, 1, 7, initial(human.cock_size))
			human.client?.prefs?.genitalia_cock_size = human.cock_size
		if("bellySize")
			human.belly_size = sanitize_integer(value, 0, 10, initial(human.belly_size))
			human.client?.prefs?.genitalia_belly_size = human.belly_size
		if("testiclesSize")
			human.testicles_size = sanitize_integer(value, 0, 8, initial(human.testicles_size))
			human.client?.prefs?.genitalia_testicles_size = human.testicles_size
		else
			return
	human.update_genitals()

/datum/sex_controller/proc/reset_genital_panel_data()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human = user
	human.boobs = null
	human.ass = null
	human.cock = null
	human.cock_storage = null
	human.cock_state = initial(human.cock_state)
	human.vagina = null
	human.belly = null
	human.testicles = null
	human.boobs_size = initial(human.boobs_size)
	human.ass_size = initial(human.ass_size)
	human.cock_size = initial(human.cock_size)
	human.belly_size = initial(human.belly_size)
	human.testicles_size = initial(human.testicles_size)
	human.sexcon_genital_visibility = null
	human.sexcon_genital_accessibility = null
	human.client?.prefs?.genitalia_boobs = null
	human.client?.prefs?.genitalia_ass = null
	human.client?.prefs?.genitalia_cock = null
	human.client?.prefs?.genitalia_cock_storage = null
	human.client?.prefs?.genitalia_vagina = null
	human.client?.prefs?.genitalia_belly = null
	human.client?.prefs?.genitalia_testicles = null
	human.client?.prefs?.genitalia_boobs_size = human.boobs_size
	human.client?.prefs?.genitalia_ass_size = human.ass_size
	human.client?.prefs?.genitalia_cock_size = human.cock_size
	human.client?.prefs?.genitalia_belly_size = human.belly_size
	human.client?.prefs?.genitalia_testicles_size = human.testicles_size
	update_arousal_appearance()
	human.update_genitals()

/datum/sex_controller/Topic(href, href_list)
	if(usr != user)
		return
	switch(href_list["task"])
		if("action")
			var/action_path = text2path(href_list["action_type"])
			var/datum/sex_action/action = SEX_ACTION(action_path)
			if(!action)
				return
			try_start_action(action_path)
		if("stop")
			try_stop_current_action()
		if("speed_up")
			adjust_speed(1)
		if("speed_down")
			adjust_speed(-1)
		if("force_up")
			adjust_force(1)
		if("force_down")
			adjust_force(-1)
		if("drain_style_up")
			adjust_drain_style(1)
		if("drain_style_down")
			adjust_drain_style(-1)
		if("manual_arousal_up")
			adjust_arousal_manual(1)
		if("manual_arousal_down")
			adjust_arousal_manual(-1)
		if("toggle_finished")
			do_until_finished = !do_until_finished
	show_ui()

/datum/sex_controller/proc/try_stop_current_action()
	if(!current_action)
		return
	desire_stop = TRUE

/datum/sex_controller/proc/stop_current_action()
	if(!current_action)
		return
	var/datum/sex_action/action = SEX_ACTION(current_action)
	action.on_finish(user, target)
	desire_stop = FALSE
	current_action = null

/datum/sex_controller/proc/try_start_action(action_type)
	if(action_type == current_action)
		try_stop_current_action()
		return
	if(current_action != null)
		try_stop_current_action()
		return
	if(!action_type)
		return
	if(!can_perform_action(action_type))
		return
	// Set vars
	desire_stop = FALSE
	current_action = action_type
	var/datum/sex_action/action = SEX_ACTION(current_action)
	if(iscarbon(target) && iscarbon(user))
		log_combat(user, target, "Started sex action: [action.name]")
		SEND_SIGNAL(target, COMSIG_STARTED_SEX_UPON, user)
	INVOKE_ASYNC(src, PROC_REF(sex_action_loop))

/datum/sex_controller/proc/sex_action_loop()
	// Do action loop
	var/performed_action_type = current_action
	var/datum/sex_action/action = SEX_ACTION(current_action)
	action.on_start(user, target)
	while(TRUE)
		if(user.getStaminaLoss() > 150)
			break
		//loc check for proximity instead of move disruption.
		if(action.check_proximity && !(target in view(1, user)))
			if(current_action)
				stop_current_action()
			return
		if(!do_mob(user, target, (action.do_time / get_speed_multiplier()), null, null, ignore_flags = IGNORE_HAND|IGNORE_HELD_ITEM|IGNORE_LOC_CHANGE|IGNORE_USER_LOC_CHANGE|IGNORE_TARGET_LOC_CHANGE))
			break
		if(current_action == null || performed_action_type != current_action)
			break
		if(!can_perform_action(current_action))
			break
		if(action.is_finished(user, target))
			break
		if(desire_stop)
			break
		action.on_perform(user, target)
		// It could want to finish afterwards the performed action
		if(action.is_finished(user, target))
			break
		if(!action.continous)
			break
	stop_current_action()

/datum/sex_controller/proc/can_perform_action(action_type, check_proximity = TRUE)
	if(!action_type)
		return FALSE
	var/datum/sex_action/action = SEX_ACTION(action_type)
	if(!inherent_perform_check(action_type, check_proximity))
		return FALSE
	if(!action.can_perform(user, target))
		return FALSE
	if(!action.meets_anatomy_requirements(user, target))
		return FALSE
	return TRUE

/datum/sex_controller/proc/inherent_perform_check(action_type, check_proximity = TRUE)
	var/datum/sex_action/action = SEX_ACTION(action_type)
	if(!target)
		return FALSE
	if(user.stat != CONSCIOUS)
		return FALSE
	if(check_proximity && action.check_proximity && !user.Adjacent(target))
		return FALSE
	if(action.check_incapacitated && user.incapacitated())
		return FALSE
	var/mob/living/carbon/human/userino = user
	if(action.check_same_tile)
		var/same_tile = (get_turf(user) == get_turf(target))
		var/grab_bypass = (action.aggro_grab_instead_same_tile && userino.get_highest_grab_state_on(target) == GRAB_AGGRESSIVE)
		if(!same_tile && !grab_bypass)
			return FALSE
	if(action.require_grab && (!isxeno(target) || !ishuman(user))) //don't ask humans to grab xenos, because they can't
		var/grabstate = userino.get_highest_grab_state_on(target)
		if(grabstate == null || grabstate < action.required_grab_state)
			return FALSE
	return TRUE

/datum/sex_controller/proc/set_target(mob/living/new_target)
	if(target)
		UnregisterSignal(target, COMSIG_QDELETING)
	if(new_target)
		RegisterSignal(new_target, COMSIG_QDELETING, PROC_REF(on_target_destroy))
	target = new_target

/datum/sex_controller/proc/get_speed_multiplier()
	switch(speed)
		if(SEX_SPEED_LOW)
			. = 2
		if(SEX_SPEED_MID)
			. = 3
		if(SEX_SPEED_HIGH)
			. = 5
		if(SEX_SPEED_EXTREME)
			. = 7
	. /= user.do_after_coefficent()
	if(isxenorunner(user))
		. += 2 //speed

/datum/sex_controller/proc/get_stamina_cost_multiplier()
	switch(force)
		if(SEX_FORCE_LOW)
			return 0.5
		if(SEX_FORCE_MID)
			return 1
		if(SEX_FORCE_HIGH)
			return 1.25
		if(SEX_SPEED_EXTREME)
			return 1.5

/datum/sex_controller/proc/get_force_pleasure_multiplier(passed_force, giving)
	switch(passed_force)
		if(SEX_FORCE_LOW)
			if(giving)
				return 0.6
			else
				return 0.6
		if(SEX_FORCE_MID)
			if(giving)
				return 1.0
			else
				return 1.0
		if(SEX_FORCE_HIGH)
			if(giving)
				return 1.4
			else
				return 1.0
		if(SEX_FORCE_EXTREME)
			if(giving)
				return 1.6
			else
				return 0.6

/datum/sex_controller/proc/get_force_pain_multiplier(passed_force)
	switch(passed_force)
		if(SEX_FORCE_LOW)
			return 0.5
		if(SEX_FORCE_MID)
			return 1.0
		if(SEX_FORCE_HIGH)
			return 1.5
		if(SEX_FORCE_EXTREME)
			return 2.0

/datum/sex_controller/proc/get_speed_pain_multiplier(passed_speed)
	switch(passed_speed)
		if(SEX_SPEED_LOW)
			return 0.8
		if(SEX_SPEED_MID)
			return 1.0
		if(SEX_SPEED_HIGH)
			return 1.2
		if(SEX_SPEED_EXTREME)
			return 1.4

/datum/sex_controller/proc/get_force_string()
	switch(force)
		if(SEX_FORCE_LOW)
			return "<font color='#eac8de'>GENTLE</font>"
		if(SEX_FORCE_MID)
			return "<font color='#e9a8d1'>FIRM</font>"
		if(SEX_FORCE_HIGH)
			return "<font color='#f05ee1'>ROUGH</font>"
		if(SEX_FORCE_EXTREME)
			return "<font color='#d146f5'>BRUTAL</font>"

/datum/sex_controller/proc/get_force_plaintext()
	switch(force)
		if(SEX_FORCE_LOW)
			return "Gentle"
		if(SEX_FORCE_MID)
			return "Firm"
		if(SEX_FORCE_HIGH)
			return "Rough"
		if(SEX_FORCE_EXTREME)
			return "Brutal"

/datum/sex_controller/proc/get_speed_string()
	switch(speed)
		if(SEX_SPEED_LOW)
			return "<font color='#eac8de'>SLOW</font>"
		if(SEX_SPEED_MID)
			return "<font color='#e9a8d1'>STEADY</font>"
		if(SEX_SPEED_HIGH)
			return "<font color='#f05ee1'>QUICK</font>"
		if(SEX_SPEED_EXTREME)
			return "<font color='#d146f5'>UNRELENTING</font>"

/datum/sex_controller/proc/get_speed_plaintext()
	switch(speed)
		if(SEX_SPEED_LOW)
			return "Slow"
		if(SEX_SPEED_MID)
			return "Steady"
		if(SEX_SPEED_HIGH)
			return "Quick"
		if(SEX_SPEED_EXTREME)
			return "Unrelenting"

/datum/sex_controller/proc/get_drain_style_string()
	switch(drain_style)
		if(SEX_DRAIN_STYLE_HEAL_TARGET)
			return "<font color='#eac8de'>HEAL TARGET</font>"
		if(SEX_DRAIN_STYLE_DRAIN_STAMINA)
			return "<font color='#e9a8d1'>DRAIN STAMINA</font>"
		if(SEX_DRAIN_STYLE_DRAIN_BLOOD_FAST)
			return "<font color='#f05ee1'>DRAIN LIFE/BLOOD (fast)</font>"
		if(SEX_DRAIN_STYLE_DRAIN_BLOOD_SLOW)
			return "<font color='#d146f5'>DRAIN LIFE/BLOOD (slow)</font>"

/datum/sex_controller/proc/get_drain_style_plaintext()
	switch(drain_style)
		if(SEX_DRAIN_STYLE_HEAL_TARGET)
			return "Heal Target"
		if(SEX_DRAIN_STYLE_DRAIN_STAMINA)
			return "Drain Stamina"
		if(SEX_DRAIN_STYLE_DRAIN_BLOOD_FAST)
			return "Drain Life/Blood (Fast)"
		if(SEX_DRAIN_STYLE_DRAIN_BLOOD_SLOW)
			return "Drain Life/Blood (Slow)"

/datum/sex_controller/proc/get_manual_arousal_string()
	switch(manual_arousal)
		if(SEX_MANUAL_AROUSAL_DEFAULT)
			return "<font color='#eac8de'>NATURAL</font>"
		if(SEX_MANUAL_AROUSAL_UNAROUSED)
			return "<font color='#e9a8d1'>UNAROUSED</font>"
		if(SEX_MANUAL_AROUSAL_PARTIAL)
			return "<font color='#f05ee1'>FLACCID</font>"
		if(SEX_MANUAL_AROUSAL_FULL)
			return "<font color='#d146f5'>FULLY ERECT</font>"

/datum/sex_controller/proc/get_manual_arousal_plaintext()
	switch(manual_arousal)
		if(SEX_MANUAL_AROUSAL_DEFAULT)
			return "Natural"
		if(SEX_MANUAL_AROUSAL_UNAROUSED)
			return "Unaroused"
		if(SEX_MANUAL_AROUSAL_PARTIAL)
			return "Flaccid"
		if(SEX_MANUAL_AROUSAL_FULL)
			return "Fully Erect"

/datum/sex_controller/proc/get_generic_force_adjective()
	switch(force)
		if(SEX_FORCE_LOW)
			return pick(list("gently", "carefully", "tenderly", "gingerly", "delicately", "lazingly"))
		if(SEX_FORCE_MID)
			return pick(list("firmly", "vigorously", "eagerly", "steadily", "intently"))
		if(SEX_FORCE_HIGH)
			return pick(list("roughly", "carelessly", "forcefully", "fervently", "fiercely"))
		if(SEX_FORCE_EXTREME)
			return pick(list("brutally", "violently", "relentlessly", "savagely", "mercilessly"))

/datum/sex_controller/proc/spanify_force(string)
	switch(force)
		if(SEX_FORCE_LOW)
			return "<span class='love_low'>[string]</span>"
		if(SEX_FORCE_MID)
			return "<span class='love_mid'>[string]</span>"
		if(SEX_FORCE_HIGH)
			return "<span class='love_high'>[string]</span>"
		if(SEX_FORCE_EXTREME)
			return "<span class='love_extreme'>[string]</span>"
