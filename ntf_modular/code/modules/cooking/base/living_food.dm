// Dishes that get up and walk away, ported from tgstation. The brain that goes into them wakes up inside.

/mob/living/simple_animal/proc/wake_as_food(list/parts, greeting)
	var/obj/item/organ/brain/candidate = locate() in contents
	var/datum/mind/soul = candidate?.brainmob?.mind
	if(!soul)
		return
	var/mob/living/brain/old_self = candidate.brainmob
	var/mob/dead/observer/ghost = old_self.get_ghost()
	ghost?.reenter_corpse()
	soul.transfer_to(src, TRUE)
	to_chat(src, span_notice(greeting))

/// Walks to something. Every step slides for as long as it takes, so there are no stops in between.
/mob/living/simple_animal/proc/glide_to(atom/destination, distance, step_delay)
	set_glide_size(DELAY_TO_GLIDE_SIZE(step_delay))
	walk_to(src, destination, distance, step_delay)

/mob/living/simple_animal/pet_food
	name = "living food"
	icon = 'ntf_modular/icons/mob/plant_mobs.dmi'
	health = 50
	maxHealth = 50
	turns_per_move = 5
	speak_chance = 1
	response_help = "pets"
	response_disarm = "gently pushes aside"
	response_harm = "takes a bite out of"
	mob_size = MOB_SIZE_SMALL
	density = FALSE
	allow_pass_flags = PASS_MOB
	pass_flags = PASS_LOW_STRUCTURE|PASS_MOB
	/// Bites heal by themselves this fast
	var/regrowth = 0
	/// What a bite gives you
	var/list/bite_reagents

/mob/living/simple_animal/pet_food/CheckParts(list/parts_list, datum/crafting_recipe/current_recipe)
	. = ..()
	wake_as_food(parts_list, "You are \a [src]! People can take a bite out of you when they are hungry, but you are hard to finish. Go around and cheer everybody up.")

/mob/living/simple_animal/pet_food/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat != DEAD && regrowth && health < maxHealth)
		adjustBruteLoss(-regrowth)

/mob/living/simple_animal/pet_food/attack_hand(mob/living/user)
	var/hungry = user.a_intent == INTENT_HARM && stat != DEAD
	. = ..()
	if(!hungry || !length(bite_reagents) || !user.reagents)
		return
	playsound(src, 'sound/items/eatfood.ogg', 25, TRUE)
	user.reagents.add_reagent_list(bite_reagents)

/mob/living/simple_animal/pet_food/cak
	name = "Keeki"
	desc = "She is a cat made out of cake."
	icon_state = "cak"
	icon_living = "cak"
	icon_dead = "cak_dead"
	gender = FEMALE
	speak = list("Meow!", "Purr!")
	speak_emote = list("purrs", "meows")
	emote_see = list("shakes the crumbs off her coat.", "licks her icing.")
	regrowth = 10
	bite_reagents = list(/datum/reagent/consumable/nutriment = 0.4, /datum/reagent/consumable/nutriment/vitamin = 0.4)
	plant_drops = list(/obj/item/organ/brain = 1, /obj/item/organ/heart = 1, /obj/item/reagent_containers/food/snacks/pastries/birthdaycakeslice = 3, /obj/item/reagent_containers/food/snacks/meat = 2)

/// She decorates every plain donut she sits next to
/mob/living/simple_animal/pet_food/cak/handle_automated_action()
	. = ..()
	for(var/obj/item/reagent_containers/food/snacks/donut/target in oview(1, src))
		if(target.icon_state != "donut")
			continue
		target.icon_state = "donut_homer"
		target.overlay_state = "fdonut"
		target.name = "frosted [target.name]"
		target.reagents.add_reagent(/datum/reagent/consumable/sprinkles, 3)
		visible_message(span_notice("[src] rubs against [target] and leaves it covered in sprinkles."))
		return

/mob/living/simple_animal/pet_food/breadcat
	name = "bread cat"
	desc = "They're a cat... with a bread!"
	icon_state = "breadcat"
	icon_living = "breadcat"
	icon_dead = "breadcat_dead"
	speak = list("Meow!", "Purr!")
	speak_emote = list("purrs", "meows")
	emote_see = list("loafs around.", "looks for a toaster.")
	bite_reagents = list(/datum/reagent/consumable/nutriment = 0.4)
	plant_drops = list(/obj/item/reagent_containers/food/snacks/meat = 2, /obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1)

/mob/living/simple_animal/pet_food/breaddog
	name = "Kobun"
	desc = "It is a dog made out of bread. 'The universe is definitely half full'."
	icon_state = "breaddog"
	icon_living = "breaddog"
	icon_dead = "breaddog_dead"
	speak = list("Woof!", "Yap!")
	speak_emote = list("barks", "woofs")
	emote_see = list("wags its crust.", "chases its tail.")
	regrowth = 10
	bite_reagents = list(/datum/reagent/consumable/nutriment = 0.4, /datum/reagent/consumable/nutriment/vitamin = 0.4)
	plant_drops = list(/obj/item/organ/brain = 1, /obj/item/organ/heart = 1, /obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 3, /obj/item/reagent_containers/food/snacks/meat = 2)

/mob/living/simple_animal/hostile/butterbear
	name = "Terrygold"
	desc = "I can't believe its not a bear!"
	icon = 'ntf_modular/icons/mob/plant_mobs.dmi'
	icon_state = "butterbear"
	icon_living = "butterbear"
	icon_dead = "butterbear_dead"
	speak_emote = list("growls")
	emote_see = list("drips butter.", "melts a little.")
	faction = FACTION_NEUTRAL
	health = 50
	maxHealth = 50
	melee_damage = 0
	obj_damage = 0
	wall_smash = FALSE
	attacktext = "slips"
	response_harm = "takes a bite out of"
	plant_drops = list(/obj/item/food/butter = 6, /obj/item/reagent_containers/food/snacks/meat = 3, /obj/item/organ/brain = 1, /obj/item/organ/heart = 1)

/mob/living/simple_animal/hostile/butterbear/CheckParts(list/parts_list, datum/crafting_recipe/current_recipe)
	. = ..()
	wake_as_food(parts_list, "You are a butter bear! You're a mostly harmless bear/butter hybrid that everyone loves. Anybody you attack slips on your butter.")

/// A friend to everybody, unless somebody is in the driver's seat
/mob/living/simple_animal/hostile/butterbear/CanAttack(atom/the_target)
	return FALSE

/mob/living/simple_animal/hostile/butterbear/AttackingTarget()
	. = ..()
	var/mob/living/carbon/victim = target
	if(!istype(victim) || victim.lying_angle)
		return
	victim.slip("the butter", 2 SECONDS, 1 SECONDS)

// ---- Dead mice ----

/obj/item/food/deadmouse
	name = "dead mouse"
	desc = "They look like somebody dropped the bass on it. A lizard's favorite meal."
	icon = 'ntf_modular/icons/obj/food/odd_food.dmi'
	icon_state = "mouse_gray_dead"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	foodtypes = GORE | MEAT | RAW
	tastes = list("fur" = 1, "tiny bones" = 1)
	w_class = WEIGHT_CLASS_TINY
	decomp_type = /obj/item/food/deadmouse/moldy

/obj/item/food/deadmouse/grind_results()
	return list(/datum/reagent/blood = 20, /datum/reagent/consumable/liquidgibs = 5)

/obj/item/food/deadmouse/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/reagent_containers/food/snacks/rawcutlet, 1, 0.75 SECONDS, table_required = FALSE, action_verb = "Butcher")

/obj/item/food/deadmouse/moldy
	name = "moldy dead mouse"
	desc = "A dead rodent, consumed by mold and rot. There is a slim chance that a lizard might still eat it."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/mold = 10)
	foodtypes = GORE | MEAT | RAW | GROSS
	preserved_food = TRUE

/mob/living/simple_animal/mouse/on_death()
	. = ..()
	if(client || gc_destroyed)
		return
	addtimer(CALLBACK(src, PROC_REF(become_snack)), 1)

/// Mice turn into food when they die
/mob/living/simple_animal/mouse/proc/become_snack()
	if(QDELETED(src) || stat != DEAD || !isturf(loc))
		return
	var/obj/item/food/deadmouse/corpse = new(loc)
	corpse.name = name == initial(name) ? "dead mouse" : name
	corpse.icon_state = "mouse_[body_color]_dead"
	qdel(src)

// ---- Halloween cookies ----

/obj/item/food/cookie/sugar/spookyskull
	name = "skull cookie"
	desc = "Spooky! It's got delicious calcium flavouring!"
	icon = 'ntf_modular/icons/obj/food/odd_food.dmi'
	icon_state = "skeletoncookie"
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/cookie/sugar/spookyskull/Initialize(mapload)
	. = ..()
	icon_state = "skeletoncookie"

/obj/item/food/cookie/sugar/spookycoffin
	name = "coffin cookie"
	desc = "Spooky! It's got delicious coffee flavouring!"
	icon = 'ntf_modular/icons/obj/food/odd_food.dmi'
	icon_state = "coffincookie"
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/cookie/sugar/spookycoffin/Initialize(mapload)
	. = ..()
	icon_state = "coffincookie"

// ---- Hats ----

/obj/item/clothing/head/costume/crown
	name = "crown"
	desc = "A crown fit for a king, a petty king maybe."
	icon = 'ntf_modular/icons/obj/cooking_hats.dmi'
	icon_state = "crown"
	worn_icon_list = list(slot_head_str = 'ntf_modular/icons/mob/clothing/cooking_hats.dmi')
	soft_armor = list(MELEE = 15, BULLET = 0, LASER = 0, ENERGY = 10, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

/datum/crafting_recipe/crown
	name = "Crown"
	result = /obj/item/clothing/head/costume/crown
	reqs = list(/obj/item/stack/sheet/mineral/gold = 5)
	time = 5 SECONDS
	category = CAT_CLOTHING

/obj/item/clothing/head/cakehat/energycake
	name = "energy cake"
	desc = "You put the energy sword on your cake. Brilliant."
	icon = 'ntf_modular/icons/obj/cooking_hats.dmi'
	icon_state = "hardhat0_energycake"
	worn_icon_list = list(slot_head_str = 'ntf_modular/icons/mob/clothing/cooking_hats.dmi')

/obj/item/clothing/head/cakehat/energycake/attack_self(mob/user)
	onfire = !onfire
	icon_state = "hardhat[onfire ? 1 : 0]_energycake"
	force = onfire ? 18 : 0
	throwforce = force
	hitsound = onfire ? 'sound/weapons/blade1.ogg' : null
	playsound(src, onfire ? 'sound/weapons/saberon.ogg' : 'sound/weapons/saberoff.ogg', 25, TRUE)
	to_chat(user, span_warning("You turn [onfire ? "on" : "off"] [src]."))
	set_light(onfire ? 3 : 0, 1, "#ff3333")
	update_clothing_icon()

// ---- Pizza as a building material ----

/obj/item/stack/sheet/pizza
	name = "sheet pizza"
	desc = "It's a deliciously rectangular sheet of pizza!"
	singular_name = "sheet pizza"
	icon = 'ntf_modular/icons/obj/food/odd_food.dmi'
	icon_state = "sheet-pizza"
	merge_type = /obj/item/stack/sheet/pizza

/obj/item/stack/sheet/pizza/update_icon_state()
	icon_state = "sheet-pizza"

/obj/item/stack/sheet/pizza/get_main_recipes()
	. = ..()
	. += GLOB.pizza_sheet_recipes

GLOBAL_LIST_INIT(pizza_sheet_recipes, list( \
	new /datum/stack_recipe("huge pizza", /obj/structure/huge_pizza, 2, time = 3 SECONDS, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND), \
	))

/obj/structure/huge_pizza
	name = "huge pizza"
	desc = "Big enough to stand on, although possibly you shouldn't eat it after that."
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	icon_state = "pizzamargherita"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_OPEN_TURF_LAYER
	max_integrity = 50

/obj/structure/huge_pizza/Initialize(mapload)
	. = ..()
	transform = matrix().Scale(1.4, 1.4)

/obj/structure/huge_pizza/attackby(obj/item/I, mob/user, params)
	if(!I.sharp || user.a_intent == INTENT_HARM)
		return ..()
	to_chat(user, span_notice("You cut [src] back into sheets."))
	new /obj/item/stack/sheet/pizza(loc, 2)
	qdel(src)
	return TRUE
