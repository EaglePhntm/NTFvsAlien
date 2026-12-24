/*
 * Work for the colonists and other non-combat roles that aren't medics, miners or engineers. It turns up indoors.
 * - Customers call for something and wait: a hot meal (chefs), a mixed drink (bartenders), produce (botanists),
 *   medicine (pharmacists and doctors) or someone to talk to (chaplains and morale officers).
 * - Letters of reference to write (office workers, liaisons) and music to play (guitarists, bartenders).
 * - Old ruins to dig up outdoors (archaeologists).
 * - Parcels to carry to whoever they're addressed to (assistants, salesmen, liaisons).
 * - Messes to clean up (maids), broken service robots (roboticists), strange readings (scientists) and patrols (guards).
 * Anyone can do any of it, except patrols.
 */

#define MAX_CUSTOMERS 4
#define MAX_CHORES 5
#define CUSTOMER_PATIENCE (20 MINUTES)
#define MEAL_PAY 80
#define DRINK_PAY 70
#define PRODUCE_PAY 80
#define MEDICINE_PAY 90
#define TALK_PAY 60
#define PARCEL_PAY 40
/// Added to PARCEL_PAY for every tile between the parcel and the person waiting for it.
#define PARCEL_PAY_PER_TILE 0.5
#define MESS_PAY 25
#define ROBOT_PAY 100
#define READING_PAY 80
#define PATROL_PAY 40
#define LETTER_PAY 60
#define MUSIC_PAY 70
#define DIG_PAY 80
/// How much a letter of reference has to say, in characters.
#define LETTER_LENGTH 60
/// How long a music lover wants to listen, in all.
#define MUSIC_TIME (60 SECONDS)
#define DRINK_ORDER 10
#define MEDICINE_ORDER 10
#define TALKS_NEEDED 4

/datum/controller/subsystem/colony_jobs
	var/list/customers = list()
	var/list/chores = list()

/// TRUE for an indoor floor that nothing is standing on.
/proc/can_have_indoor_job(turf/candidate)
	var/area/candidate_area = candidate.loc
	if(!istype(candidate, /turf/open/floor) || istype(candidate, /turf/open/floor/plating/ground) || candidate_area.outside || candidate_area.ceiling >= CEILING_UNDERGROUND)
		return FALSE
	return !(locate(/obj/structure) in candidate) && !(locate(/obj/machinery) in candidate) && !(locate(/mob/living) in candidate)

/datum/controller/subsystem/colony_jobs/proc/find_indoor_turf()
	return find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_indoor_job)), attempts = 1500)

/datum/controller/subsystem/colony_jobs/proc/make_civilian_work()
	if(prob(35) && length(customers) < MAX_CUSTOMERS)
		var/turf/spot = find_indoor_turf()
		if(spot)
			var/customer_type = pick(subtypesof(/mob/living/carbon/human/colony_npc/customer))
			new customer_type(spot, find_indoor_turf())
	if(prob(45) && length(chores) < MAX_CHORES)
		var/turf/spot = find_indoor_turf()
		if(spot)
			var/chore_type = pickweight(list(
				/obj/structure/maintenance_fault/chore/mess = 4,
				/obj/structure/maintenance_fault/chore/robot = 2,
				/obj/structure/maintenance_fault/chore/reading = 2,
				/obj/structure/maintenance_fault/chore/checkpoint = 2,
			))
			new chore_type(spot)
	if(prob(15) && !(locate(/obj/structure/maintenance_fault/chore/dig_site) in chores))
		var/turf/spot = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_dig_site)))
		if(spot)
			new /obj/structure/maintenance_fault/chore/dig_site(spot)

/// TRUE for bare ground under the open sky.
/proc/can_have_dig_site(turf/candidate)
	var/area/candidate_area = candidate.loc
	if(!istype(candidate, /turf/open/ground) && !istype(candidate, /turf/open/floor/plating/ground))
		return FALSE
	if(istype(candidate, /turf/open/floor/plating/ground/desertdam/asphalt) || candidate_area.ceiling >= CEILING_METAL)
		return FALSE
	return !(locate(/obj/structure) in candidate) && !(locate(/mob/living) in candidate)

// ---- People ----

/// Someone from the colony who turns up for a job, then walks off and disappears.
/mob/living/carbon/human/colony_npc
	var/leaving = FALSE

/// Gets up, walks away (from something, if given) and disappears.
/mob/living/carbon/human/colony_npc/proc/walk_off(line, atom/away_from)
	leaving = TRUE
	buckled?.unbuckle_mob(src, TRUE)
	set_resting(FALSE)
	say(line)
	for(var/i in 1 to 12)
		sleep(0.6 SECONDS)
		if(QDELETED(src) || stat == DEAD)
			return
		step(src, (away_from && get_dir(away_from, src)) || pick(GLOB.cardinals))
	animate(src, alpha = 0, time = 2 SECONDS)
	QDEL_IN(src, 2 SECONDS)

/mob/living/carbon/human/colony_npc/customer
	/// What they ask for, over the radio and when examined.
	var/request
	var/pay = 0
	var/pay_reason
	var/leave_timer

/mob/living/carbon/human/colony_npc/customer/Initialize(mapload, turf/other_spot)
	. = ..()
	SScolony_jobs.customers += src
	randomize_appearance()
	faction = FACTION_NEUTRAL
	equipOutfit(/datum/outfit/job/civindep/civilian)
	set_request(other_spot)
	mark_colony_job(src, "private")
	colony_radio(real_name, "This is [real_name] at [get_area_name(src)] ([x], [y]). [request]", loc)
	leave_timer = addtimer(CALLBACK(src, PROC_REF(give_up)), CUSTOMER_PATIENCE, TIMER_STOPPABLE)

/mob/living/carbon/human/colony_npc/customer/Destroy()
	SScolony_jobs.customers -= src
	deltimer(leave_timer)
	return ..()

/// A dead customer doesn't take up a slot, and their job is off the map.
/mob/living/carbon/human/colony_npc/customer/death(gibbing, deathmessage, silent, special_death_message)
	. = ..()
	SScolony_jobs.customers -= src
	SSminimaps.remove_marker(src)

/mob/living/carbon/human/colony_npc/customer/examine(mob/user)
	. = ..()
	if(!leaving && stat != DEAD)
		. += span_notice("[p_they(TRUE)] [p_are()] waiting for something. \"[request]\"")

/// Picks what they want, and what it pays. other_spot is another free indoor turf, for jobs that need one.
/mob/living/carbon/human/colony_npc/customer/proc/set_request(turf/other_spot)
	return

/mob/living/carbon/human/colony_npc/customer/proc/give_up()
	if(!leaving && stat != DEAD)
		INVOKE_ASYNC(src, PROC_REF(walk_off), "I can't wait any longer.")

/// Pays whoever helped, and leaves.
/mob/living/carbon/human/colony_npc/customer/proc/satisfied(mob/living/helper, line)
	if(leaving || stat == DEAD)
		return FALSE
	leaving = TRUE
	SSminimaps.remove_marker(src)
	pay_colony_job(helper, pay, pay_reason)
	INVOKE_ASYNC(src, PROC_REF(walk_off), line, helper)
	return TRUE

/mob/living/carbon/human/colony_npc/customer/attackby(obj/item/I, mob/living/user, params)
	if(leaving || stat == DEAD || user.a_intent == INTENT_HARM)
		return ..()
	var/problem = check_item(I)
	if(problem)
		say(problem)
		return TRUE
	take_item(I, user)
	return TRUE

/// Null if this is what they want, or else what they say about it.
/mob/living/carbon/human/colony_npc/customer/proc/check_item(obj/item/I)
	return "That's not what I need."

/mob/living/carbon/human/colony_npc/customer/proc/take_item(obj/item/I, mob/living/user)
	if(!user.temporarilyRemoveItemFromInventory(I))
		return
	qdel(I)
	satisfied(user, "Just what I needed. Thank you!")

/mob/living/carbon/human/colony_npc/customer/hungry/set_request()
	request = "I haven't eaten all day. Could someone cook me a proper meal? I'll pay. Nothing out of a packet, please."
	pay = MEAL_PAY
	pay_reason = "a cooked meal"

/mob/living/carbon/human/colony_npc/customer/hungry/check_item(obj/item/I)
	if(!istype(I, /obj/item/reagent_containers/food/snacks) || istype(I, /obj/item/reagent_containers/food/snacks/grown))
		return "I'd like a cooked meal."
	var/obj/item/reagent_containers/food/snacks/meal = I
	if(meal.package || meal.trash == /obj/item/trash/mre || !meal.reagents?.has_reagent(/datum/reagent/consumable/nutriment, 4))
		return "That's not much of a meal."
	return null

/mob/living/carbon/human/colony_npc/customer/thirsty
	var/datum/reagent/wanted

/mob/living/carbon/human/colony_npc/customer/thirsty/set_request()
	wanted = pick(
		/datum/reagent/consumable/ethanol/gintonic,
		/datum/reagent/consumable/ethanol/whiskey_cola,
		/datum/reagent/consumable/ethanol/screwdrivercocktail,
		/datum/reagent/consumable/ethanol/bloody_mary,
		/datum/reagent/consumable/ethanol/martini,
		/datum/reagent/consumable/ethanol/cuba_libre,
	)
	request = "It's been a long shift. I'd pay well for at least [DRINK_ORDER] units of [initial(wanted.name)]."
	pay = DRINK_PAY
	pay_reason = "mixing a drink"

/mob/living/carbon/human/colony_npc/customer/thirsty/check_item(obj/item/I)
	if(!I.reagents?.has_reagent(wanted, DRINK_ORDER))
		return "I asked for [initial(wanted.name)], at least [DRINK_ORDER] units."
	return null

/mob/living/carbon/human/colony_npc/customer/grocer
	var/obj/item/wanted
	var/still_needed = 5

/mob/living/carbon/human/colony_npc/customer/grocer/set_request()
	wanted = pick(
		/obj/item/reagent_containers/food/snacks/grown/tomato,
		/obj/item/reagent_containers/food/snacks/grown/potato,
		/obj/item/reagent_containers/food/snacks/grown/corn,
		/obj/item/reagent_containers/food/snacks/grown/carrot,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/wheat,
	)
	request = "I'm stocking my shop and I need [still_needed] fresh [initial(wanted.name)]s. A plant bag full of them would do."
	pay = PRODUCE_PAY
	pay_reason = "a delivery of fresh produce"

/mob/living/carbon/human/colony_npc/customer/grocer/check_item(obj/item/I)
	if(istype(I, wanted) || (istype(I, /obj/item/storage/bag/plants) && (locate(wanted) in I)))
		return null
	return "I need [initial(wanted.name)]s, [still_needed] more."

/mob/living/carbon/human/colony_npc/customer/grocer/take_item(obj/item/I, mob/living/user)
	if(istype(I, wanted))
		if(!user.temporarilyRemoveItemFromInventory(I))
			return
		qdel(I)
		still_needed--
	else
		for(var/obj/item/produce in I)
			if(!still_needed)
				break
			if(istype(produce, wanted))
				I.storage_datum.remove_from_storage(produce, null, user, TRUE, TRUE)
				qdel(produce)
				still_needed--
	if(still_needed)
		say("Thanks. [still_needed] more, please.")
		return
	satisfied(user, "That's all of them. Pleasure doing business!")

/mob/living/carbon/human/colony_npc/customer/prescription
	var/datum/reagent/wanted

/mob/living/carbon/human/colony_npc/customer/prescription/set_request()
	wanted = pick(
		/datum/reagent/medicine/bicaridine,
		/datum/reagent/medicine/kelotane,
		/datum/reagent/medicine/inaprovaline,
		/datum/reagent/medicine/tramadol,
		/datum/reagent/medicine/dylovene,
	)
	request = "I've run out of my prescription. I need [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	pay = MEDICINE_PAY
	pay_reason = "filling a prescription"

/mob/living/carbon/human/colony_npc/customer/prescription/check_item(obj/item/I)
	if(istype(I, /obj/item/reagent_containers/hypospray) || !I.reagents?.has_reagent(wanted, MEDICINE_ORDER))
		return "My prescription says [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	return null

/mob/living/carbon/human/colony_npc/customer/troubled
	/// How much each person has talked with them.
	var/list/talks = list()
	COOLDOWN_DECLARE(next_reply)

/mob/living/carbon/human/colony_npc/customer/troubled/set_request()
	request = "I'm having a rough time, and I could do with somebody to talk to. Could someone come and sit with me?"
	pay = TALK_PAY
	pay_reason = "keeping someone company"

/mob/living/carbon/human/colony_npc/customer/troubled/check_item(obj/item/I)
	return "That's kind, but I'd just like to talk."

/mob/living/carbon/human/colony_npc/customer/troubled/Hear(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode)
	. = ..()
	var/mob/living/carbon/human/friend = speaker
	if(leaving || radio_freq || !istype(friend) || !friend.ckey || get_dist(src, friend) > 3 || length(raw_message) < 8 || !COOLDOWN_FINISHED(src, next_reply))
		return
	COOLDOWN_START(src, next_reply, 6 SECONDS)
	talks[friend]++
	addtimer(CALLBACK(src, PROC_REF(reply), friend), 2 SECONDS)

/mob/living/carbon/human/colony_npc/customer/troubled/proc/reply(mob/living/carbon/human/friend)
	if(leaving || stat != CONSCIOUS || QDELETED(friend))
		return
	if(talks[friend] >= TALKS_NEEDED)
		satisfied(friend, "I feel a lot better. Thank you for listening.")
		return
	say(pick("I hadn't thought of it like that.", "It's just hard out here, you know?", "Some days I hear the hive in my sleep.", "My family's a long way from here.", "Go on, I'm listening.", "That helps, it really does."))

/// Needs a letter with their name on it.
/mob/living/carbon/human/colony_npc/customer/applicant/set_request()
	request = "I need a letter of reference to get a new job. Could someone write one? It has to have my name on it, [real_name], and a few good lines about me."
	pay = LETTER_PAY
	pay_reason = "writing a letter of reference"

/mob/living/carbon/human/colony_npc/customer/applicant/check_item(obj/item/I)
	var/obj/item/paper/letter = I
	if(!istype(letter))
		return "I need a letter, on paper."
	var/writing = strip_html(letter.info)
	if(!findtext(writing, real_name))
		return "It doesn't have my name on it. It's [real_name]."
	if(length(writing) < length(real_name) + LETTER_LENGTH)
		return "Could you say a bit more about me than that?"
	return null

/// Wants to hear somebody play an instrument.
/mob/living/carbon/human/colony_npc/customer/music_lover
	var/heard = 0
	var/listen_timer

/mob/living/carbon/human/colony_npc/customer/music_lover/set_request()
	request = "It's far too quiet out here. Can anyone play an instrument? I'll pay for a minute of live music."
	pay = MUSIC_PAY
	pay_reason = "playing music"
	listen_timer = addtimer(CALLBACK(src, PROC_REF(listen)), 5 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)

/mob/living/carbon/human/colony_npc/customer/music_lover/Destroy()
	deltimer(listen_timer)
	return ..()

/mob/living/carbon/human/colony_npc/customer/music_lover/check_item(obj/item/I)
	return "That's kind, but I'd rather hear some music."

/mob/living/carbon/human/colony_npc/customer/music_lover/proc/listen()
	if(leaving || stat != CONSCIOUS)
		return
	for(var/datum/song/song AS in SSinstruments.songs)
		var/mob/living/musician = song.user_playing
		if(!song.playing || !istype(musician) || !musician.ckey || musician.z != z || get_dist(src, musician) > 7)
			continue
		if(!heard)
			say("Oh, I love this one!")
		heard += 5 SECONDS
		if(heard >= MUSIC_TIME)
			satisfied(musician, "Bravo! That made my day.")
		return

// ---- Parcels ----

/// Waits for a parcel that turned up somewhere else.
/mob/living/carbon/human/colony_npc/customer/addressee
	var/obj/item/colony_parcel/parcel

/mob/living/carbon/human/colony_npc/customer/addressee/set_request(turf/other_spot)
	var/turf/drop_point = other_spot || loc
	parcel = new(drop_point, src)
	pay = round(PARCEL_PAY + get_dist(src, drop_point) * PARCEL_PAY_PER_TILE)
	pay_reason = "delivering a parcel"
	request = "My parcel was dropped off at [get_area_name(drop_point)] ([drop_point.x], [drop_point.y]) by mistake. [pay]c to whoever brings it to me."

/mob/living/carbon/human/colony_npc/customer/addressee/Destroy()
	QDEL_NULL(parcel)
	return ..()

/mob/living/carbon/human/colony_npc/customer/addressee/check_item(obj/item/I)
	return I == parcel ? null : "That isn't my parcel."

/obj/item/colony_parcel
	name = "parcel"
	desc = "A brown paper parcel."
	icon = 'ntf_modular/icons/obj/colony_jobs.dmi'
	icon_state = "parcel"
	w_class = WEIGHT_CLASS_BULKY
	var/mob/living/carbon/human/colony_npc/customer/addressee/addressee

/obj/item/colony_parcel/Initialize(mapload, new_addressee)
	. = ..()
	addressee = new_addressee
	if(addressee)
		name = "parcel for [addressee.real_name]"
		desc = "A brown paper parcel, addressed to [addressee.real_name] at [get_area_name(addressee)] ([addressee.x], [addressee.y])."
	mark_colony_job(src, "supply")

/obj/item/colony_parcel/Destroy()
	if(addressee?.parcel == src)
		addressee.parcel = null
	addressee = null
	return ..()

// ---- Chores ----

/obj/structure/maintenance_fault/chore
	/// If set, any of these will do instead of a tool or material.
	var/list/fix_items

/obj/structure/maintenance_fault/chore/Initialize(mapload)
	. = ..()
	SScolony_jobs.faults -= src
	SScolony_jobs.chores += src

/obj/structure/maintenance_fault/chore/Destroy()
	SScolony_jobs.chores -= src
	return ..()

/// Does the job and pays for it, whoever they are.
/obj/structure/maintenance_fault/chore/proc/finish(mob/living/user)
	user.visible_message(span_notice("[user] finishes with [src]."))
	pay_colony_job(user, pay, repair_name)
	qdel(src)

/obj/structure/maintenance_fault/chore/attackby(obj/item/I, mob/living/user, params)
	if(!length(fix_items))
		return ..()
	for(var/item_type in fix_items)
		if(!istype(I, item_type))
			continue
		if(!user.do_actions && do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD) && !QDELETED(src))
			finish(user)
		return TRUE
	return ..()

/obj/structure/maintenance_fault/chore/mess
	name = "filthy mess"
	desc = "Nobody wants to know what this was. A mop, soap, a rag or space cleaner would shift it."
	icon = 'icons/effects/blood.dmi'
	icon_state = "vomit_1"
	layer = LOW_OBJ_LAYER
	pay = MESS_PAY
	repair_name = "cleaning up a mess"
	fix_items = list(/obj/item/tool/mop, /obj/item/tool/soap, /obj/item/reagent_containers/glass/rag, /obj/item/reagent_containers/spray/cleaner)

/obj/structure/maintenance_fault/chore/mess/Initialize(mapload)
	. = ..()
	icon_state = "vomit_[rand(1, 4)]"

/obj/structure/maintenance_fault/chore/robot
	name = "broken service robot"
	desc = "It twitches, beeps sadly and goes nowhere."
	icon = 'icons/obj/aibots.dmi'
	icon_state = "cleanbot0"
	pay = ROBOT_PAY
	repair_name = "repairing a service robot"
	/// What's left to do, in order.
	var/list/steps = list(TOOL_SCREWDRIVER, TOOL_WIRECUTTER, TOOL_MULTITOOL, TOOL_WRENCH)

/obj/structure/maintenance_fault/chore/robot/examine(mob/user)
	. = ..()
	switch(steps[1])
		if(TOOL_SCREWDRIVER)
			. += span_notice("Its panel needs unscrewing.")
		if(TOOL_WIRECUTTER)
			. += span_notice("The burnt wires need cutting out.")
		if(TOOL_MULTITOOL)
			. += span_notice("Its controller needs resetting with a multitool.")
		if(TOOL_WRENCH)
			. += span_notice("Its wheels need tightening with a wrench.")

/obj/structure/maintenance_fault/chore/robot/attackby(obj/item/I, mob/living/user, params)
	if(I.tool_behaviour != steps[1])
		return ..()
	if(user.do_actions)
		return TRUE
	I.play_tool_sound(src)
	if(!do_after(user, repair_time(user, 3 SECONDS), NONE, src, BUSY_ICON_BUILD) || QDELETED(src))
		return TRUE
	steps.Cut(1, 2)
	if(length(steps))
		balloon_alert(user, "[length(steps)] step\s left")
		return TRUE
	playsound(src, 'sound/machines/ping.ogg', 25)
	finish(user)
	return TRUE

/obj/structure/maintenance_fault/chore/reading
	name = "strange reading"
	desc = "The air shimmers here, and electronics act up. The colony's scientists would pay for a study. Hold a multitool, a health analyzer or a motion detector to it for a while."
	icon_state = "shieldsparkles"
	alpha = 160
	pay = READING_PAY
	repair_name = "studying a strange reading"

/obj/structure/maintenance_fault/chore/reading/attackby(obj/item/I, mob/living/user, params)
	if(I.tool_behaviour != TOOL_MULTITOOL && !istype(I, /obj/item/healthanalyzer) && !istype(I, /obj/item/attachable/motiondetector))
		return ..()
	if(user.do_actions)
		return TRUE
	balloon_alert(user, "recording...")
	var/study_time = user.skills.getRating(SKILL_MEDICAL) >= SKILL_MEDICAL_PRACTICED || is_trained_repairer(user) ? 12 SECONDS : 25 SECONDS
	if(do_after(user, study_time, NONE, src, BUSY_ICON_GENERIC) && !QDELETED(src))
		finish(user)
	return TRUE

/obj/structure/maintenance_fault/chore/checkpoint
	name = "patrol checkpoint"
	desc = "A tag for guards to scan on their rounds. Only people with police training can check in."
	icon = 'ntf_modular/icons/obj/colony_jobs.dmi'
	icon_state = "checkpoint"
	pay = PATROL_PAY
	repair_name = "patrolling the colony"

/obj/structure/maintenance_fault/chore/checkpoint/attack_hand(mob/living/user)
	. = ..()
	if(. || user.do_actions)
		return
	if(user.skills.getRating(SKILL_POLICE) < SKILL_POLICE_FLASH)
		balloon_alert(user, "guards only")
		return
	if(do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC) && !QDELETED(src))
		finish(user)
	return TRUE

/// Something old under the ground. Dug up with a shovel, slowly.
/obj/structure/maintenance_fault/chore/dig_site
	name = "dig site"
	desc = "Stakes and string mark out a patch of ground. Something old is buried here, and the museum pays for it. Dig it up with a shovel, carefully."
	icon = 'ntf_modular/icons/obj/colony_jobs.dmi'
	icon_state = "dig_site"
	layer = LOW_OBJ_LAYER
	pay = DIG_PAY
	repair_name = "digging up a relic"
	var/layers_left = 3

/obj/structure/maintenance_fault/chore/dig_site/examine(mob/user)
	. = ..()
	. += span_notice("[layers_left] layer\s of soil to go.")

/obj/structure/maintenance_fault/chore/dig_site/attackby(obj/item/I, mob/living/user, params)
	var/obj/item/tool/shovel/shovel = I
	if(!istype(shovel))
		return ..()
	if(shovel.folded || user.do_actions)
		return TRUE
	while(layers_left)
		playsound(src, SFX_RUSTLE, 25, TRUE)
		if(!do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD) || QDELETED(src))
			return TRUE
		layers_left--
		if(layers_left)
			balloon_alert(user, "[layers_left] layer\s left")
	finish(user)
	return TRUE

#undef MAX_CUSTOMERS
#undef MAX_CHORES
#undef CUSTOMER_PATIENCE
#undef MEAL_PAY
#undef DRINK_PAY
#undef PRODUCE_PAY
#undef MEDICINE_PAY
#undef TALK_PAY
#undef PARCEL_PAY
#undef PARCEL_PAY_PER_TILE
#undef MESS_PAY
#undef ROBOT_PAY
#undef READING_PAY
#undef PATROL_PAY
#undef LETTER_PAY
#undef MUSIC_PAY
#undef DIG_PAY
#undef LETTER_LENGTH
#undef MUSIC_TIME
#undef DRINK_ORDER
#undef MEDICINE_ORDER
#undef TALKS_NEEDED
