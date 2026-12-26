/// The most gang members the roll makes, over both gangs.
#define MAX_ROLLED_GANGSTERS 4

GLOBAL_LIST_INIT(gangs, list(new /datum/gang/red, new /datum/gang/blue))

/// Two gangs that rob the colony and fight each other over it. Members know each other by name and by their suits.
/datum/gang
	var/name
	/// What its members wear.
	var/datum/outfit/gang_member/outfit
	var/list/datum/mind/members = list()

/datum/gang/New()
	outfit = new outfit

/datum/gang/red
	name = "Costa Family"
	outfit = /datum/outfit/gang_member/red

/datum/gang/blue
	name = "Harbor Street Crew"
	outfit = /datum/outfit/gang_member/blue

/// The gang that needs a new member the most.
/proc/get_smallest_gang()
	var/datum/gang/smallest
	for(var/datum/gang/gang AS in GLOB.gangs)
		if(!smallest || length(gang.members) < length(smallest.members))
			smallest = gang
	return smallest

/// A gangster's clothes and gun, for people who arrive wearing them. Colonists who are in a gang start with the same things in a bag.
/datum/outfit/gang_member
	name = "Gang Member"
	w_uniform = /obj/item/clothing/under/suit_jacket
	shoes = /obj/item/clothing/shoes/laceup
	gloves = /obj/item/clothing/gloves/black
	head = /obj/item/clothing/head/fedora
	ears = /obj/item/radio/headset/survivor
	back = /obj/item/storage/backpack/satchel/norm
	id = /obj/item/card/id
	l_pocket = /obj/item/flashlight
	backpack_contents = list(
		/obj/item/weapon/gun/pistol/m1911 = 1,
		/obj/item/ammo_magazine/pistol/m1911 = 3,
		/obj/item/weapon/combat_knife = 1,
		/obj/item/restraints/handcuffs/zip = 2,
	)

/datum/outfit/gang_member/red
	name = "Gang Member (Costa Family)"
	w_uniform = /obj/item/clothing/under/suit_jacket/burgundy

/datum/outfit/gang_member/blue
	name = "Gang Member (Harbor Street Crew)"
	w_uniform = /obj/item/clothing/under/suit_jacket/navy

/// Holds one set of clothes, folded small enough for a full backpack.
/obj/item/storage/box/gang_clothes
	name = "tailor's box"
	desc = "A flat box from an expensive shop. Something made to measure is folded up in it."
	w_class = WEIGHT_CLASS_SMALL
	storage_type = /datum/storage/box/gang_clothes

/datum/storage/box/gang_clothes
	storage_slots = 4
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/storage/box/gang_clothes/New(atom/parent)
	. = ..()
	set_holdable(can_hold_list = list(/obj/item/clothing))

/datum/antagonist/colony/gang_member
	name = "Gang Member"
	description = "You are in one of the colony's two gangs. Rob people, and fight the other gang."
	who_can = "Colonists only, except the police"
	show_in_antagpanel = TRUE
	max_count = MAX_ROLLED_GANGSTERS
	weight = 14
	suspect_name = "Unidentified Gangster"
	crime = "Armed robbery"
	crime_details = "Two gangs in sharp suits have been robbing people around the colony, and shooting at each other."
	var/datum/gang/gang
	/// They arrived in the outfit, so they don't get it in a bag.
	var/dressed = FALSE

/datum/antagonist/colony/gang_member/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && istype(candidate.job, /datum/job/survivor)

/datum/antagonist/colony/gang_member/on_gain()
	if(!gang)
		gang = get_smallest_gang()
	var/obj/item/suit = gang.outfit.w_uniform
	var/list/names = list()
	for(var/datum/mind/member AS in gang.members)
		names += member.name
		if(member.current)
			to_chat(member.current, span_notice("<b>[gang.name]:</b> [owner.name] is with us now."))
	gang.members |= owner
	briefing = list(
		"You are in the <b>[gang.name]</b>. Your gang wears [initial(suit.name)]s, and so should you when it is time for business.",
		length(names) ? "With you are [english_list(names)]." : "Nobody else is in it yet.",
		"Rob people: strip them, or make them hand things over with <b>Give</b>. The other gang is after the same purses, so get rid of it.",
	)
	return ..()

/datum/antagonist/colony/gang_member/on_removal()
	gang.members -= owner
	return ..()

/datum/antagonist/colony/gang_member/make_objectives()
	add_objective(/datum/objective/colony/rob_people)
	add_objective(/datum/objective/colony/gang_war)
	add_objective(/datum/objective/colony/survive)

/datum/antagonist/colony/gang_member/give_gear()
	if(dressed)
		return
	var/datum/outfit/gang_member/clothes = gang.outfit
	var/obj/item/storage/box/gang_clothes/box = new(get_turf(owner.current))
	for(var/item_type in list(clothes.w_uniform, clothes.head, clothes.shoes, clothes.gloves))
		new item_type(box)
	give_item(box)
	gear = clothes.backpack_contents.Copy()
	return ..()

/datum/antagonist/colony/gang_member/antag_panel_data()
	return "[..()]. In the [gang?.name]."

/// Makes somebody a gang member, in the gang that needs one the most unless one is given. Returns the antagonist datum, or null.
/// With dressed, a person who has nothing on yet gets the gang's outfit to wear instead of a bag with it.
/proc/make_gang_member(mob/living/carbon/human/person, datum/gang/gang, dressed = FALSE)
	if(!ishuman(person) || !person.mind || person.mind.has_antag_datum(/datum/antagonist/colony/gang_member))
		return null
	var/datum/antagonist/colony/gang_member/membership = new
	membership.gang = gang || get_smallest_gang()
	membership.dressed = dressed
	if(dressed)
		membership.gang.outfit.equip(person)
		membership.takes_antag_slot = FALSE
	return person.mind.add_antag_datum(membership)

// ---- Robbing ----

/datum/objective/colony/rob_people
	name = "rob people"
	target_amount = 4
	/// Who they already robbed, as minds.
	var/list/robbed = list()

/datum/objective/colony/rob_people/New(text)
	explanation_text = "Take something off [target_amount] different people. Strip them, or make them give it to you."
	return ..()

/// Somebody got something out of another person's pockets or hands.
/proc/note_robbery(mob/living/carbon/human/robber, mob/living/carbon/human/victim)
	if(!ishuman(robber) || !ishuman(victim) || !victim.mind || victim.stat == DEAD)
		return
	var/datum/antagonist/colony/gang_member/membership = robber.mind?.has_antag_datum(/datum/antagonist/colony/gang_member)
	if(!membership || (victim.mind in membership.gang.members))
		return
	var/datum/objective/colony/rob_people/goal = locate() in membership.objectives
	if(!goal || (victim.mind in goal.robbed))
		return
	goal.robbed += victim.mind
	goal.add_progress()
	membership.add_to_record("[victim.real_name] was robbed in [get_area_name(victim, TRUE)].")

/datum/strippable_item/finish_unequip_mob(obj/item/item, mob/source, mob/user)
	. = ..()
	if(!QDELETED(item) && item.loc != source)
		note_robbery(user, source)

/mob/living/carbon/do_give()
	var/obj/item/offered = hand ? l_hand : r_hand
	. = ..()
	if(!QDELETED(offered) && offered.loc != src && ismob(offered.loc))
		note_robbery(offered.loc, src)

// ---- The other gang ----

/datum/objective/colony/gang_war
	name = "gang war"
	explanation_text = "Kill a member of the other gang, if there is anybody in it."

/datum/objective/colony/gang_war/New(text)
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))

/datum/objective/colony/gang_war/proc/on_death(datum/source, mob/living/carbon/human/dead)
	SIGNAL_HANDLER
	var/datum/antagonist/colony/gang_member/ours = owner?.has_antag_datum(/datum/antagonist/colony/gang_member)
	if(!ours || !ishuman(dead) || !(dead.mind in rivals()))
		return
	var/mob/living/carbon/human/killer = dead.get_killer()
	if(killer?.mind in ours.gang.members)
		add_progress()

/datum/objective/colony/gang_war/proc/rivals()
	. = list()
	var/datum/antagonist/colony/gang_member/ours = owner?.has_antag_datum(/datum/antagonist/colony/gang_member)
	for(var/datum/gang/gang AS in GLOB.gangs)
		if(gang != ours?.gang)
			. |= gang.members

/datum/objective/colony/gang_war/check_completion()
	return ..() || !length(rivals())

#undef MAX_ROLLED_GANGSTERS
