/*
 * Work for the colonists and other non-combat roles that aren't medics, miners or engineers. It turns up indoors.
 * - Customers ask for something and wait: a hot meal (chefs), a mixed drink (bartenders), produce (botanists),
 *   medicine (pharmacists and doctors) or a little comfort (chaplains and morale officers).
 * - Buyers with a bounty on ore or logs (office workers, liaisons and salesmen, who can get them from miners and loggers).
 * - Music to play for a crowd of real people (guitarists, bartenders).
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
#define COMFORT_PAY 50
#define PARCEL_PAY 40
/// Added to PARCEL_PAY for every tile between the parcel and the person waiting for it.
#define PARCEL_PAY_PER_TILE 0.5
#define MESS_PAY 25
#define ROBOT_PAY 100
#define READING_PAY 80
#define PATROL_PAY 40
#define MUSIC_PAY 70
#define DIG_PAY 80
/// How long a music lover listens before they pay.
#define MUSIC_TIME (60 SECONDS)
#define DRINK_ORDER 10
#define MEDICINE_ORDER 10
/// How much of a warm drink is comforting.
#define COMFORT_DRINK 5

/datum/controller/subsystem/colony_jobs
	var/list/customers = list()
	var/list/chores = list()

/// TRUE for an indoor floor that nothing is standing on. Some maps only give their rooms a ceiling, and never say that they're indoors.
/proc/can_have_indoor_job(turf/candidate)
	var/area/candidate_area = candidate.loc
	if(!istype(candidate, /turf/open/floor) || istype(candidate, /turf/open/floor/plating/ground) || candidate_area.ceiling >= CEILING_UNDERGROUND)
		return FALSE
	if(candidate_area.outside && candidate_area.ceiling == CEILING_NONE)
		return FALSE
	return !(locate(/obj/structure) in candidate) && !(locate(/obj/machinery) in candidate) && !(locate(/mob/living) in candidate)

/datum/controller/subsystem/colony_jobs/proc/find_indoor_turf()
	return find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_indoor_job)), attempts = 1500)

/datum/controller/subsystem/colony_jobs/proc/make_civilian_work()
	/* eh we got portal things...
	if(prob(35) && length(customers) < MAX_CUSTOMERS)
		var/turf/spot = find_indoor_turf()
		if(spot)
			var/customer_type = pick(subtypesof(/mob/living/carbon/human/colony_customer))
			new customer_type(spot, find_indoor_turf())
	*/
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

// ---- Customers ----

/// Says something, walks away (from something, if given) and disappears.
/mob/living/proc/leave_colony(line, atom/away_from)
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

/// Just clothes and an ID, so there's nothing worth robbing them for.
/datum/outfit/colony_customer
	name = "Colony Customer"
	w_uniform = /obj/item/clothing/under/colonist
	shoes = /obj/item/clothing/shoes/marine/clf

/datum/outfit/colony_customer/office
	name = "Colony Customer (Office)"
	w_uniform = /obj/item/clothing/under/liaison_suit

/datum/outfit/colony_customer/smart
	name = "Colony Customer (Smart)"
	w_uniform = /obj/item/clothing/under/lawyer/purpsuit
	wear_suit = /obj/item/clothing/suit/storage/lawyer/purpjacket

/datum/outfit/colony_customer/shopkeeper
	name = "Colony Customer (Shopkeeper)"
	w_uniform = /obj/item/clothing/under/rank/bartender

/datum/outfit/colony_customer/chaplain
	name = "Colony Customer (Chaplain)"
	w_uniform = /obj/item/clothing/under/rank/chaplain

/// Turns up wanting something, pays whoever brings it, and leaves.
/mob/living/carbon/human/colony_customer
	is_colony_npc = TRUE
	/// What it says on their ID.
	var/occupation = "colonist"
	var/outfit = /datum/outfit/colony_customer
	/// What they ask for, over the radio and when examined.
	var/request
	var/pay = 0
	var/pay_reason
	var/leave_timer
	var/leaving = FALSE

/mob/living/carbon/human/colony_customer/Initialize(mapload, turf/other_spot)
	. = ..()
	SScolony_jobs.customers += src
	faction = FACTION_NEUTRAL
	randomize_species_and_appearance()
	ASYNC
		after_spawn(other_spot)

/mob/living/carbon/human/colony_customer/proc/after_spawn(turf/other_spot)
	equipOutfit(outfit)
	var/obj/item/card/id/card = new(src)
	card.registered_name = real_name
	card.assignment = capitalize(occupation)
	card.update_label()
	equip_to_slot_or_del(card, SLOT_WEAR_ID)
	name = get_visible_name()
	set_request(other_spot)
	mark_colony_job(src, "private")
	colony_radio(real_name, "[request] I'm at [get_area_name(src)] ([x], [y]), paying [pay]c.", loc)
	leave_timer = addtimer(CALLBACK(src, PROC_REF(give_up)), CUSTOMER_PATIENCE, TIMER_STOPPABLE)

/mob/living/carbon/human/colony_customer/Destroy()
	SScolony_jobs.customers -= src
	deltimer(leave_timer)
	return ..()

/// They stay where they are, so the weather doesn't hurt them.
/mob/living/carbon/human/colony_customer/handle_environment()
	return

/mob/living/carbon/human/colony_customer/on_death()
	. = ..()
	leaving = TRUE
	deltimer(leave_timer)
	SScolony_jobs.customers -= src
	SSminimaps.remove_marker(src)

/mob/living/carbon/human/colony_customer/get_export_value()
	return list(0, 0)

/mob/living/carbon/human/colony_customer/examine(mob/user)
	. = ..()
	if(!leaving)
		. += span_notice("They're waiting for something: \"[request]\" They pay [pay]c.")

/// Picks what they want, and what they pay. other_spot is another free indoor turf, for jobs that need one.
/mob/living/carbon/human/colony_customer/proc/set_request(turf/other_spot)
	return

/mob/living/carbon/human/colony_customer/proc/give_up()
	if(leaving)
		return
	leaving = TRUE
	SSminimaps.remove_marker(src)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/mob/living, leave_colony), "I can't wait any longer. Never mind.")

/// Pays whoever helped, and leaves.
/mob/living/carbon/human/colony_customer/proc/satisfied(mob/living/helper, line)
	if(leaving)
		return FALSE
	leaving = TRUE
	SSminimaps.remove_marker(src)
	pay_colony_job(helper, pay, pay_reason)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/mob/living, leave_colony), line, helper)
	return TRUE

/mob/living/carbon/human/colony_customer/attackby(obj/item/I, mob/living/user, params)
	if(leaving || stat != CONSCIOUS || user.a_intent == INTENT_HARM)
		return ..()
	var/problem = check_item(I)
	if(problem)
		if(health < maxHealth) // It may be meant to treat them.
			return ..()
		say(problem)
		return TRUE
	take_item(I, user)
	return TRUE

/// Null if this is what they want, or else what they say about it.
/mob/living/carbon/human/colony_customer/proc/check_item(obj/item/I)
	return "That's not what I asked for."

/mob/living/carbon/human/colony_customer/proc/take_item(obj/item/I, mob/living/user)
	if(!user.temporarilyRemoveItemFromInventory(I))
		return
	qdel(I)
	satisfied(user, "Just what I needed. Thank you!")

/mob/living/carbon/human/colony_customer/meal
	occupation = "labourer"

/mob/living/carbon/human/colony_customer/meal/set_request()
	request = "I've just come off shift and I'm starving. Could someone bring me a cooked meal? Nothing out of a packet."
	pay = MEAL_PAY
	pay_reason = "a cooked meal"

/mob/living/carbon/human/colony_customer/meal/check_item(obj/item/I)
	if(!istype(I, /obj/item/reagent_containers/food/snacks) || istype(I, /obj/item/reagent_containers/food/snacks/grown))
		return "I was hoping for a cooked meal."
	var/obj/item/reagent_containers/food/snacks/meal = I
	if(meal.package || meal.trash == /obj/item/trash/mre || !meal.reagents?.has_reagent(/datum/reagent/consumable/nutriment, 4))
		return "That won't fill me up."
	return null

/mob/living/carbon/human/colony_customer/drink
	occupation = "salesperson"
	outfit = /datum/outfit/colony_customer/smart
	var/datum/reagent/wanted

/mob/living/carbon/human/colony_customer/drink/set_request()
	wanted = pick(
		/datum/reagent/consumable/ethanol/gintonic,
		/datum/reagent/consumable/ethanol/whiskey_cola,
		/datum/reagent/consumable/ethanol/screwdrivercocktail,
		/datum/reagent/consumable/ethanol/bloody_mary,
		/datum/reagent/consumable/ethanol/martini,
		/datum/reagent/consumable/ethanol/cuba_libre,
	)
	request = "I could murder a [initial(wanted.name)]. A proper one, at least [DRINK_ORDER] units."
	pay = DRINK_PAY
	pay_reason = "mixing a drink"

/mob/living/carbon/human/colony_customer/drink/check_item(obj/item/I)
	if(!I.reagents?.has_reagent(wanted, DRINK_ORDER))
		return "I asked for [initial(wanted.name)], at least [DRINK_ORDER] units."
	return null

/// Has a bounty on several of one thing. Takes them one at a time, or out of a bag.
/mob/living/carbon/human/colony_customer/buyer
	occupation = "trader"
	outfit = /datum/outfit/colony_customer/office
	var/obj/item/wanted
	/// What it's called, for more than one.
	var/wanted_name
	var/still_needed = 5

/mob/living/carbon/human/colony_customer/buyer/set_request()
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
	request = "Buying [still_needed] [wanted_name]. Fetch them yourself, or make a deal with someone who does."

/mob/living/carbon/human/colony_customer/buyer/check_item(obj/item/I)
	if(istype(I, wanted) || (istype(I, /obj/item/storage) && (locate(wanted) in I)))
		return null
	return "I still need [still_needed] [wanted_name]."

/mob/living/carbon/human/colony_customer/buyer/take_item(obj/item/I, mob/living/user)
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
		say("Great, [still_needed] to go.")
		return
	satisfied(user, "That's everything. Pleasure doing business.")

/mob/living/carbon/human/colony_customer/buyer/grocer
	occupation = "shopkeeper"
	outfit = /datum/outfit/colony_customer/shopkeeper

/mob/living/carbon/human/colony_customer/buyer/grocer/set_request()
	wanted = pick(
		/obj/item/reagent_containers/food/snacks/grown/tomato,
		/obj/item/reagent_containers/food/snacks/grown/potato,
		/obj/item/reagent_containers/food/snacks/grown/corn,
		/obj/item/reagent_containers/food/snacks/grown/carrot,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/wheat,
	)
	wanted_name = "fresh [initial(wanted.name)]s"
	request = "My shop's run out of stock. I need [still_needed] [wanted_name], loose or in a plant bag."
	pay = PRODUCE_PAY
	pay_reason = "a delivery of fresh produce"

/mob/living/carbon/human/colony_customer/medicine
	occupation = "clerk"
	outfit = /datum/outfit/colony_customer/office
	var/datum/reagent/wanted

/mob/living/carbon/human/colony_customer/medicine/set_request()
	wanted = pick(
		/datum/reagent/medicine/bicaridine,
		/datum/reagent/medicine/kelotane,
		/datum/reagent/medicine/inaprovaline,
		/datum/reagent/medicine/tramadol,
		/datum/reagent/medicine/dylovene,
	)
	request = "I need a prescription filled: [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	pay = MEDICINE_PAY
	pay_reason = "filling a prescription"

/mob/living/carbon/human/colony_customer/medicine/check_item(obj/item/I)
	if(istype(I, /obj/item/reagent_containers/hypospray) || !I.reagents?.has_reagent(wanted, MEDICINE_ORDER))
		return "The prescription says [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	return null

/mob/living/carbon/human/colony_customer/comfort
	occupation = "welfare officer"
	outfit = /datum/outfit/colony_customer/chaplain

/mob/living/carbon/human/colony_customer/comfort/set_request()
	request = "Someone here has had a rotten day. Could you bring a warm drink, a bedsheet or a snack for them?"
	pay = COMFORT_PAY
	pay_reason = "a care package"

/mob/living/carbon/human/colony_customer/comfort/check_item(obj/item/I)
	if(istype(I, /obj/item/bedsheet) || istype(I, /obj/item/reagent_containers/food/snacks))
		return null
	for(var/datum/reagent/consumable/drink in I.reagents?.reagent_list)
		if(drink.adj_temp > 0 && drink.volume >= COMFORT_DRINK)
			return null
	return "A warm drink, a bedsheet or a snack would do more good."

/mob/living/carbon/human/colony_customer/music
	occupation = "music critic"
	outfit = /datum/outfit/colony_customer/smart
	var/heard = 0
	var/listen_timer
	COOLDOWN_DECLARE(audience_reminder)

/mob/living/carbon/human/colony_customer/music/set_request()
	request = "I'm looking for live music. Play me an instrument for a minute, with at least one other person listening."
	pay = MUSIC_PAY
	pay_reason = "playing music"
	listen_timer = addtimer(CALLBACK(src, PROC_REF(listen)), 5 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)

/mob/living/carbon/human/colony_customer/music/Destroy()
	deltimer(listen_timer)
	return ..()

/mob/living/carbon/human/colony_customer/music/check_item(obj/item/I)
	return "I'm only here for the music."

/// TRUE if another player is close enough to enjoy the music.
/mob/living/carbon/human/colony_customer/music/proc/has_audience(mob/living/musician)
	for(var/mob/living/listener in range(7, musician))
		if(listener != musician && listener.ckey && listener.stat == CONSCIOUS)
			return TRUE
	return FALSE

/mob/living/carbon/human/colony_customer/music/proc/listen()
	if(leaving || stat != CONSCIOUS)
		return
	for(var/datum/song/song AS in SSinstruments.songs)
		var/mob/living/musician = song.user_playing
		if(!song.playing || !istype(musician) || !musician.ckey || musician.z != z || get_dist(src, musician) > 7)
			continue
		if(!has_audience(musician))
			if(COOLDOWN_FINISHED(src, audience_reminder))
				COOLDOWN_START(src, audience_reminder, 30 SECONDS)
				say("It's no good without a crowd. Get someone else to listen.")
			continue
		if(!heard)
			say("Oh, this is nice. Keep going.")
		heard += 5 SECONDS
		if(heard >= MUSIC_TIME)
			satisfied(musician, "Wonderful! That was worth the trip.")
		return

// ---- Parcels ----

/// Lost a parcel somewhere else.
/mob/living/carbon/human/colony_customer/parcel
	occupation = "courier"
	var/obj/item/colony_parcel/parcel

/mob/living/carbon/human/colony_customer/parcel/set_request(turf/other_spot)
	var/turf/drop_point = other_spot || loc
	parcel = new(drop_point, src)
	pay = round(PARCEL_PAY + get_dist(src, drop_point) * PARCEL_PAY_PER_TILE)
	pay_reason = "delivering a parcel"
	request = "I dropped a parcel at [get_area_name(drop_point)] ([drop_point.x], [drop_point.y]). Please bring it to me."

/mob/living/carbon/human/colony_customer/parcel/Destroy()
	QDEL_NULL(parcel)
	return ..()

/mob/living/carbon/human/colony_customer/parcel/check_item(obj/item/I)
	return I == parcel ? null : "That isn't the parcel I dropped."

/obj/item/colony_parcel
	name = "parcel"
	desc = "A brown paper parcel."
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "parcel"
	w_class = WEIGHT_CLASS_BULKY
	var/mob/living/carbon/human/colony_customer/parcel/addressee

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
	sends_drone = FALSE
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
	desc = "A mop, soap, a rag or space cleaner would shift it."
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
	desc = "It twitches and beeps, but goes nowhere."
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
	desc = "The air shimmers here. A multitool, a health analyzer or a motion detector could record it."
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
	desc = "Security and CMB check in here on their rounds. It takes police training."
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "checkpoint"
	pay = PATROL_PAY
	repair_name = "patrolling the colony"

/obj/structure/maintenance_fault/chore/checkpoint/interact(mob/living/user)
	if(user.do_actions)
		return
	if(user.skills.getRating(SKILL_POLICE) < SKILL_POLICE_FLASH)
		balloon_alert(user, "police only")
		return
	if(do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC) && !QDELETED(src))
		finish(user)
	return TRUE

/obj/structure/maintenance_fault/chore/dig_site
	name = "dig site"
	desc = "Something old is buried here. It can be dug up with a shovel."
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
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
#undef COMFORT_PAY
#undef PARCEL_PAY
#undef PARCEL_PAY_PER_TILE
#undef MESS_PAY
#undef ROBOT_PAY
#undef READING_PAY
#undef PATROL_PAY
#undef MUSIC_PAY
#undef DIG_PAY
#undef MUSIC_TIME
#undef DRINK_ORDER
#undef MEDICINE_ORDER
#undef COMFORT_DRINK
