/*
 * Drones that Colony Works sends to collect things, or to have something done. One turns up indoors, says what it's after and waits a while.
 * They're the paid work for cooks, bartenders, botanists, pharmacists, doctors, chaplains, salespeople, liaisons, office workers and musicians.
 * Anyone can do any of it.
 */

#define MAX_COURIERS 4
#define COURIER_CHANCE 35
#define COURIER_PATIENCE (20 MINUTES)
#define MEAL_PAY 80
#define DRINK_PAY 70
#define PRODUCE_PAY 80
#define MEDICINE_PAY 90
#define COMFORT_PAY 50
#define SURVEY_PAY 90
#define MUSIC_PAY 70
#define PARCEL_PAY 40
/// Added to PARCEL_PAY for every tile between the parcel and the drone.
#define PARCEL_PAY_PER_TILE 0.5
#define DRINK_ORDER 10
#define MEDICINE_ORDER 10
/// How much of a warm drink is comforting.
#define COMFORT_DRINK 5
/// How long it has to hear music for.
#define MUSIC_TIME (60 SECONDS)
#define SURVEY_ANSWERS 3

/datum/controller/subsystem/colony_jobs
	var/list/couriers = list()

/datum/controller/subsystem/colony_jobs/proc/make_courier_work()
	if(!prob(COURIER_CHANCE) || length(couriers) >= MAX_COURIERS)
		return
	var/turf/spot = find_indoor_turf()
	if(!spot)
		return
	var/courier_type = pick(subtypesof(/obj/structure/job_drone/courier))
	new courier_type(null, null, spot, find_indoor_turf())

/obj/structure/job_drone/courier
	name = "courier UGV"
	desc = "A small unmanned ground vehicle with a claw arm and a cargo hatch, sent by Colony Works."
	color = list(0.6,0,0, 0,1.3,0, 0,0,2) // Blue, so it isn't taken for one at a repair job.
	/// What the job board calls it.
	var/job_title = "Order"
	/// What it's after, on the job board and when examined.
	var/request
	var/pay = 0
	var/pay_reason
	var/leave_timer

/obj/structure/job_drone/courier/Initialize(mapload, obj/structure/new_job, turf/spot, turf/other_spot)
	set_request(spot, other_spot)
	. = ..()
	SScolony_jobs.job_drones -= src // Those are for repairs.
	if(spot && is_mainship_level(spot.z))
		SScolony_jobs.ship_work += src
	else
		SScolony_jobs.couriers += src

/obj/structure/job_drone/courier/Destroy()
	SScolony_jobs.couriers -= src
	SScolony_jobs.ship_work -= src
	deltimer(leave_timer)
	return ..()

/// Picks what it wants, and what it pays. other_spot is another free indoor turf, if there is one.
/obj/structure/job_drone/courier/proc/set_request(turf/spot, turf/other_spot)
	return

/obj/structure/job_drone/courier/is_needed()
	return TRUE

/obj/structure/job_drone/courier/arrive(turf/spot)
	. = ..()
	post_colony_job(src, job_title, JOB_ORDER, request, pay, world.time + COURIER_PATIENCE)
	leave_timer = addtimer(CALLBACK(src, PROC_REF(give_up)), COURIER_PATIENCE, TIMER_STOPPABLE)

/obj/structure/job_drone/courier/job_line()
	return "[request] It pays [pay]c."

/obj/structure/job_drone/courier/examine(mob/user)
	. = ..()
	if(!leaving)
		. += span_notice("Its screen reads: \"[job_line()]\"")

/obj/structure/job_drone/courier/interact(mob/living/user)
	if(!leaving)
		say(job_line())
	return TRUE

/obj/structure/job_drone/courier/proc/give_up()
	finish("Nobody came. Unit departing.")

/// Pays whoever helped, and leaves.
/obj/structure/job_drone/courier/proc/satisfied(mob/living/helper, line = "Order complete. Thank you for your service.")
	if(leaving)
		return
	pay_colony_job(helper, pay, pay_reason)
	playsound(src, 'sound/machines/ping.ogg', 25)
	finish(line)

/obj/structure/job_drone/courier/proc/finish(line)
	if(leaving)
		return
	leaving = TRUE
	deltimer(leave_timer)
	close_colony_job(src)
	addtimer(CALLBACK(src, PROC_REF(leave), line), 1 SECONDS)

/obj/structure/job_drone/courier/attackby(obj/item/I, mob/living/user, params)
	if(leaving || user.a_intent == INTENT_HARM)
		return ..()
	var/problem = check_item(I)
	if(problem)
		say(problem)
	else
		take_item(I, user)
	return TRUE

/// Null if this is what it wants, or else what it says about it.
/obj/structure/job_drone/courier/proc/check_item(obj/item/I)
	return "Item not on order."

/obj/structure/job_drone/courier/proc/take_item(obj/item/I, mob/living/user)
	if(!user.temporarilyRemoveItemFromInventory(I))
		return
	qdel(I)
	satisfied(user)

// ---- Food and drink ----

/obj/structure/job_drone/courier/meal
	job_title = "Meal wanted"

/obj/structure/job_drone/courier/meal/set_request()
	request = "Collecting one cooked meal for a hungry work crew. Packaged food will be refused."
	pay = MEAL_PAY
	pay_reason = "a cooked meal"

/obj/structure/job_drone/courier/meal/check_item(obj/item/I)
	if(!istype(I, /obj/item/reagent_containers/food/snacks) || istype(I, /obj/item/reagent_containers/food/snacks/grown))
		return "The order is for a cooked meal."
	var/obj/item/reagent_containers/food/snacks/meal = I
	if(meal.package || meal.trash == /obj/item/trash/mre || !meal.reagents?.has_reagent(/datum/reagent/consumable/nutriment, 4))
		return "That won't fill anybody up."
	return null

/obj/structure/job_drone/courier/drink
	job_title = "Drink wanted"
	var/datum/reagent/wanted

/obj/structure/job_drone/courier/drink/set_request()
	wanted = pick(
		/datum/reagent/consumable/ethanol/gintonic,
		/datum/reagent/consumable/ethanol/whiskey_cola,
		/datum/reagent/consumable/ethanol/screwdrivercocktail,
		/datum/reagent/consumable/ethanol/bloody_mary,
		/datum/reagent/consumable/ethanol/martini,
		/datum/reagent/consumable/ethanol/cuba_libre,
	)
	request = "Collecting a drinks order: [initial(wanted.name)], at least [DRINK_ORDER] units."
	pay = DRINK_PAY
	pay_reason = "mixing a drink"

/obj/structure/job_drone/courier/drink/check_item(obj/item/I)
	if(!I.reagents?.has_reagent(wanted, DRINK_ORDER))
		return "The order is for [initial(wanted.name)], at least [DRINK_ORDER] units."
	return null

// ---- Medicine and care ----

/obj/structure/job_drone/courier/medicine
	job_title = "Prescription"
	var/datum/reagent/wanted

/obj/structure/job_drone/courier/medicine/set_request()
	wanted = pick(
		/datum/reagent/medicine/bicaridine,
		/datum/reagent/medicine/kelotane,
		/datum/reagent/medicine/inaprovaline,
		/datum/reagent/medicine/tramadol,
		/datum/reagent/medicine/dylovene,
	)
	request = "Collecting a prescription: [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	pay = MEDICINE_PAY
	pay_reason = "filling a prescription"

/obj/structure/job_drone/courier/medicine/check_item(obj/item/I)
	if(istype(I, /obj/item/reagent_containers/hypospray) || !I.reagents?.has_reagent(wanted, MEDICINE_ORDER))
		return "The prescription says [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	return null

/obj/structure/job_drone/courier/comfort
	job_title = "Comfort for the shelter"

/obj/structure/job_drone/courier/comfort/set_request()
	request = "Collecting for the shelter: a warm drink, a bedsheet or a snack for somebody who's had a rotten day."
	pay = COMFORT_PAY
	pay_reason = "a care package"

/obj/structure/job_drone/courier/comfort/check_item(obj/item/I)
	if(istype(I, /obj/item/bedsheet) || istype(I, /obj/item/reagent_containers/food/snacks))
		return null
	for(var/datum/reagent/consumable/drink in I.reagents?.reagent_list)
		if(drink.adj_temp > 0 && drink.volume >= COMFORT_DRINK)
			return null
	return "The shelter asked for a warm drink, a bedsheet or a snack."

// ---- Goods ----

/// Has a bounty on several of one thing. Takes them one at a time, or out of a bag.
/obj/structure/job_drone/courier/bounty
	job_title = "Bounty"
	var/obj/item/wanted
	/// What it's called, for more than one.
	var/wanted_name
	var/still_needed = 5

/obj/structure/job_drone/courier/bounty/set_request()
	var/static/list/bounties = list(
		/obj/item/ore/coal = list("chunks of carbonaceous rock", 8, 70),
		/obj/item/ore/iron = list("chunks of hematite", 8, 80),
		/obj/item/ore/silver = list("chunks of native silver ore", 5, 110),
		/obj/item/ore/gold = list("chunks of native gold ore", 4, 130),
		/obj/item/grown/log = list("logs", 6, 80),
	)
	wanted = pick(bounties)
	var/list/bounty = bounties[wanted]
	wanted_name = bounty[1]
	still_needed = bounty[2]
	pay = bounty[3]
	pay_reason = "filling a bounty"
	request = "Bounty on [still_needed] [wanted_name]. Fetch them yourself, or make a deal with someone who does."

/obj/structure/job_drone/courier/bounty/examine(mob/user)
	. = ..()
	if(!leaving)
		. += span_notice("[still_needed] to go. It takes them loose, or out of a bag.")

/obj/structure/job_drone/courier/bounty/check_item(obj/item/I)
	if(istype(I, wanted) || (istype(I, /obj/item/storage) && (locate(wanted) in I)))
		return null
	return "This order still needs [still_needed] [wanted_name]."

/obj/structure/job_drone/courier/bounty/take_item(obj/item/I, mob/living/user)
	if(istype(I, wanted))
		if(!user.temporarilyRemoveItemFromInventory(I))
			return
		qdel(I)
		still_needed--
	else
		for(var/obj/item/goods in I)
			if(!still_needed)
				break
			if(istype(goods, wanted))
				I.storage_datum.remove_from_storage(goods, null, user, TRUE, TRUE)
				qdel(goods)
				still_needed--
	if(still_needed)
		say("Accepted. [still_needed] to go.")
		var/datum/colony_job/listing = SScolony_jobs.open_jobs[src]
		listing?.details = "[request] [still_needed] to go."
		return
	satisfied(user)

/obj/structure/job_drone/courier/bounty/produce
	job_title = "Produce wanted"

/obj/structure/job_drone/courier/bounty/produce/set_request()
	wanted = pick(
		/obj/item/reagent_containers/food/snacks/grown/tomato,
		/obj/item/reagent_containers/food/snacks/grown/potato,
		/obj/item/reagent_containers/food/snacks/grown/corn,
		/obj/item/reagent_containers/food/snacks/grown/carrot,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/wheat,
	)
	wanted_name = "fresh [initial(wanted.name)]s"
	request = "Restocking a shop: [still_needed] [wanted_name], loose or in a plant bag."
	pay = PRODUCE_PAY
	pay_reason = "a delivery of fresh produce"

/// Lost a parcel somewhere else.
/obj/structure/job_drone/courier/parcel
	job_title = "Lost parcel"
	var/obj/item/colony_parcel/parcel

/obj/structure/job_drone/courier/parcel/set_request(turf/spot, turf/other_spot)
	var/turf/drop_point = other_spot || spot
	parcel = new(drop_point, src, spot)
	pay = round(PARCEL_PAY + get_dist(spot, drop_point) * PARCEL_PAY_PER_TILE)
	pay_reason = "delivering a parcel"
	request = "This unit lost a parcel at [get_area_name(drop_point)] ([drop_point.x], [drop_point.y]). Please return it."

/obj/structure/job_drone/courier/parcel/Destroy()
	QDEL_NULL(parcel)
	return ..()

/obj/structure/job_drone/courier/parcel/check_item(obj/item/I)
	return I == parcel ? null : "That isn't the lost parcel."

/obj/structure/job_drone/courier/parcel/take_item(obj/item/I, mob/living/user)
	if(!user.temporarilyRemoveItemFromInventory(I))
		return
	parcel = null
	qdel(I)
	satisfied(user)

/obj/item/colony_parcel
	name = "parcel"
	desc = "A brown paper parcel."
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "parcel"
	w_class = WEIGHT_CLASS_BULKY
	var/obj/structure/job_drone/courier/parcel/owner

/obj/item/colony_parcel/Initialize(mapload, new_owner, turf/address)
	. = ..()
	owner = new_owner
	if(address)
		desc = "A brown paper parcel. A courier UGV at [get_area_name(address)] ([address.x], [address.y]) is looking for it."
	mark_colony_job(src, JOB_ORDER)

/obj/item/colony_parcel/Destroy()
	SSminimaps.remove_marker(src)
	if(owner?.parcel == src)
		owner.parcel = null
		if(!QDELETED(owner) && !owner.leaving)
			owner.finish("Parcel destroyed. Unit departing.")
	owner = null
	return ..()

// ---- Music ----

/obj/structure/job_drone/courier/music
	job_title = "Live music wanted"
	var/heard = 0
	var/listen_timer
	COOLDOWN_DECLARE(audience_reminder)

/obj/structure/job_drone/courier/music/set_request()
	request = "Recording live music for the colony's radio hour. Play an instrument next to this unit for a minute, with at least one other person listening."
	pay = MUSIC_PAY
	pay_reason = "playing music"

/obj/structure/job_drone/courier/music/arrive(turf/spot)
	. = ..()
	listen_timer = addtimer(CALLBACK(src, PROC_REF(listen)), 5 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)

/obj/structure/job_drone/courier/music/Destroy()
	deltimer(listen_timer)
	return ..()

/obj/structure/job_drone/courier/music/check_item(obj/item/I)
	return "This unit only collects music."

/// TRUE if another player is close enough to enjoy the music.
/obj/structure/job_drone/courier/music/proc/has_audience(mob/living/musician)
	for(var/mob/living/listener in range(7, musician))
		if(listener != musician && listener.ckey && listener.stat == CONSCIOUS)
			return TRUE
	return FALSE

/obj/structure/job_drone/courier/music/proc/listen()
	if(leaving)
		return
	for(var/datum/song/song AS in SSinstruments.songs)
		var/mob/living/musician = song.user_playing
		if(!song.playing || !istype(musician) || !musician.ckey || musician.z != z || get_dist(src, musician) > 7)
			continue
		if(!has_audience(musician))
			if(COOLDOWN_FINISHED(src, audience_reminder))
				COOLDOWN_START(src, audience_reminder, 30 SECONDS)
				say("No audience detected. Please find somebody to listen.")
			continue
		if(!heard)
			say("Recording.")
		heard += 5 SECONDS
		if(heard >= MUSIC_TIME)
			satisfied(musician, "Recording complete. It will be on the air tonight.")
		return

// ---- Surveys ----

/// Hands out a form that has to be filled in by a few different people.
/obj/structure/job_drone/courier/survey
	job_title = "Colony survey"
	var/question
	var/list/options

/obj/structure/job_drone/courier/survey/set_request()
	var/static/list/questions = list(
		"What does the colony need most?" = list("A clinic", "A school", "A bigger bar"),
		"What worries you most out here?" = list("The aliens", "The armies", "The rent"),
		"Who do you trust to keep the colony safe?" = list("The marshals", "The soldiers", "Nobody"),
		"What should the next supply ship bring?" = list("Food", "Medicine", "Guns"),
	)
	question = pick(questions)
	options = questions[question]
	request = "Colony survey. Take a form from this unit, ask [SURVEY_ANSWERS] people to fill it in, and bring it back."
	pay = SURVEY_PAY
	pay_reason = "running a survey"

/obj/structure/job_drone/courier/survey/interact(mob/living/user)
	. = ..()
	if(leaving || !ishuman(user))
		return
	for(var/obj/item/colony_survey/form in user.GetAllContents())
		if(form.owner == src)
			return
	user.put_in_hands(new /obj/item/colony_survey(loc, src))
	playsound(src, 'sound/items/poster_being_created.ogg', 20, TRUE)

/obj/structure/job_drone/courier/survey/check_item(obj/item/I)
	var/obj/item/colony_survey/form = I
	if(!istype(form) || form.owner != src)
		return "Please return one of this unit's own forms."
	if(length(form.answers) < SURVEY_ANSWERS)
		return "Incomplete. [SURVEY_ANSWERS - length(form.answers)] more answer\s needed."
	return null

/obj/structure/job_drone/courier/survey/take_item(obj/item/colony_survey/form, mob/living/user)
	var/list/votes = list()
	for(var/person in form.answers)
		votes[form.answers[person]]++
	var/winner = options[1]
	for(var/option in options)
		if(votes[option] > votes[winner])
			winner = option
	if(!user.temporarilyRemoveItemFromInventory(form))
		return
	qdel(form)
	satisfied(user, "Survey complete. The most popular answer was: [LOWER_TEXT(winner)].")

/obj/item/colony_survey
	name = "survey form"
	desc = "A form from Colony Works. Hold it out to people to have them fill it in."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "paper_words"
	w_class = WEIGHT_CLASS_TINY
	var/obj/structure/job_drone/courier/survey/owner
	/// Who said what: mind -> answer.
	var/list/answers = list()
	/// Minds that are being asked right now, or didn't want to answer.
	var/list/asked = list()

/obj/item/colony_survey/Initialize(mapload, new_owner)
	. = ..()
	owner = new_owner
	if(owner)
		RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(owner_left))

/obj/item/colony_survey/Destroy()
	owner = null
	return ..()

/obj/item/colony_survey/proc/owner_left()
	SIGNAL_HANDLER
	owner = null

/obj/item/colony_survey/examine(mob/user)
	. = ..()
	if(!owner)
		. += span_notice("The drone it came from has left, so it's only good for the bin.")
		return
	. += "The question is: \"[owner.question]\""
	. += span_notice("[length(answers)] of [SURVEY_ANSWERS] people have answered.")

/obj/item/colony_survey/attack(mob/living/carbon/human/person, mob/living/user)
	if(person == user)
		balloon_alert(user, "ask somebody else!")
		return TRUE
	if(!owner)
		balloon_alert(user, "survey is over!")
		return TRUE
	if(!ishuman(person) || !person.ckey || !person.mind || person.stat != CONSCIOUS)
		balloon_alert(user, "can't answer!")
		return TRUE
	if(length(answers) >= SURVEY_ANSWERS)
		balloon_alert(user, "form is full!")
		return TRUE
	if(person.mind in asked)
		balloon_alert(user, "already asked!")
		return TRUE
	ask(person, user)
	return TRUE

/obj/item/colony_survey/proc/ask(mob/living/carbon/human/person, mob/living/user)
	var/datum/mind/answering = person.mind
	asked += answering
	user.visible_message(span_notice("[user] holds out [src] to [person]."), span_notice("You hold out [src] to [person]."))
	var/answer = tgui_alert(person, owner.question, "Colony survey", owner.options, 60 SECONDS)
	if(QDELETED(src) || QDELETED(person) || !owner || person.mind != answering)
		return
	if(!(answer in owner.options))
		if(!QDELETED(user))
			balloon_alert(user, "no answer")
		return
	if(loc != user || !user.Adjacent(person) || length(answers) >= SURVEY_ANSWERS)
		asked -= answering
		to_chat(person, span_warning("The form is out of reach."))
		return
	answers[answering] = answer
	playsound(src, 'sound/items/write1.ogg', 20, TRUE)
	person.visible_message(span_notice("[person] fills in [src]."), span_notice("You fill in [src]."))

#undef MAX_COURIERS
#undef COURIER_CHANCE
#undef COURIER_PATIENCE
#undef MEAL_PAY
#undef DRINK_PAY
#undef PRODUCE_PAY
#undef MEDICINE_PAY
#undef COMFORT_PAY
#undef SURVEY_PAY
#undef MUSIC_PAY
#undef PARCEL_PAY
#undef PARCEL_PAY_PER_TILE
#undef DRINK_ORDER
#undef MEDICINE_ORDER
#undef COMFORT_DRINK
#undef MUSIC_TIME
#undef SURVEY_ANSWERS
