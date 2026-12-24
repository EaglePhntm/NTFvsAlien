/// Turns fruit into drinks, slowly
/obj/structure/fermenting_barrel
	name = "wooden barrel"
	desc = "A large wooden barrel. You can ferment fruits and such inside it, or just use it to hold liquids."
	icon = 'ntf_modular/icons/obj/botany.dmi'
	icon_state = "barrel"
	density = TRUE
	anchored = FALSE
	max_integrity = 300
	resistance_flags = XENO_DAMAGEABLE
	var/open = FALSE

/obj/structure/fermenting_barrel/Initialize(mapload)
	. = ..()
	create_reagents(600, DRAINABLE)

/obj/structure/fermenting_barrel/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/structure/fermenting_barrel/examine(mob/user)
	. = ..()
	if(open)
		. += span_notice("It is open and has [length(contents)] fruit\s in it. Put in fruit or pour something into it, <b>right click</b> to take the fruit out, and close it to let them ferment.")
	else
		. += span_notice("It is closed. Use a container on it to tap what is inside.")

/obj/structure/fermenting_barrel/update_icon_state()
	. = ..()
	icon_state = open ? "barrel_open" : "barrel"

/obj/structure/fermenting_barrel/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	open = !open
	if(open)
		reagents.reagent_flags &= ~DRAINABLE
		reagents.reagent_flags |= REFILLABLE|TRANSPARENT
		STOP_PROCESSING(SSobj, src)
	else
		reagents.reagent_flags |= DRAINABLE
		reagents.reagent_flags &= ~(REFILLABLE|TRANSPARENT)
		if(length(contents))
			START_PROCESSING(SSobj, src)
	balloon_alert(user, open ? "opened" : "closed")
	playsound(src, 'sound/items/crowbar.ogg', 25, TRUE)
	update_appearance(UPDATE_ICON)
	return TRUE

/obj/structure/fermenting_barrel/attack_hand_alternate(mob/living/user)
	. = ..()
	if(. || !open)
		return
	for(var/obj/item/fruit in src)
		fruit.forceMove(drop_location())
	balloon_alert(user, "emptied")
	return TRUE

/obj/structure/fermenting_barrel/proc/is_full()
	. = reagents.total_volume
	for(var/obj/item/fruit in src)
		. += fruit.reagents?.total_volume
	return . >= reagents.maximum_volume

/obj/structure/fermenting_barrel/attackby(obj/item/I, mob/user, params)
	if(iswrench(I))
		anchored = !anchored
		I.play_tool_sound(src)
		balloon_alert(user, anchored ? "secured" : "unsecured")
		return TRUE
	var/is_bag = istype(I, /obj/item/storage/bag/plants)
	if(!is_bag && !istype(I, /obj/item/reagent_containers/food/snacks/grown))
		return ..()
	if(!open)
		balloon_alert(user, "open it first!")
		return TRUE
	if(is_full())
		balloon_alert(user, "full!")
		return TRUE
	if(!is_bag)
		if(user.transferItemToLoc(I, src))
			balloon_alert(user, "added")
		return TRUE
	var/added = 0
	for(var/obj/item/reagent_containers/food/snacks/grown/fruit in I)
		if(is_full())
			break
		if(I.storage_datum.remove_from_storage(fruit, src, user))
			added++
	balloon_alert(user, "added [added] fruit\s")
	return TRUE

/obj/structure/fermenting_barrel/process()
	var/obj/item/reagent_containers/food/snacks/grown/fruit = locate() in src
	if(open || !fruit || reagents.holder_full())
		return PROCESS_KILL
	convert_nutrients(fruit.reagents, fruit.ferment_typepath())
	fruit.reagents.trans_to(src, fruit.reagents.total_volume, no_react = TRUE)
	qdel(fruit)

/obj/structure/fermenting_barrel/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	new /obj/item/stack/sheet/wood(drop_location(), 5)
	for(var/obj/item/fruit in src)
		fruit.forceMove(drop_location())
	return ..()
