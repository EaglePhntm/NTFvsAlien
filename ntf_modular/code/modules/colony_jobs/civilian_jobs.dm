/*
 * Work for the colonists and other non-combat roles that aren't medics, miners or engineers. It turns up indoors.
 * - Errand bots call in an order and wait: a hot meal (chefs), a mixed drink (bartenders), produce (botanists),
 *   medicine (pharmacists and doctors) or a little comfort (chaplains and morale officers).
 * - Buyers with a bounty on ore or logs (office workers, liaisons and salesmen, who can get them from miners and loggers).
 * - Music to play for a crowd of real people (guitarists, bartenders).
 * - Old ruins to dig up outdoors (archaeologists).
 * - Parcels to carry to whoever they're addressed to (assistants, salesmen, liaisons).
 * - Messes to clean up (maids), broken service robots (roboticists), strange readings (scientists) and patrols (guards).
 * Anyone can do any of it, except patrols.
 */

#define MAX_ERRAND_BOTS 4
#define MAX_CHORES 5
#define BOT_PATIENCE (20 MINUTES)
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
	var/list/errand_bots = list()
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
	if(prob(35) && length(errand_bots) < MAX_ERRAND_BOTS)
		var/turf/spot = find_indoor_turf()
		if(spot)
			var/bot_type = pick(subtypesof(/mob/living/simple_animal/errand_bot))
			new bot_type(spot, find_indoor_turf())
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

// ---- Errand bots ----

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

/// A robot that turns up with an order, pays whoever fills it, and leaves. The art is from tgstation's restaurant robots.
/mob/living/simple_animal/errand_bot
	name = "errand bot"
	desc = "A robot out on an errand. It runs by itself: nobody is controlling it."
	icon = 'ntf_modular/icons/mob/tourists.dmi'
	icon_state = "british"
	icon_living = "british"
	color = "#c8c8c8"
	health = 150
	maxHealth = 150
	gender = NEUTER
	wander = FALSE
	healable = FALSE
	del_on_death = TRUE
	deathmessage = "falls apart!"
	speak_emote = list("states")
	/// What it asks for, over the radio and when examined.
	var/request
	var/pay = 0
	var/pay_reason
	var/leave_timer
	var/leaving = FALSE

/mob/living/simple_animal/errand_bot/Initialize(mapload, turf/other_spot)
	. = ..()
	SScolony_jobs.errand_bots += src
	name = "[initial(name)] [rand(100, 999)]"
	real_name = name
	faction = FACTION_NEUTRAL
	update_appearance(UPDATE_OVERLAYS)
	set_request(other_spot)
	mark_colony_job(src, "private")
	colony_radio(capitalize(name), "[request] I'm at [get_area_name(src)] ([x], [y]), paying [pay]c.", loc)
	leave_timer = addtimer(CALLBACK(src, PROC_REF(give_up)), BOT_PATIENCE, TIMER_STOPPABLE)

/mob/living/simple_animal/errand_bot/Destroy()
	SScolony_jobs.errand_bots -= src
	deltimer(leave_timer)
	return ..()

/mob/living/simple_animal/errand_bot/update_overlays()
	. = ..()
	. += mutable_appearance(icon, "[icon_state]_features", appearance_flags = RESET_COLOR|KEEP_APART)

/mob/living/simple_animal/errand_bot/on_death()
	new /obj/effect/decal/cleanable/blood/gibs/robot(drop_location())
	return ..()

/mob/living/simple_animal/errand_bot/examine(mob/user)
	. = ..()
	if(!leaving && stat != DEAD)
		. += span_notice("Its screen reads: \"[request]\" It pays [pay]c.")

/// Picks what it wants, and what it pays. other_spot is another free indoor turf, for jobs that need one.
/mob/living/simple_animal/errand_bot/proc/set_request(turf/other_spot)
	return

/mob/living/simple_animal/errand_bot/proc/give_up()
	if(leaving || stat == DEAD)
		return
	leaving = TRUE
	SSminimaps.remove_marker(src)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/mob/living, leave_colony), "Order timed out. Returning to base.")

/// Pays whoever helped, and leaves.
/mob/living/simple_animal/errand_bot/proc/satisfied(mob/living/helper, line)
	if(leaving || stat == DEAD)
		return FALSE
	leaving = TRUE
	SSminimaps.remove_marker(src)
	pay_colony_job(helper, pay, pay_reason)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/mob/living, leave_colony), line, helper)
	return TRUE

/mob/living/simple_animal/errand_bot/attackby(obj/item/I, mob/living/user, params)
	if(leaving || stat == DEAD || user.a_intent == INTENT_HARM)
		return ..()
	var/problem = check_item(I)
	if(problem)
		say(problem)
		return TRUE
	take_item(I, user)
	return TRUE

/// Null if this is what it wants, or else what it says about it.
/mob/living/simple_animal/errand_bot/proc/check_item(obj/item/I)
	return "That isn't part of this order."

/mob/living/simple_animal/errand_bot/proc/take_item(obj/item/I, mob/living/user)
	if(!user.temporarilyRemoveItemFromInventory(I))
		return
	qdel(I)
	satisfied(user, "Order complete. Thank you.")

/mob/living/simple_animal/errand_bot/meal
	name = "catering bot"
	icon_state = "italian"
	icon_living = "italian"
	color = "#e8a05a"

/mob/living/simple_animal/errand_bot/meal/set_request()
	request = "Meal order for a colonist on shift: one cooked dish, nothing out of a packet."
	pay = MEAL_PAY
	pay_reason = "a cooked meal"

/mob/living/simple_animal/errand_bot/meal/check_item(obj/item/I)
	if(!istype(I, /obj/item/reagent_containers/food/snacks) || istype(I, /obj/item/reagent_containers/food/snacks/grown))
		return "This order is for a cooked meal."
	var/obj/item/reagent_containers/food/snacks/meal = I
	if(meal.package || meal.trash == /obj/item/trash/mre || !meal.reagents?.has_reagent(/datum/reagent/consumable/nutriment, 4))
		return "That isn't filling enough for this order."
	return null

/mob/living/simple_animal/errand_bot/drink
	name = "bar bot"
	icon_state = "french"
	icon_living = "french"
	color = "#8fb7e8"
	var/datum/reagent/wanted

/mob/living/simple_animal/errand_bot/drink/set_request()
	wanted = pick(
		/datum/reagent/consumable/ethanol/gintonic,
		/datum/reagent/consumable/ethanol/whiskey_cola,
		/datum/reagent/consumable/ethanol/screwdrivercocktail,
		/datum/reagent/consumable/ethanol/bloody_mary,
		/datum/reagent/consumable/ethanol/martini,
		/datum/reagent/consumable/ethanol/cuba_libre,
	)
	request = "Drink order: at least [DRINK_ORDER] units of [initial(wanted.name)]."
	pay = DRINK_PAY
	pay_reason = "mixing a drink"

/mob/living/simple_animal/errand_bot/drink/check_item(obj/item/I)
	if(!I.reagents?.has_reagent(wanted, DRINK_ORDER))
		return "This order is for [initial(wanted.name)], at least [DRINK_ORDER] units."
	return null

/// Has a bounty on several of one thing. Takes them one at a time, or out of a bag.
/mob/living/simple_animal/errand_bot/buyer
	name = "trade bot"
	icon_state = "british"
	icon_living = "british"
	color = "#d8c45a"
	var/obj/item/wanted
	/// What it's called, for more than one.
	var/wanted_name
	var/still_needed = 5

/mob/living/simple_animal/errand_bot/buyer/set_request()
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

/mob/living/simple_animal/errand_bot/buyer/check_item(obj/item/I)
	if(istype(I, wanted) || (istype(I, /obj/item/storage) && (locate(wanted) in I)))
		return null
	return "This order needs [still_needed] more [wanted_name]."

/mob/living/simple_animal/errand_bot/buyer/take_item(obj/item/I, mob/living/user)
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
		say("Received. [still_needed] to go.")
		return
	satisfied(user, "Order complete. Pleasure doing business.")

/mob/living/simple_animal/errand_bot/buyer/grocer
	name = "grocery bot"
	icon_state = "amerifat"
	icon_living = "amerifat"
	color = "#86c46a"

/mob/living/simple_animal/errand_bot/buyer/grocer/set_request()
	wanted = pick(
		/obj/item/reagent_containers/food/snacks/grown/tomato,
		/obj/item/reagent_containers/food/snacks/grown/potato,
		/obj/item/reagent_containers/food/snacks/grown/corn,
		/obj/item/reagent_containers/food/snacks/grown/carrot,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/wheat,
	)
	wanted_name = "fresh [initial(wanted.name)]s"
	request = "Restocking a shop: [still_needed] [wanted_name] needed. A plant bag is fine."
	pay = PRODUCE_PAY
	pay_reason = "a delivery of fresh produce"

/mob/living/simple_animal/errand_bot/medicine
	name = "pharmacy bot"
	icon_state = "japanese"
	icon_living = "japanese"
	color = "#f0f0f0"
	var/datum/reagent/wanted

/mob/living/simple_animal/errand_bot/medicine/set_request()
	wanted = pick(
		/datum/reagent/medicine/bicaridine,
		/datum/reagent/medicine/kelotane,
		/datum/reagent/medicine/inaprovaline,
		/datum/reagent/medicine/tramadol,
		/datum/reagent/medicine/dylovene,
	)
	request = "Prescription to fill: [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	pay = MEDICINE_PAY
	pay_reason = "filling a prescription"

/mob/living/simple_animal/errand_bot/medicine/check_item(obj/item/I)
	if(istype(I, /obj/item/reagent_containers/hypospray) || !I.reagents?.has_reagent(wanted, MEDICINE_ORDER))
		return "The prescription says [MEDICINE_ORDER] units of [initial(wanted.name)], in a pill or a bottle."
	return null

/mob/living/simple_animal/errand_bot/comfort
	name = "welfare bot"
	icon_state = "amerifat"
	icon_living = "amerifat"
	color = "#e59ac0"

/mob/living/simple_animal/errand_bot/comfort/set_request()
	request = "Care package for a colonist who's had a bad day: a warm drink, a bedsheet or a snack."
	pay = COMFORT_PAY
	pay_reason = "a care package"

/mob/living/simple_animal/errand_bot/comfort/check_item(obj/item/I)
	if(istype(I, /obj/item/bedsheet) || istype(I, /obj/item/reagent_containers/food/snacks))
		return null
	for(var/datum/reagent/consumable/drink in I.reagents?.reagent_list)
		if(drink.adj_temp > 0 && drink.volume >= COMFORT_DRINK)
			return null
	return "A care package needs a warm drink, a bedsheet or a snack."

/mob/living/simple_animal/errand_bot/music
	name = "recording bot"
	icon_state = "mexican"
	icon_living = "mexican"
	color = "#b48be0"
	var/heard = 0
	var/listen_timer
	COOLDOWN_DECLARE(audience_reminder)

/mob/living/simple_animal/errand_bot/music/set_request()
	request = "Recording live music: I need someone to play an instrument for a minute, with at least one other person listening."
	pay = MUSIC_PAY
	pay_reason = "playing music"
	listen_timer = addtimer(CALLBACK(src, PROC_REF(listen)), 5 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)

/mob/living/simple_animal/errand_bot/music/Destroy()
	deltimer(listen_timer)
	return ..()

/mob/living/simple_animal/errand_bot/music/check_item(obj/item/I)
	return "I only record music."

/// TRUE if another player is close enough to enjoy the music.
/mob/living/simple_animal/errand_bot/music/proc/has_audience(mob/living/musician)
	for(var/mob/living/listener in range(7, musician))
		if(listener != musician && listener.ckey && listener.stat == CONSCIOUS)
			return TRUE
	return FALSE

/mob/living/simple_animal/errand_bot/music/proc/listen()
	if(leaving || stat != CONSCIOUS)
		return
	for(var/datum/song/song AS in SSinstruments.songs)
		var/mob/living/musician = song.user_playing
		if(!song.playing || !istype(musician) || !musician.ckey || musician.z != z || get_dist(src, musician) > 7)
			continue
		if(!has_audience(musician))
			if(COOLDOWN_FINISHED(src, audience_reminder))
				COOLDOWN_START(src, audience_reminder, 30 SECONDS)
				say("No audience detected. I need someone else listening.")
			continue
		if(!heard)
			say("Recording.")
		heard += 5 SECONDS
		if(heard >= MUSIC_TIME)
			satisfied(musician, "Recording complete. That was a good one.")
		return

// ---- Parcels ----

/// Lost a parcel somewhere else.
/mob/living/simple_animal/errand_bot/parcel
	name = "courier bot"
	icon_state = "defect"
	icon_living = "defect"
	color = "#c79a6b"
	var/obj/item/colony_parcel/parcel

/mob/living/simple_animal/errand_bot/parcel/set_request(turf/other_spot)
	var/turf/drop_point = other_spot || loc
	parcel = new(drop_point, src)
	pay = round(PARCEL_PAY + get_dist(src, drop_point) * PARCEL_PAY_PER_TILE)
	pay_reason = "delivering a parcel"
	request = "I dropped a parcel at [get_area_name(drop_point)] ([drop_point.x], [drop_point.y]). Please bring it to me."

/mob/living/simple_animal/errand_bot/parcel/Destroy()
	QDEL_NULL(parcel)
	return ..()

/mob/living/simple_animal/errand_bot/parcel/check_item(obj/item/I)
	return I == parcel ? null : "That isn't the parcel I dropped."

/obj/item/colony_parcel
	name = "parcel"
	desc = "A brown paper parcel."
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "parcel"
	w_class = WEIGHT_CLASS_BULKY
	var/mob/living/simple_animal/errand_bot/parcel/addressee

/obj/item/colony_parcel/Initialize(mapload, new_addressee)
	. = ..()
	addressee = new_addressee
	if(addressee)
		name = "parcel for [addressee.name]"
		desc = "A brown paper parcel, addressed to [addressee.name] at [get_area_name(addressee)] ([addressee.x], [addressee.y])."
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
	desc = "Guards check in here on their rounds. It takes police training."
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "checkpoint"
	pay = PATROL_PAY
	repair_name = "patrolling the colony"

/obj/structure/maintenance_fault/chore/checkpoint/interact(mob/living/user)
	if(user.do_actions)
		return
	if(user.skills.getRating(SKILL_POLICE) < SKILL_POLICE_FLASH)
		balloon_alert(user, "guards only")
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

#undef MAX_ERRAND_BOTS
#undef MAX_CHORES
#undef BOT_PATIENCE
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
