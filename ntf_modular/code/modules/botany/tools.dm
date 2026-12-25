/obj/item/secateurs
	name = "secateurs"
	desc = "It's a tool for cutting grafts off plants. Use it on a plant that is ready to harvest."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "secateurs"
	atom_flags = CONDUCT
	equip_slot_flags = ITEM_SLOT_BELT
	force = 5
	throwforce = 6
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("slashes", "slices", "cuts", "claws")
	hitsound = 'sound/weapons/bladeslice.ogg'

/obj/item/geneshears
	name = "botanogenetic plant shears"
	desc = "A high tech, high fidelity pair of plant shears, capable of cutting genetic traits out of a growing plant."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "genesheers"
	atom_flags = CONDUCT
	equip_slot_flags = ITEM_SLOT_BELT
	force = 10
	throwforce = 8
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("slashes", "slices", "cuts")
	hitsound = 'sound/weapons/bladeslice.ogg'

/obj/item/tool/minihoe/cultivator
	name = "cultivator"
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "cultivator"

/// A piece of a plant, to be put on another plant
/obj/item/graft
	name = "plant graft"
	desc = "A carefully cut graft off of a grown plant. Use it on another plant to share the best of this one."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "graft_plant"
	w_class = WEIGHT_CLASS_TINY
	/// What it was cut from
	var/datum/seed/plant

/obj/item/graft/Initialize(mapload, datum/seed/mother_plant)
	. = ..()
	plant = mother_plant || GLOB.seed_types["apple"]
	icon_state = pick(10; "graft_plant", 5; "graft_flower", 4; "graft_mushroom", 1; "graft_doom")
	name = "graft of [plant.display_name]"

/obj/item/graft/get_plant_seed()
	return plant

/obj/item/graft/examine(mob/user)
	. = ..()
	var/datum/plant_gene/trait/gene = plant.graft_gene
	. += span_notice("It passes on: [lowertext(initial(gene.name))].")

/// Holds one gene
/obj/item/disk/plantgene
	name = "plant data disk"
	desc = "A disk for storing plant genetic data. Used in a plant DNA manipulator."
	icon = 'icons/obj/items/disk.dmi'
	icon_state = "botanydisk"
	w_class = WEIGHT_CLASS_TINY
	var/datum/plant_gene/gene
	var/read_only = FALSE

/obj/item/disk/plantgene/Initialize(mapload)
	. = ..()
	pixel_x = rand(-5, 5)
	pixel_y = rand(-5, 5)

/obj/item/disk/plantgene/update_name(updates)
	. = ..()
	name = gene ? "[gene.get_name()] (plant data disk)" : initial(name)

/obj/item/disk/plantgene/attack_self(mob/user)
	. = ..()
	read_only = !read_only
	balloon_alert(user, "write-protect [read_only ? "on" : "off"]")

/obj/item/disk/plantgene/examine(mob/user)
	. = ..()
	if(gene?.description)
		. += span_notice(gene.description)
	. += span_notice("The write-protect tab is [read_only ? "on" : "off"]. <b>Use it in your hand</b> to flip it.")

/obj/item/storage/box/plantgene_disks
	name = "plant data disks box"
	desc = "A box of plant data disks, apparently."
	spawn_type = /obj/item/disk/plantgene
	spawn_number = 7

// ---- Floral somatoray ----

#define SOMATORAY_YIELD "yield"
#define SOMATORAY_MUTATION "mutation"
#define SOMATORAY_EVOLUTION "evolution"

/// Shines at plants to change them. Not a gun, whatever it looks like
/obj/item/floral_somatoray
	name = "floral somatoray"
	desc = "A tool that discharges controlled radiation which induces mutation in plant cells. Harmless to everything else."
	icon = 'ntf_modular/icons/obj/botany.dmi'
	icon_state = "flora"
	w_class = WEIGHT_CLASS_NORMAL
	equip_slot_flags = ITEM_SLOT_BELT
	item_flags = NOBLUDGEON
	var/mode = SOMATORAY_YIELD
	var/charge = 10
	var/max_charge = 10
	/// How much charge comes back per process()
	var/recharge_rate = 0.1

/obj/item/floral_somatoray/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/floral_somatoray/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/floral_somatoray/process()
	charge = min(charge + recharge_rate, max_charge)

/obj/item/floral_somatoray/examine(mob/user)
	. = ..()
	. += span_notice("It is set to [mode] and has [round(charge)] of [max_charge] charges, it recharges by itself.")
	. += span_notice("<b>Use it in your hand</b> to change what it does: raise the yield, shake up the genes, or turn the plant into another one.")
	. += span_notice("When it's fully charged, <b>right click</b> a plant to choose what it will mutate into.")

/obj/item/floral_somatoray/attack_self(mob/user)
	. = ..()
	switch(mode)
		if(SOMATORAY_YIELD)
			mode = SOMATORAY_MUTATION
		if(SOMATORAY_MUTATION)
			mode = SOMATORAY_EVOLUTION
		else
			mode = SOMATORAY_YIELD
	balloon_alert(user, mode)
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)

/obj/item/floral_somatoray/afterattack(atom/target, mob/user, proximity)
	. = ..()
	var/obj/machinery/hydroponics/tray = target
	if(!istype(tray) || get_dist(user, tray) > 7 || !line_of_sight(user, tray))
		return
	if(charge < 1)
		balloon_alert(user, "recharging!")
		return
	if(!tray.seed || tray.dead)
		balloon_alert(user, "nothing growing!")
		return
	charge--
	playsound(src, 'sound/weapons/emitter.ogg', 25, TRUE)
	user.visible_message(span_notice("[user] shines [src] at [tray]."), span_notice("You shine [src] at [tray]."))
	shine_at(tray, user)

/obj/item/floral_somatoray/proc/shine_at(obj/machinery/hydroponics/tray, mob/user)
	if(mode == SOMATORAY_EVOLUTION)
		if(!length(tray.seed.mutants) || !tray.mutate_into(tray.seed.get_mutant_variant()))
			balloon_alert(user, "no other form!")
		return
	var/datum/seed/unique_seed = tray.get_unique_seed()
	if(!unique_seed)
		balloon_alert(user, "no effect!")
		return
	if(mode == SOMATORAY_MUTATION)
		unique_seed.mutate_stats()
		unique_seed.adjust_stat(PLANT_STAT_INSTABILITY, rand(-3, 3))
	else if(unique_seed.yield > 0 && prob(100 / (unique_seed.yield ** 2))) // Gets harder the more it already gives
		unique_seed.adjust_stat(PLANT_STAT_YIELD, 1)
		balloon_alert(user, "yield is now [unique_seed.yield]")
	tray.update_icon()

/obj/machinery/hydroponics/attackby_alternate(obj/item/I, mob/user, params)
	var/obj/item/floral_somatoray/ray = I
	if(!istype(ray))
		return ..()
	if(!seed || dead)
		balloon_alert(user, "nothing growing!")
		return TRUE
	if(ray.charge < ray.max_charge)
		to_chat(user, span_warning("[ray] must be fully charged to lock in a mutation!"))
		return TRUE
	if(seed.endurance <= FLORA_GUN_MIN_ENDURANCE)
		to_chat(user, span_warning("[seed.display_name] isn't hardy enough to sequence its mutation!"))
		return TRUE
	var/list/options = list()
	for(var/mutant in seed.mutants)
		var/datum/seed/other = GLOB.seed_types[mutant]
		if(other)
			options[other.display_name] = mutant
	if(!length(options) || seed.immutable > 0)
		to_chat(user, span_warning("[seed.display_name] has nothing else to mutate into!"))
		return TRUE
	var/choice = tgui_input_list(user, "What should [seed.display_name] mutate into?", "Floral somatoray", options)
	if(choice && !QDELETED(src) && user.Adjacent(src) && !user.incapacitated() && ray.loc == user && ray.charge >= ray.max_charge)
		lock_mutation(options[choice], ray, user)
	return TRUE

/obj/machinery/hydroponics/proc/lock_mutation(mutant, obj/item/floral_somatoray/ray, mob/user)
	var/datum/seed/unique_seed = get_unique_seed()
	if(!(mutant in unique_seed?.mutants))
		return
	unique_seed.mutants = list(mutant)
	unique_seed.set_stat(PLANT_STAT_ENDURANCE, round(unique_seed.endurance * 0.5))
	ray.charge = 0
	check_level_sanity()
	to_chat(user, span_notice("The next mutation of [unique_seed.display_name] is set, which uses up all charge of [ray]."))

#undef SOMATORAY_YIELD
#undef SOMATORAY_MUTATION
#undef SOMATORAY_EVOLUTION
