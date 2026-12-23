// Adult vocal and submission emotes.

/datum/emote/living/carbon/human/choke
	key = "choke"
	key_third_person = "chokes"
	message = "chokes!"
	emote_type = EMOTE_TYPE_AUDIBLE
	stat_allowed = UNCONSCIOUS

/datum/emote/living/carbon/human/choke/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.chokes[user.gender])
		return pick(user.species.chokes[user.gender])
	if(user.species.chokes[NEUTER])
		return pick(user.species.chokes[NEUTER])

/datum/emote/living/carbon/human/sexmoanlight
	key = "sexmoanlight"
	emote_type = EMOTE_TYPE_AUDIBLE

/datum/emote/living/carbon/human/sexmoanhvy
	key = "sexmoanhvy"
	emote_type = EMOTE_TYPE_AUDIBLE

/datum/emote/living/carbon/xenomorph/xubmit
    key = "xubmit"
    key_third_person = "xubmits"
    message = "falls to the ground and submits, offering their body for mercy!"
    emote_type = EMOTE_TYPE_IMPORTANT
    cooldown = 0
    stat_allowed = UNCONSCIOUS
    sound = 'modular_ntf_nsfw/sound/misc/mat/end.ogg'

/datum/emote/living/carbon/xenomorph/xubmit/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if(. && isliving(user))
		var/mob/living/L = user
		L.Paralyze(450 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(surrender_end), user), 90 SECONDS, TIMER_STOPPABLE)
		if(SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES)
			L.extinguish_mob()
			L.status_flags |= GODMODE
			ADD_TRAIT(L, TRAIT_SURRENDERING, "surrender")
		else
			return

/datum/emote/living/carbon/xenomorph/xubmit/run_emote(mob/user, params, type_override, intentional = TRUE, prefix)
	if(!isxeno(user))
		return
	if(isxenolarva(user) || isxenofacehugger(user))
		return //Because larva replace the emote
	. = ..()
	var/image/submitting = image('icons/mob/effects/talk.dmi', user, icon_state = "submit")
	user.add_emote_overlay(submitting, 90 SECONDS) //Xenos need to be stunned for longer, dont change this

/datum/emote/living/carbon/xenomorph/xubmit/proc/surrender_end(mob/living/user)
	user.extinguish_mob()
	user.status_flags &= ~GODMODE
	REMOVE_TRAIT(user, TRAIT_SURRENDERING, "surrender")

/datum/emote/living/carbon/human/submit
    key = "submit"
    key_third_person = "submits"
    message = "falls to the ground and submits, offering their body for mercy!"
    emote_type = EMOTE_TYPE_IMPORTANT
    cooldown = 0
    stat_allowed = UNCONSCIOUS
    sound = 'modular_ntf_nsfw/sound/misc/mat/end.ogg'

/datum/emote/living/carbon/human/submit/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if(. && isliving(user))
		var/mob/living/L = user
		L.Paralyze(90 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(surrender_end), user), 90 SECONDS, TIMER_STOPPABLE)
		if(SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES)
			L.extinguish_mob()
			L.status_flags |= GODMODE
			ADD_TRAIT(L, TRAIT_SURRENDERING, "surrender")
		else
			return

/datum/emote/living/carbon/human/submit/proc/surrender_end(mob/living/user)
	user.extinguish_mob()
	user.status_flags &= ~GODMODE
	REMOVE_TRAIT(user, TRAIT_SURRENDERING, "surrender")

/datum/emote/living/carbon/human/submit/run_emote(mob/user, params, type_override, intentional = TRUE, prefix)
    if(!ishuman(user))
        return
    . = ..()
    var/image/submitting = image('icons/mob/effects/talk.dmi', user, icon_state = "submit")
    user.add_emote_overlay(submitting, 90 SECONDS)

/datum/emote/living/carbon/human/burstscream
	key = "burstscream"
	message = "screams in agony!"
	emote_type = EMOTE_TYPE_AUDIBLE
	emote_flags = EMOTE_FORCED_AUDIO
	stat_allowed = UNCONSCIOUS

/datum/emote/living/carbon/human/burstscream/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.burstscreams[user.gender])
		return pick(user.species.burstscreams[user.gender])
	if(user.species.burstscreams[NEUTER])
		return pick(user.species.burstscreams[NEUTER])

/datum/emote/living/carbon/human/burstscream/run_emote(mob/user, params, type_override, intentional = FALSE, prefix)
	. = ..()
	if(!.)
		return
	var/image/pain = image('icons/mob/talk.dmi', user, icon_state = "pain")
	user.add_emote_overlay(pain)
// Sex-moan emotes previously lived in the base NTF emote file. The base
// version had no get_sound; the voice lists below are module-owned now.
/datum/emote/living/carbon/human/sexmoanlight/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.sexymoanlights[user.gender])
		return pick(user.species.sexymoanlights[user.gender])
	if(user.species.sexymoanlights[NEUTER])
		return pick(user.species.sexymoanlights[NEUTER])

/datum/emote/living/carbon/human/sexmoanhvy/get_sound(mob/living/carbon/human/user)
	if(!user.species)
		return
	if(user.species.sexymoanhvys[user.gender])
		return pick(user.species.sexymoanhvys[user.gender])
	if(user.species.sexymoanhvys[NEUTER])
		return pick(user.species.sexymoanhvys[NEUTER])