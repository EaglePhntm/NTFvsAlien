/**
 * Beekeeping. The bees themselves are in plant_creatures.dm: they fly out of the apiary to visit the plants around it,
 * and what they bring back turns into honeycomb and more bees. They only sting people who annoy them.
 */

#define APIARY_MAX_FRAMES 3
#define APIARY_HONEYCOMB_COST 100
#define APIARY_BEE_COST 50

/// Bees can't get through this
/mob/living/proc/bee_proof()
	return FALSE

/mob/living/carbon/human/bee_proof()
	return isrobot(src) || issynth(src) || (istype(head, /obj/item/clothing/head/bio_hood) && istype(wear_suit, /obj/item/clothing/suit/bio_suit)) || (istype(head, /obj/item/clothing/head/beekeeper_head) && istype(wear_suit, /obj/item/clothing/suit/beekeeper_suit))

/obj/structure/beebox
	name = "apiary"
	desc = "A home for bees. They make honey, and the plants around them do better."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "beebox"
	density = TRUE
	anchored = TRUE
	max_integrity = 100
	resistance_flags = XENO_DAMAGEABLE
	/// Is there a queen in here, and what does her honey have in it?
	var/obj/item/queen_bee/queen
	/// The bees that live here, whether they are home or not
	var/list/mob/living/simple_animal/hostile/bee/bees = list()
	/// Collected by the bees, turns into honeycomb
	var/bee_resources = 0
	var/honeycombs = 0
	/// Bees that have been smoked leave you alone until this time
	var/calm_until = 0

/obj/structure/beebox/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/structure/beebox/Destroy()
	STOP_PROCESSING(SSobj, src)
	QDEL_NULL(queen)
	for(var/mob/living/simple_animal/hostile/bee/bee AS in bees)
		bee.beehome = null
		if(bee.loc == src)
			bee.forceMove(drop_location())
	bees.Cut()
	return ..()

/obj/structure/beebox/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	new /obj/item/stack/sheet/wood(drop_location(), 5)
	for(var/obj/item/honey_frame/frame in src)
		frame.forceMove(drop_location())
	if(queen)
		queen.forceMove(drop_location())
		queen = null
	return ..()

/obj/structure/beebox/proc/get_frames()
	. = list()
	for(var/obj/item/honey_frame/frame in src)
		. += frame

/obj/structure/beebox/proc/get_max_honeycombs()
	return length(get_frames()) * 5

/obj/structure/beebox/proc/get_max_bees()
	return round(get_max_honeycombs() * 0.5)

/// Homeless bees move in with a queen that has the same chemical as they do
/obj/structure/beebox/proc/has_room_for(mob/living/simple_animal/hostile/bee/bee)
	if(istype(bee, /mob/living/simple_animal/hostile/bee/queen))
		return !queen
	return queen && queen.beegent == bee.beegent && length(bees) < get_max_bees()

/obj/structure/beebox/examine(mob/user)
	. = ..()
	if(queen)
		. += span_notice("It is buzzing with activity. [length(bees)] of at most [get_max_bees()] bees live here.")
	else
		. += span_warning("There is no queen bee! There won't bee any honeycomb without a queen!")
	. += span_notice("It has [length(get_frames())] of [APIARY_MAX_FRAMES] honey frames with [honeycombs] honeycomb\s on them, and the bees are [round(bee_resources)]% towards the next one.")
	. += span_notice("Wear a beekeeper's or bio suit, or use a bee smoker before you put your hands in there.")

/obj/structure/beebox/process()
	if(!queen)
		return
	if(bee_resources >= APIARY_HONEYCOMB_COST && honeycombs < get_max_honeycombs())
		bee_resources -= APIARY_HONEYCOMB_COST
		honeycombs++
	if(length(bees) >= get_max_bees())
		return
	// The first one is free, somebody has to start
	if(length(bees) && (bee_resources < APIARY_BEE_COST || !prob(33)))
		return
	if(length(bees))
		bee_resources -= APIARY_BEE_COST
	var/mob/living/simple_animal/hostile/bee/bee = new(src)
	bee.beegent = queen.beegent
	bee.update_bee()
	bee.move_in(src)

/// Everybody in here goes after this person
/obj/structure/beebox/proc/enrage(mob/living/victim)
	if(calm_until > world.time || victim.bee_friendly())
		return
	for(var/mob/living/simple_animal/hostile/bee/bee AS in bees)
		if(bee.loc == src)
			bee.forceMove(drop_location())
		bee.hold_grudge(victim)

/// Returns TRUE if the bees don't let this person do that
/obj/structure/beebox/proc/disturb(mob/living/user)
	if(!queen || calm_until > world.time || user.bee_friendly())
		return FALSE
	visible_message(span_danger("[user] disturbs the bees, and gets stung!"))
	user.apply_damage(5, BRUTE, pick(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
	user.reagents?.add_reagent(/datum/reagent/toxin, 1)
	user.UpdateDamageIcon()
	enrage(user)
	return TRUE

/obj/structure/beebox/attack_hand(mob/living/user)
	. = ..()
	if(. || disturb(user))
		return TRUE
	var/list/options = list()
	if(length(get_frames()))
		options += "Honey frame"
	if(queen)
		options += "Queen bee"
	if(!length(options))
		balloon_alert(user, "empty!")
		return TRUE
	var/choice = tgui_input_list(user, "What do you want to take out?", "Apiary", options)
	if(!choice || QDELETED(src) || !user.Adjacent(src) || user.incapacitated() || disturb(user))
		return TRUE
	if(choice == "Queen bee")
		take_queen(user)
	else
		take_frame(user)
	return TRUE

/obj/structure/beebox/proc/take_queen(mob/user)
	if(!queen)
		return
	var/obj/item/queen_bee/old_queen = queen
	queen = null
	old_queen.forceMove(drop_location())
	user.put_in_hands(old_queen)
	to_chat(user, span_notice("You remove the queen from the apiary."))

/// Takes out a frame, and scrapes the honeycomb off
/obj/structure/beebox/proc/take_frame(mob/user)
	var/list/frames = get_frames()
	if(!length(frames))
		return
	var/obj/item/honey_frame/frame = frames[1]
	frame.forceMove(drop_location())
	user.put_in_hands(frame)
	var/scraped = min(honeycombs, 5)
	honeycombs -= scraped
	for(var/i in 1 to scraped)
		var/obj/item/food/honeycomb/comb = new(drop_location())
		comb.set_reagent(queen?.beegent)
	to_chat(user, span_notice("You take out a frame[scraped ? " and scrape [scraped] honeycomb\s off it" : ""]."))

/obj/structure/beebox/attackby(obj/item/I, mob/user, params)
	if(iswrench(I))
		anchored = !anchored
		I.play_tool_sound(src)
		balloon_alert(user, anchored ? "secured" : "unsecured")
		return TRUE
	if(istype(I, /obj/item/honey_frame))
		if(length(get_frames()) >= APIARY_MAX_FRAMES)
			balloon_alert(user, "no room!")
		else if(!disturb(user) && user.transferItemToLoc(I, src))
			balloon_alert(user, "added")
		return TRUE
	if(istype(I, /obj/item/queen_bee))
		if(queen)
			balloon_alert(user, "already has a queen!")
		else if(user.transferItemToLoc(I, src))
			queen = I
			visible_message(span_notice("[user] sets [I] down inside the apiary, making it her new home."))
		return TRUE
	if(istype(I, /obj/item/bee_smoker))
		var/obj/item/bee_smoker/smoker = I
		smoker.use_on(src, user)
		return TRUE
	enrage(user)
	return ..()

/// Comes with bees
/obj/structure/beebox/premade/Initialize(mapload)
	. = ..()
	queen = new /obj/item/queen_bee(src)
	for(var/i in 1 to APIARY_MAX_FRAMES)
		new /obj/item/honey_frame(src)

/// Nobody knows what is in their honey
/obj/structure/beebox/premade/random
	icon_state = "random_beebox"

/obj/structure/beebox/premade/random/Initialize(mapload)
	. = ..()
	queen.set_reagent(pick(/datum/reagent/consumable/capsaicin, /datum/reagent/consumable/frostoil, /datum/reagent/space_drugs, /datum/reagent/toxin, /datum/reagent/medicine/bicaridine, /datum/reagent/medicine/kelotane, /datum/reagent/medicine/tricordrazine, /datum/reagent/toxin/mindbreaker))

/obj/item/honey_frame
	name = "honey frame"
	desc = "A scaffold for bees to build honeycomb on."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "honey_frame"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/queen_bee
	name = "queen bee"
	desc = "She's the queen of bees, BZZ BZZ! Put her in an apiary. A syringe of something makes her bees put it in their honey."
	icon = 'ntf_modular/icons/mob/bees.dmi'
	icon_state = "queen_item"
	w_class = WEIGHT_CLASS_TINY
	/// What her honey has in it, besides honey
	var/beegent

/obj/item/queen_bee/proc/set_reagent(chemical_type)
	beegent = chemical_type
	var/datum/reagent/chemical = chemical_type
	name = chemical ? "queen bee ([lowertext(initial(chemical.name))])" : initial(name)

/// Lets her fly
/obj/item/queen_bee/attack_self(mob/user)
	. = ..()
	var/mob/living/simple_animal/hostile/bee/queen/bee = new(user.drop_location())
	bee.beegent = beegent
	bee.update_bee()
	user.visible_message(span_notice("[user] lets [src] go."))
	qdel(src)

/obj/item/queen_bee/examine(mob/user)
	. = ..()
	if(beegent)
		var/datum/reagent/chemical = beegent
		. += span_notice("Her honey will have [lowertext(initial(chemical.name))] in it.")

/obj/item/queen_bee/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/reagent_containers/syringe))
		return ..()
	if(I.reagents.has_reagent(/datum/reagent/royal_bee_jelly, 5))
		I.reagents.remove_reagent(/datum/reagent/royal_bee_jelly, 5)
		I.update_appearance()
		var/obj/item/queen_bee/sister = new(drop_location())
		sister.set_reagent(beegent)
		user.visible_message(span_notice("[user] injects [src] with royal bee jelly, causing it to split into two bees, MORE BEES!"))
		return TRUE
	var/datum/reagent/chemical = I.reagents.get_master_reagent()
	if(!chemical || chemical.volume < 5)
		to_chat(user, span_warning("You need at least 5 units of something in there."))
		return TRUE
	if(!chemical.can_synth)
		to_chat(user, span_warning("[chemical.name] can't be used for this."))
		return TRUE
	set_reagent(chemical.type)
	I.reagents.remove_reagent(chemical.type, 5)
	I.update_appearance()
	to_chat(user, span_notice("You feed [chemical.name] to the queen. Her bees will put it in their honey."))
	return TRUE

/obj/item/bee_smoker
	name = "bee smoker"
	desc = "A device which can be used to calm bees. Use it on an apiary before you open it."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "bee_smoker"
	item_flags = NOBLUDGEON
	w_class = WEIGHT_CLASS_SMALL
	var/uses = 20

/obj/item/bee_smoker/examine(mob/user)
	. = ..()
	. += span_notice("It has [uses] puff\s left. Dried or fresh ambrosia and tobacco refill it.")

/obj/item/bee_smoker/proc/use_on(obj/structure/beebox/apiary, mob/user)
	if(uses <= 0)
		balloon_alert(user, "empty!")
		return
	uses--
	apiary.calm_until = world.time + 1 MINUTES
	playsound(src, 'sound/effects/spray2.ogg', 40, TRUE)
	user.visible_message(span_notice("[user] smokes [apiary]."), span_notice("You smoke [apiary], which calms the bees for a minute."))

/obj/item/bee_smoker/attackby(obj/item/I, mob/user, params)
	var/obj/item/reagent_containers/food/snacks/grown/herb = I
	if(!istype(herb) || !(findtext("[I.type]", "ambrosia") || findtext("[I.type]", "tobacco")))
		return ..()
	uses = min(uses + 5, 20)
	balloon_alert(user, "filled up")
	qdel(I)
	return TRUE

/obj/item/food/honeycomb
	name = "honeycomb"
	desc = "A hexagonal mesh of honeycomb."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "honeycomb"
	volume = 20
	list_reagents = list(/datum/reagent/consumable/honey = 5)
	tastes = list("honey" = 1)

/obj/item/food/honeycomb/proc/set_reagent(chemical_type)
	if(!chemical_type)
		return
	var/datum/reagent/chemical = chemical_type
	name = "honeycomb ([lowertext(initial(chemical.name))])"
	reagents.add_reagent(chemical_type, 5, no_react = TRUE)
	var/mutable_appearance/honey = mutable_appearance(icon, "greyscale_honey")
	honey.color = initial(chemical.color)
	add_overlay(honey)

#undef APIARY_MAX_FRAMES
#undef APIARY_BEE_COST
#undef APIARY_HONEYCOMB_COST
