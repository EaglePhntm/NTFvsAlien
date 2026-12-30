/*
 * People who join the Liberation Force during the round. They help the cell in every way,
 * but it is beaten once its original members are, whatever its recruits do.
 */

/// How long somebody who said no is left alone.
#define CLF_ASK_AGAIN_DELAY (5 MINUTES)

/datum/antagonist/colony/clf/recruit
	name = "CLF Recruit"
	show_in_antagpanel = TRUE
	max_count = 0 // The cell can recruit as many colonists as it likes.
	weight = 0
	wanted = ANTAG_NOT_WANTED
	can_recruit = FALSE
	takes_antag_slot = FALSE
	/// Who talked them into it, if anybody.
	var/recruiter_name

/datum/antagonist/colony/clf/recruit/on_gain()
	briefing = list(
		"[recruiter_name ? "[recruiter_name] has brought you" : "You came"] into the Colonial Liberation Force, which wants every corporation, government and militia off the colony.",
		"You recognise other members when you look at them. Keep your job, and don't let anybody know.",
		"What the cell wants done: [GLOB.clf_cell.goals_text()]",
	)
	GLOB.clf_cell.recruits |= owner
	return ..()

/datum/antagonist/colony/clf/recruit/on_removal()
	GLOB.clf_cell.recruits -= owner
	return ..()

/datum/antagonist/colony/clf/recruit/antag_panel_data()
	return "Recruited[recruiter_name ? " by [recruiter_name]" : ""]. Doesn't count when the cell is wiped out."

/datum/antagonist/colony/clf/recruit/roundend_report()
	return null // The cell's own report lists them.

/// Makes somebody a member of the CLF who isn't one of its originals. Returns the antagonist datum, or null.
/// With join_faction they also leave their old faction, for people who come from outside and have no cover to keep.
/proc/make_clf_recruit(mob/living/carbon/human/person, join_faction = FALSE, mob/living/recruiter)
	if(!ishuman(person) || !person.mind || GLOB.clf_cell.is_original(person.mind) || person.mind.has_antag_datum(/datum/antagonist/colony/clf/recruit))
		return null
	var/datum/antagonist/colony/clf/recruit/membership = new
	membership.recruiter_name = recruiter?.real_name
	membership = person.mind.add_antag_datum(membership)
	if(membership && join_faction)
		change_human_faction(person, FACTION_CLF)
	return membership

/// Moves somebody to another faction for good: who they fight for, who their guns spare and who sees their icon.
/proc/change_human_faction(mob/living/carbon/human/person, new_faction)
	person.drop_disguise()
	var/old_faction = person.faction
	if(old_faction == new_faction)
		return
	if(person.assigned_squad)
		person.assigned_squad.remove_from_squad(person)
	LAZYREMOVE(GLOB.alive_human_list_faction[old_faction], person)
	var/old_hud = GLOB.faction_to_squad_hud[old_faction]
	var/image/old_icon = old_hud && person.hud_list[old_hud]
	if(old_icon)
		old_icon.icon_state = ""
		old_icon.overlays.Cut()
	person.faction = new_faction
	if(person.stat != DEAD)
		LAZYADD(GLOB.alive_human_list_faction[new_faction], person)
	var/obj/item/card/id/card = person.get_idcard()
	if(card)
		card.iff_signal = GLOB.faction_to_iff[new_faction] || NONE
	person.hud_set_job(new_faction)
	log_game("[key_name(person)] went from [old_faction] to [new_faction].")

// ---- Asking somebody ----

/// Whether the cell could ask this person at all.
/proc/can_ask_to_join_clf(mob/living/carbon/human/person)
	return ishuman(person) && person.ckey && person.mind && person.stat == CONSCIOUS && !HAS_TRAIT(person, TRAIT_CLF) && istype(person.job, /datum/job/survivor) && !is_police_job(person.job)

/// Every original member and agent has this. Recruits don't.
/datum/action/innate/clf_recruit
	name = "Recruit to the CLF"
	desc = "Ask a colonist next to you to join the Colonial Liberation Force. They will know what you are."
	action_icon = 'ntf_modular/icons/obj/antagonists.dmi'
	action_icon_state = "forgery_kit"
	/// Minds of the people who said no, and when they can be asked again.
	var/static/list/refused = list()
	/// The person being asked right now.
	var/asking = FALSE

/datum/action/innate/clf_recruit/Activate()
	var/mob/living/carbon/human/member = owner
	if(asking || member.incapacitated())
		return
	var/list/candidates = list()
	for(var/mob/living/carbon/human/person in orange(1, member))
		if(can_ask_to_join_clf(person))
			candidates += person
	if(!length(candidates))
		member.balloon_alert(member, "no colonist next to you!")
		return
	asking = TRUE
	var/mob/living/carbon/human/chosen = length(candidates) == 1 ? candidates[1] : tgui_input_list(member, "Who do you want to ask?", name, candidates)
	if(chosen)
		ask(member, chosen)
	asking = FALSE

/datum/action/innate/clf_recruit/proc/ask(mob/living/carbon/human/member, mob/living/carbon/human/person)
	if(!member.Adjacent(person) || !can_ask_to_join_clf(person))
		return
	if(world.time < refused[person.mind])
		member.balloon_alert(member, "already said no!")
		return
	var/datum/mind/asked = person.mind
	refused[asked] = world.time + CLF_ASK_AGAIN_DELAY // Closing the window is a no as well.
	member.visible_message(span_notice("[member] whispers something to [person]."), span_notice("You quietly ask [person] to join the Colonial Liberation Force."), vision_distance = 2)
	var/answer = tgui_alert(person, "[member.real_name] asks you to join the Colonial Liberation Force. You would be one of its secret members, and an enemy of everybody else. Do you want to?", "The CLF", list("Yes", "No"), 30 SECONDS)
	if(QDELETED(person) || person.mind != asked || QDELETED(member))
		return
	if(answer != "Yes")
		to_chat(member, span_warning("[person] doesn't want to join."))
		return
	if(!can_ask_to_join_clf(person) || get_dist(member, person) > 2 || member.incapacitated() || !HAS_TRAIT(member, TRAIT_CLF))
		to_chat(list(member, person), span_warning("You were too far apart to agree on it."))
		return
	if(!make_clf_recruit(person, FALSE, member))
		return
	refused -= asked
	to_chat(member, span_greentext("[person] is with us now."))
	log_game("[key_name(member)] recruited [key_name(person)] to the CLF.")
	message_admins("[ADMIN_TPMONTY(member)] recruited [ADMIN_TPMONTY(person)] to the CLF.")

/// Gives the button to somebody who can recruit, once.
/proc/give_clf_recruiting(mob/living/carbon/human/member)
	if(locate(/datum/action/innate/clf_recruit) in member.actions)
		return
	var/datum/action/innate/clf_recruit/button = new
	button.give_action(member)

#undef CLF_ASK_AGAIN_DELAY
