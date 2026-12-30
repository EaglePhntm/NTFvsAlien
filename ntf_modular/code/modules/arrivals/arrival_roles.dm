/// One kind of member of a group of arrivals.
/datum/arrival_role
	/// Set for human members. Its outfit, skills, access and faction are used.
	var/datum/job/job
	var/mob_type = /mob/living/carbon/human
	/// Given to them once they're dressed.
	var/datum/antagonist/antagonist
	/// What this member is told, on top of the group's briefing. A line each.
	var/list/briefing = list()
	/// FALSE if the colony has no files on them.
	var/in_records = TRUE
	/// Whether the job does its own things to people who start as it. Otherwise they only get a map.
	var/uses_job_spawn = FALSE
	/// Items they carry on top of their outfit. Values are how many.
	var/list/extra_items = list()

/// Makes the body, dressed and equipped, but without a player.
/datum/arrival_role/proc/create_body(turf/spot, datum/arrival_group/group)
	var/mob/living/body = new mob_type(spot)
	if(body.type == /mob/living/carbon/human)
		var/mob/living/carbon/human/person = body
		person.randomize_species_and_appearance()
	dress(body, group)
	return body

/// Gives them what they come with.
/datum/arrival_role/proc/dress(mob/living/carbon/human/body, datum/arrival_group/group)
	if(!job || !istype(body))
		return
	body.apply_assigned_role_to_spawn(SSjob.GetJobType(job))
	if(!uses_job_spawn && SSmapping.configs[GROUND_MAP].environment_traits[MAP_COLD])
		dress_for_cold(body)
	for(var/item_type in extra_items)
		for(var/i in 1 to (extra_items[item_type] || 1))
			give_item(body, new item_type(get_turf(body)))

/// Puts the ghost in the body.
/datum/arrival_role/proc/join(mob/dead/observer/ghost, mob/living/member, datum/arrival_group/group)
	var/left_a_body = leave_body_behind(ghost, member)
	member.key = ghost.key
	if(!member.mind) // Logging in makes one, but they may have lost their connection just now.
		member.mind_initialize()
	set_up(member, group)
	if(left_a_body)
		var/datum/action/return_to_first_body/action = new
		action.give_action(member)

/// Everything that needs them to have a player.
/datum/arrival_role/proc/set_up(mob/living/carbon/human/member, datum/arrival_group/group)
	if(!job || !istype(member))
		return
	if(uses_job_spawn)
		member.job.after_spawn(member, member)
	else
		SSminimaps.add_marker(member, MINIMAP_FLAG_SURVIVOR, image('ntf_modular/icons/UI_icons/map_blips_job.dmi', null, "survivor"))
		var/datum/action/minimap/survivor/map = new
		map.give_action(member)
	get_or_create_account(member)
	if(in_records)
		GLOB.datacore.manifest_inject(member)
	if(antagonist)
		member.mind.add_antag_datum(antagonist)

/datum/arrival_role/proc/give_item(mob/living/carbon/human/member, obj/item/thing)
	if(!member.equip_to_slot_if_possible(thing, SLOT_IN_BACKPACK, TRUE, FALSE, FALSE, TRUE, TRUE))
		member.put_in_hands(thing) // Drops it at their feet if their hands are full.

/datum/arrival_role/proc/dress_for_cold(mob/living/carbon/human/member)
	var/list/warm_clothes = list(
		"[SLOT_HEAD]" = /obj/item/clothing/head/ushanka,
		"[SLOT_WEAR_SUIT]" = /obj/item/clothing/suit/storage/snow_suit,
		"[SLOT_SHOES]" = /obj/item/clothing/shoes/snow,
		"[SLOT_GLOVES]" = /obj/item/clothing/gloves/black,
	)
	for(var/slot in warm_clothes)
		var/obj/item/worn = member.get_item_by_slot(text2num(slot))
		if(worn)
			qdel(worn)
		var/clothing_type = warm_clothes[slot]
		member.equip_to_slot_or_del(new clothing_type(member), text2num(slot))

/// Tells them who they are and what to do.
/datum/arrival_role/proc/brief(mob/living/member, datum/arrival_group/group)
	var/list/lines = list("<b><big>[group.name]</big></b>")
	if(member.job)
		lines += "You are <b>[member.real_name]</b>, [member.job.title]."
	lines += group.briefing + briefing
	if(member == group.pilot)
		lines += "<b>You're the pilot.</b> Use the navigation computer to look around the colony, and press Land where you want to come down. If you wait too long, the autopilot picks a place."
	else if(group.pilot in group.members)
		lines += "You're on a shuttle above the colony. [group.pilot.real_name] is flying it, and decides where to land."
	else
		lines += "You're on a shuttle above the colony. Nobody has taken the pilot's place so far, but any of you can land it from the navigation computer."
	lines += "The shuttle leaves for good a few minutes after everyone is off, so take everything with you."
	if(GLOB.ghosts_left_behind[member.ckey])
		lines += "You can go back to your old body with the button at the top of your screen. If someone revives it, you'll be asked."
	to_chat(member, "<div class='boxed_message'>[lines.Join("<br>")]</div>")
	SEND_SOUND(member, sound('sound/effects/alert.ogg', volume = 40))
	member.mind.store_memory(lines.Join("<br>"))

// ---- News ----

/datum/arrival_role/news_camera
	job = /datum/job/survivor/news/camera_operator
	briefing = list(
		"Use the <b>broadcast camera</b> in your hands to go live. Everyone with a TV sees what's around you and hears what's said.",
		"Hand out the <b>pocket TVs</b> in your bag, or nobody will be watching.",
	)

/datum/arrival_role/reporter
	job = /datum/job/survivor/news/reporter
	briefing = list("Hold your <b>microphone</b> near whoever is talking. It goes out on every TV, even when the camera is far away.")

/datum/arrival_role/news_producer
	job = /datum/job/survivor/news/producer
	briefing = list("Decide what's worth showing, find people to interview, and hand out the pocket TVs in your briefcase.")

/datum/arrival_role/journalist
	job = /datum/job/survivor/journalist

// ---- Colonists ----

/datum/arrival_role/immigrant
	/// Trades they can turn up with.
	var/static/list/trades = list(
		/datum/job/survivor/assistant,
		/datum/job/survivor/doctor,
		/datum/job/survivor/scientist,
		/datum/job/survivor/civilian,
		/datum/job/survivor/chef,
		/datum/job/survivor/botanist,
		/datum/job/survivor/atmos,
		/datum/job/survivor/chaplain,
		/datum/job/survivor/miner,
		/datum/job/survivor/salesman,
		/datum/job/survivor/maid,
		/datum/job/survivor/bartender,
		/datum/job/survivor/chemist,
		/datum/job/survivor/roboticist,
	)

/datum/arrival_role/immigrant/New()
	job = pick(trades)

// ---- Police ----

/datum/arrival_role/deputy
	job = /datum/job/icc/security/deputy
	uses_job_spawn = TRUE

/datum/arrival_role/deputy/parole
	briefing = list("Drop off the prisoners somewhere sensible, tell the local marshals who they are, and make sure they behave. After that you can stay and help out.")
	extra_items = list(/obj/item/restraints/handcuffs = 2)

/datum/arrival_role/deputy/investigation
	briefing = list("Work with the local marshals. Go through the wanted list, search for evidence, and look out for signs of an insurgency.")

/datum/arrival_role/parolee
	job = /datum/job/survivor/paroled
	/// What they were in for.
	var/static/list/crimes = list(
		"Theft" = "Emptied a company store, one pocket at a time.",
		"Smuggling" = "Caught with a freighter full of untaxed items.",
		"Assault" = "Broke a foreman's jaw over unpaid wages.",
		"Fraud" = "Sold the same plot of land they didnt own to eleven colonists.",
		"Hijacking" = "Took a cargo hauler for a joyride and ran out of fuel.",
		"Arson" = "Burned down a warehouse. Says it was an accident.",
	)
	var/crime

/datum/arrival_role/parolee/New()
	crime = pick(crimes)
	briefing = list("You served time for <b>[lowertext(crime)]</b>. [crimes[crime]]", "You're a free person again, as long as you stay out of trouble. The marshals have a file on you.")

/datum/arrival_role/parolee/set_up(mob/living/carbon/human/member, datum/arrival_group/group)
	. = ..()
	for(var/datum/data/record/file AS in GLOB.datacore.security)
		if(file.fields["name"] != member.real_name)
			continue
		file.fields["criminal"] = CRIMINAL_STATUS_RELEASED
		file.fields["ma_crim"] = crime
		file.fields["ma_crim_d"] = crimes[crime]
		file.fields["notes"] = "On parole."
	member.sec_hud_set_security_status()

// ---- Trouble ----

/datum/arrival_role/clf_reinforcement
	job = /datum/job/clf/reinforcement
	uses_job_spawn = TRUE

/datum/arrival_role/cultist
	job = /datum/job/cult/standard
	uses_job_spawn = TRUE
	in_records = FALSE
	briefing = list("There's a sleeping <b>facehugger</b> in your bag. Use it in your hand to wake it, then get away from it or throw it at someone.")
	extra_items = list(/obj/item/clothing/mask/facehugger/stasis = 1)

/datum/arrival_role/cultist/leader
	job = /datum/job/cult/leader

/datum/arrival_role/cultist/medic
	job = /datum/job/cult/medic

/// Cultists wake it up instead of crushing it. It only leaps at people who aren't with the hive.
/obj/item/clothing/mask/facehugger/stasis/attack_self(mob/user)
	if(!stasis || stat == DEAD || !ishuman(user) || !issamexenohive(user))
		return ..()
	user.visible_message(span_warning("[user] strokes [src], and its legs begin to twitch!"), span_notice("You wake [src]. It only lives for half a minute, so use it on someone or let it go."))
	go_active(TRUE, TRUE)

/obj/item/clothing/mask/facehugger/stasis/examine(mob/user)
	. = ..()
	if(stasis && ishuman(user) && issamexenohive(user))
		. += span_notice("Use it in your hand to wake it.")
