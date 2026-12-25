// Tools for a kitchen, ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.

/obj/item/tool/kitchen/rollingpin/illegal
	name = "metal rolling pin"
	desc = "A heavy metallic rolling pin used to bash in those annoying ingredients."
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "metal_rolling_pin"
	force = 25
	atom_flags = CONDUCT

/// Moves soup without spilling it
/obj/item/reagent_containers/cup/soup_ladle
	name = "ladle"
	desc = "What is a ladle but a comically large spoon?"
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "ladle"
	volume = 25
	amount_per_transfer_from_this = 25
	possible_transfer_amounts = list(5, 25)
	w_class = WEIGHT_CLASS_SMALL
	can_shatter = FALSE

/obj/item/reagent_containers/cup/soup_ladle/on_reagent_change(changetype)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/obj/item/reagent_containers/cup/soup_ladle/update_overlays()
	. = ..()
	if(!reagents?.total_volume)
		return
	var/mutable_appearance/soup = mutable_appearance(icon, "ladle_filled")
	soup.color = mix_color_from_reagents(reagents.reagent_list)
	. += soup

/// Moves food without touching it
/obj/item/tool/kitchen/tongs
	name = "tongs"
	desc = "So you never have to touch anything with your dirty, unwashed hands."
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "tongs"
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("pinches", "tongs", "nips")
	/// What we are holding
	var/obj/item/tonged
	COOLDOWN_DECLARE(clack_cooldown)

/obj/item/tool/kitchen/tongs/Destroy()
	QDEL_NULL(tonged)
	return ..()

/obj/item/tool/kitchen/tongs/examine(mob/user)
	. = ..()
	if(tonged)
		. += span_notice("It is holding [tonged].")

/obj/item/tool/kitchen/tongs/dropped(mob/user)
	. = ..()
	drop_tonged()

/obj/item/tool/kitchen/tongs/proc/drop_tonged()
	if(!tonged)
		return
	visible_message(span_notice("[tonged] falls to the ground!"))
	tonged.forceMove(drop_location())

/obj/item/tool/kitchen/tongs/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != tonged)
		return
	tonged = null
	if(!QDELETED(src))
		update_appearance(UPDATE_OVERLAYS)

/obj/item/tool/kitchen/tongs/attack_self(mob/user)
	. = ..()
	if(tonged)
		drop_tonged()
		return
	if(!COOLDOWN_FINISHED(src, clack_cooldown))
		return
	COOLDOWN_START(src, clack_cooldown, 2 SECONDS)
	playsound(src, 'sound/items/wirecutter.ogg', 25, TRUE)
	user.visible_message(span_notice("[user] clacks [user.p_their()] [name] together like a crab. Click clack!"))

/obj/item/tool/kitchen/tongs/preattack(atom/target, mob/user, params)
	if(user.a_intent == INTENT_HARM || isliving(target))
		return ..()
	if(tonged)
		if(isturf(target) || istype(target, /obj/structure/table))
			tonged.forceMove(get_turf(target))
			return TRUE
		var/obj/item/food = tonged
		food.forceMove(user.drop_location())
		food.melee_attack_chain(user, target, params)
		if(!QDELETED(food) && food.loc == user.drop_location() && user.is_holding(src))
			food.forceMove(src)
			tonged = food
			update_appearance(UPDATE_OVERLAYS)
		return TRUE
	var/obj/item/reagent_containers/food/snacks/food = target
	if(!istype(food) || food.w_class > WEIGHT_CLASS_NORMAL)
		return ..()
	food.forceMove(src)
	tonged = food
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/item/tool/kitchen/tongs/update_overlays()
	. = ..()
	if(!tonged)
		return
	var/mutable_appearance/held_food = new(tonged.appearance)
	held_food.layer = FLOAT_LAYER
	held_food.plane = FLOAT_PLANE
	held_food.transform = matrix().Scale(0.7, 0.7)
	held_food.pixel_x = 6
	held_food.pixel_y = 6
	. += held_food

// ---- Broken plates ----

/obj/item/plate_shard
	name = "ceramic shard"
	desc = "It used to hold somebody's dinner."
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "plate_shard1"
	hitsound = 'sound/weapons/bladeslice.ogg'
	w_class = WEIGHT_CLASS_TINY
	force = 5
	throwforce = 5
	sharp = IS_SHARP_ITEM_SIMPLE
	edge = TRUE

/obj/item/plate_shard/Initialize(mapload)
	. = ..()
	icon_state = "plate_shard[rand(1, 5)]"

/obj/item/plate
	/// Does this break when thrown?
	var/fragile = TRUE

/obj/item/plate/oven_tray
	fragile = FALSE

/obj/item/plate/throw_impact(atom/hit_atom, speed, bounce)
	. = ..()
	if(!fragile || QDELETED(src))
		return
	playsound(src, SFX_SHATTER, 25, TRUE)
	visible_message(span_warning("[src] shatters into pieces!"))
	for(var/atom/movable/thing in src)
		thing.forceMove(drop_location())
	for(var/i in 1 to rand(3, 5))
		var/obj/item/shard = new /obj/item/plate_shard(drop_location())
		shard.pixel_x = rand(-10, 10)
		shard.pixel_y = rand(-10, 10)
	qdel(src)

// ---- Bouquets ----

/obj/item/bouquet
	name = "mixed bouquet"
	desc = "A bouquet of sunflowers, lilies, and geraniums. How delightful."
	icon = 'ntf_modular/icons/obj/bouquet.dmi'
	icon_state = "mixedbouquet"
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("caresses", "showers with petals")
	force = 0
	throwforce = 0

/obj/item/bouquet/sunflower
	name = "sunflower bouquet"
	desc = "A bright bouquet of sunflowers."
	icon_state = "sunbouquet"

/obj/item/bouquet/poppy
	name = "poppy bouquet"
	desc = "A bouquet of poppies. You feel loved just looking at it."
	icon_state = "poppybouquet"

/obj/item/bouquet/rose
	name = "rose bouquet"
	desc = "A bouquet of roses. A bundle of love."
	icon_state = "rosebouquet"

/datum/crafting_recipe/bouquet
	name = "Mixed bouquet"
	result = /obj/item/bouquet
	reqs = list(
		/obj/item/grown/sunflower = 2,
		/obj/item/food/grown/poppy/lily = 2,
		/obj/item/food/grown/poppy/geranium = 2,
	)
	time = 2 SECONDS
	category = CAT_MISC
	skill_req = 0

/datum/crafting_recipe/bouquet/sunflower
	name = "Sunflower bouquet"
	result = /obj/item/bouquet/sunflower
	reqs = list(/obj/item/grown/sunflower = 6)

/datum/crafting_recipe/bouquet/poppy
	name = "Poppy bouquet"
	result = /obj/item/bouquet/poppy
	reqs = list(/obj/item/reagent_containers/food/snacks/grown/poppy = 6)

/datum/crafting_recipe/bouquet/rose
	name = "Rose bouquet"
	result = /obj/item/bouquet/rose
	reqs = list(/obj/item/food/grown/rose = 6)

// ---- Bottles and jars ----

/datum/crafting_recipe/drink_bottle
	name = "Candy Corn Liquor"
	result = /obj/item/reagent_containers/cup/glass/bottle/candycornliquor
	reqs = list(
		/datum/reagent/consumable/ethanol/whiskey = 100,
		/obj/item/reagent_containers/food/snacks/candy_corn = 1,
		/obj/item/reagent_containers/cup/glass/bottle = 1,
	)
	time = 3 SECONDS
	category = CAT_DRINK
	skill_req = 0

/datum/crafting_recipe/drink_bottle/hooch
	name = "Hooch Bottle"
	result = /obj/item/reagent_containers/cup/glass/bottle/hooch
	reqs = list(
		/obj/item/reagent_containers/cup/glass/bottle = 1,
		/obj/item/paper = 1,
		/datum/reagent/consumable/ethanol/hooch = 100,
	)

/datum/crafting_recipe/drink_bottle/kong
	name = "Kong"
	result = /obj/item/reagent_containers/cup/glass/bottle/kong
	reqs = list(
		/datum/reagent/consumable/ethanol/whiskey = 100,
		/obj/item/food/monkeycube = 1,
		/obj/item/reagent_containers/cup/glass/bottle = 1,
	)

/datum/crafting_recipe/drink_bottle/lizardwine
	name = "Lizard Wine"
	result = /obj/item/reagent_containers/cup/glass/bottle/lizardwine
	reqs = list(
		/obj/item/food/meat/slab/human/mutant/lizard = 1,
		/datum/reagent/consumable/ethanol = 100,
	)
	time = 4 SECONDS

/datum/crafting_recipe/drink_bottle/lean
	name = "Lean"
	result = /obj/item/reagent_containers/cup/glass/colocup/lean
	reqs = list(
		/obj/item/reagent_containers/cup/glass/colocup = 1,
		/obj/item/food/gumball = 2,
		/datum/reagent/medicine/tramadol = 5,
		/datum/reagent/consumable/space_up = 15,
	)
	time = 1 SECONDS

/datum/crafting_recipe/drink_bottle/pruno
	name = "Pruno Mix"
	result = /obj/item/reagent_containers/cup/glass/bottle/pruno
	reqs = list(
		/obj/item/storage/bag/trash = 1,
		/obj/item/food/breadslice/moldy = 1,
		/obj/item/reagent_containers/food/snacks/grown = 4,
		/obj/item/reagent_containers/food/snacks/candy_corn = 2,
		/datum/reagent/water = 15,
	)

/obj/item/reagent_containers/cup/glass/colocup/lean
	name = "lean"
	desc = "A cup of that purple drank, the stuff that makes you go WHEEZY BABY."
	list_reagents = list(/datum/reagent/consumable/lean = 20)

/// Grapes in a trash bag. Give it a while.
/obj/item/reagent_containers/cup/glass/bottle/pruno
	name = "pruno mix"
	desc = "A trash bag filled with fruit, sugar, yeast, and water, pulped together into a pungent slurry to be fermented in an enclosed space, traditionally the toilet."
	icon = 'icons/obj/items/storage/bag.dmi'
	icon_state = "trashbag3"
	list_reagents = list(/datum/reagent/consumable/prunomix = 50)
	can_shatter = FALSE

/obj/item/reagent_containers/cup/glass/bottle/pruno/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(ferment)), rand(2 MINUTES, 4 MINUTES))

/obj/item/reagent_containers/cup/glass/bottle/pruno/proc/ferment()
	var/amount = reagents.get_reagent_amount(/datum/reagent/consumable/prunomix)
	if(!amount)
		return
	reagents.del_reagent(/datum/reagent/consumable/prunomix)
	reagents.add_reagent(/datum/reagent/consumable/ethanol/pruno, amount)
	name = "bag of pruno"
	desc = "Fermented prison wine made from fruit, sugar, and despair. You probably shouldn't drink this around security."
	visible_message(span_notice("[src] bubbles and swells up."))

/obj/item/storage/box/pickles_jar
	name = "jar of pickles"
	desc = "A jar for containing pickles."
	icon = 'ntf_modular/icons/obj/food/coffee_supplies.dmi'
	icon_state = "pickles"
	storage_type = /datum/storage/box/pickles_jar

/datum/storage/box/pickles_jar
	storage_slots = 10
	max_w_class = WEIGHT_CLASS_SMALL
	max_storage_space = 20

/datum/storage/box/pickles_jar/New(atom/parent)
	. = ..()
	set_holdable(list(/obj/item/food/pickle))

/obj/item/storage/box/pickles_jar/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/food/pickle(src)

/obj/item/storage/box/pickles_jar/Exited(atom/movable/gone, direction)
	. = ..()
	if(!QDELETED(src))
		icon_state = length(contents) > 4 ? "pickles" : (length(contents) ? "pickles_[length(contents)]" : "pickles_empty")

/datum/crafting_recipe/food/pickles_jar
	name = "Jar of pickles"
	result = /obj/item/storage/box/pickles_jar
	reqs = list(
		/obj/item/reagent_containers/glass/beaker/large = 1,
		/obj/item/food/grown/cucumber = 10,
		/datum/reagent/water/salt = 20,
	)
	category = CAT_MISCFOOD
	delete_contents = FALSE
