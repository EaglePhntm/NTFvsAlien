// What genes and tools do in a hydroponics tray

/obj/machinery/hydroponics
	/// How many grafts were taken from this plant
	var/grafts_taken = 0
	/// Is it looking after itself?
	var/self_sustaining = FALSE
	/// What this is good at, see TRAY_GRAFTS and friends
	var/tray_traits = NONE

/// Puts a new plant in here, whatever was there before is gone
/obj/machinery/hydroponics/proc/plant_seed(datum/seed/new_seed)
	seed = new_seed
	dead = FALSE
	harvest = FALSE
	age = 1
	lastproduce = 0
	sampled = FALSE
	grafts_taken = 0
	sap_taken = FALSE
	yield_mod = 0
	mutation_mod = 0
	health = seed.endurance
	lastcycle = world.time
	check_level_sanity()
	update_icon()

/// Call this before changing anything about the plant in here. Returns null if it can't be changed
/obj/machinery/hydroponics/proc/get_unique_seed()
	if(!seed || dead)
		return
	var/datum/seed/unique_seed = seed.make_unique()
	if(unique_seed)
		seed = unique_seed
	return unique_seed

/obj/machinery/hydroponics/process()
	var/cycle_due = force_update || world.time >= lastcycle + cycledelay
	var/old_water = waterlevel
	var/old_nutrients = nutrilevel
	var/datum/seed/old_seed = seed
	. = ..()
	if(self_sustaining)
		if(powered())
			waterlevel = max(waterlevel, min(old_water + 1, 100))
			weedlevel = max(weedlevel - 0.5, 0)
			pestlevel = max(pestlevel - 0.5, 0)
		else
			set_self_sustaining(FALSE)
			visible_message(span_warning("[src]'s auto-grow functionality shuts off!"))
	if(!cycle_due)
		return
	if((tray_traits & TRAY_KEEPS_WATER) && waterlevel < old_water)
		waterlevel += (old_water - waterlevel) * 0.5
	if((tray_traits & TRAY_KEEPS_NUTRIENTS) && nutrilevel < old_nutrients)
		nutrilevel += (old_nutrients - nutrilevel) * 0.5
	if((tray_traits & TRAY_SELF_FEEDING) && nutrilevel < 5)
		nutrilevel += 0.2
	if(seed != old_seed)
		grafts_taken = 0
	if(seed && !dead)
		grow_genes()

/// One growth cycle for everything that has to do with genes
/obj/machinery/hydroponics/proc/grow_genes()
	if((tray_traits & TRAY_MUSHROOMS) && seed.get_gene_datum(/datum/plant_gene/trait/plant_type/fungal_metabolism) && prob(12))
		age++
	// Every plant already gets some weeds, this is only about the ones that attract more
	if(!self_sustaining && prob(seed.weed_chance - initial(seed.weed_chance)))
		weedlevel += seed.weed_rate

	if(!self_sustaining && !istype(src, /obj/machinery/hydroponics/soil) && prob(10) && seed.get_gene_datum(/datum/plant_gene/trait/semiaquatic))
		weedlevel += seed.weed_rate * SEMIAQUATIC_WEED_MULTIPLIER

	pollinate()

	if(seed.instability >= 80 && prob(seed.instability - 75))
		var/datum/seed/unique_seed = get_unique_seed()
		var/new_trait = unique_seed?.mutate_trait()
		if(new_trait)
			visible_message(span_notice("[seed.display_name] in [src] looks different: [lowertext(new_trait)]."))
	if(seed.instability >= 60 && !self_sustaining && length(seed.mutants) && prob(seed.instability * 0.5) && !seed.get_gene_datum(/datum/plant_gene/trait/never_mutate))
		mutate_into(seed.get_mutant_variant())
	if(seed.instability >= 20 && prob(seed.instability) && !seed.get_gene_datum(/datum/plant_gene/trait/stable_stats))
		var/datum/seed/unique_seed = get_unique_seed()
		unique_seed?.mutate_stats(seed.instability >= 40 ? 2 : 1)

	for(var/datum/plant_gene/trait/gene AS in seed.genes)
		gene.on_grow(src, seed)
	check_level_sanity()

/// Turns the plant into another kind, that is half as unstable but keeps the traits it had
/obj/machinery/hydroponics/proc/mutate_into(seed_name)
	var/datum/seed/old_seed = seed
	var/datum/seed/new_seed = GLOB.seed_types[seed_name]
	if(!new_seed || !old_seed || dead || old_seed.immutable > 0)
		return FALSE
	plant_seed(new_seed)
	var/datum/seed/unique_seed = get_unique_seed()
	if(unique_seed)
		unique_seed.set_stat(PLANT_STAT_INSTABILITY, round(old_seed.instability * 0.5))
		for(var/datum/plant_gene/trait/gene AS in old_seed.genes)
			if(gene.mutability_flags & PLANT_GENE_MUTATABLE)
				var/datum/plant_gene/trait/new_gene = gene.copy()
				new_gene.add_to(unique_seed)
		unique_seed.mutate_stats()
		health = unique_seed.endurance
	update_icon()
	visible_message(span_warning("[old_seed.display_name] suddenly mutates into [new_seed.display_name]!"))
	return TRUE

/obj/machinery/hydroponics/mutate_species()
	if(seed?.get_gene_datum(/datum/plant_gene/trait/never_mutate))
		return
	return ..()

/**
 * Plants next to each other slowly get more alike. Unstable ones also pick up chemicals from their neighbours,
 * which is how you cross plants.
 */
/obj/machinery/hydroponics/proc/pollinate()
	for(var/obj/machinery/hydroponics/other in orange(1, src))
		if(!other.seed || other.dead || other.seed == seed || !Adjacent(other))
			continue
		var/new_potency = round(other.seed.potency + (seed.potency - other.seed.potency) * 0.1)
		var/new_instability = round(other.seed.instability + (seed.instability - other.seed.instability) * 0.1)
		var/new_yield = other.seed.yield > 0 && seed.yield > 0 ? round(other.seed.yield + (seed.yield - other.seed.yield) * 0.5) : other.seed.yield
		if(new_potency != other.seed.potency || new_instability != other.seed.instability || new_yield != other.seed.yield)
			var/datum/seed/other_seed = other.get_unique_seed()
			if(!other_seed)
				continue
			other_seed.set_stat(PLANT_STAT_POTENCY, new_potency)
			other_seed.set_stat(PLANT_STAT_INSTABILITY, new_instability)
			other_seed.set_stat(PLANT_STAT_YIELD, new_yield)
		if(seed.instability < 20 || !prob(70))
			continue
		var/list/new_chemicals = list()
		for(var/datum/plant_gene/reagent/gene AS in other.seed.get_reagent_genes())
			if(gene.can_add(seed))
				new_chemicals += gene
		if(!length(new_chemicals))
			continue
		var/datum/plant_gene/reagent/picked = pick(new_chemicals)
		if(picked.add_to(get_unique_seed()))
			visible_message(span_notice("[seed.display_name] picked up [lowertext(picked.name)] from [other.seed.display_name]."))

/// What fertilizer and mutagen do to the genes of a plant, on top of what they always did
/obj/machinery/hydroponics/process_reagents()
	var/list/before = list()
	for(var/datum/reagent/chemical AS in reagents?.reagent_list)
		before[chemical.type] = chemical.volume
	. = ..()
	if(!seed || dead)
		return
	for(var/chemical in before)
		var/used = before[chemical] - reagents.get_reagent_amount(chemical)
		if(used <= 0)
			continue
		var/instability = 0
		var/potency = 0
		var/yield = 0
		var/list/other_stats
		switch(chemical) // Per unit
			if(/datum/reagent/toxin/fertilizer/eznutrient)
				potency = 0.3
				yield = 0.05
				instability = 0.1
			if(/datum/reagent/toxin/fertilizer/left4zed)
				instability = 1
			if(/datum/reagent/toxin/fertilizer/robustharvest)
				potency = 0.1
				yield = 0.1
				instability = -0.5
			if(/datum/reagent/toxin/fertilizer/endurogrow)
				potency = -0.1
				yield = -0.075
				other_stats = list(PLANT_STAT_ENDURANCE = 0.35)
			if(/datum/reagent/toxin/fertilizer/liquidearthquake)
				other_stats = list(PLANT_STAT_WEED_RATE = 0.1, PLANT_STAT_WEED_CHANCE = 0.3, PLANT_STAT_PRODUCTION = -0.075)
			if(/datum/reagent/toxin/mutagen)
				instability = 2
			if(/datum/reagent/radium)
				instability = 1
			else
				continue
		instability = random_round(instability * used)
		potency = random_round(potency * used)
		yield = random_round(yield * used)
		if(!instability && !potency && !yield && !length(other_stats))
			continue
		var/datum/seed/unique_seed = get_unique_seed()
		unique_seed?.adjust_stat(PLANT_STAT_INSTABILITY, instability)
		unique_seed?.adjust_stat(PLANT_STAT_POTENCY, potency)
		unique_seed?.adjust_stat(PLANT_STAT_YIELD, yield)
		for(var/stat in other_stats)
			unique_seed?.adjust_stat(stat, random_round(other_stats[stat] * used))

/// Rounds 1.3 to 1 most of the time, and to 2 the rest of it
/proc/random_round(value)
	return FLOOR(value, 1) + prob((value - FLOOR(value, 1)) * 100)

// ---- Auto-grow ----

/obj/machinery/hydroponics/proc/set_self_sustaining(new_value)
	if(self_sustaining == new_value)
		return
	self_sustaining = new_value
	update_use_power(new_value ? ACTIVE_POWER_USE : initial(use_power))
	update_icon()

/obj/machinery/hydroponics/CtrlClick(mob/user)
	if(!anchored || !ishuman(user) || user.incapacitated() || !user.Adjacent(src))
		return ..()
	if(!self_sustaining && !powered())
		balloon_alert(user, "no power!")
		return
	set_self_sustaining(!self_sustaining)
	balloon_alert(user, "auto-grow [self_sustaining ? "on" : "off"]")

/obj/machinery/hydroponics/soil/CtrlClick(mob/user)
	return // Nothing to switch on in a pile of dirt

/obj/machinery/hydroponics/update_overlays()
	. = ..()
	if(self_sustaining)
		. += mutable_appearance('ntf_modular/icons/obj/service/hydroponics/equipment.dmi', "gaia_blessing")

/obj/machinery/hydroponics/examine(mob/user)
	. = ..()
	if(seed)
		. += span_notice("It has [seed.display_name] planted.[dead ? " It's dead!" : harvest ? " It's ready to harvest." : ""]")
	if(!istype(src, /obj/machinery/hydroponics/soil))
		. += span_notice("<b>Ctrl-click</b> it to turn auto-grow [self_sustaining ? "off" : "on"], which keeps it watered and free of weeds and pests.")

// ---- Tools ----

/obj/machinery/hydroponics/attackby(obj/item/I, mob/user, params)
	if(user.a_intent != INTENT_HARM && use_botany_tool(I, user))
		return TRUE
	var/datum/seed/old_seed = seed
	. = ..()
	if(seed != old_seed)
		grafts_taken = 0

/// Returns TRUE if that was one of our tools
/obj/machinery/hydroponics/proc/use_botany_tool(obj/item/tool, mob/user)
	if(tool.sharp && !istype(tool, /obj/item/tool/shovel) && seed?.get_gene_datum(/datum/plant_gene/trait/opium_production))
		extract_sap(tool, user)
		return TRUE
	if(istype(tool, /obj/item/secateurs))
		take_graft(user)
		return TRUE
	if(istype(tool, /obj/item/geneshears))
		shear_gene(user)
		return TRUE
	if(istype(tool, /obj/item/graft))
		apply_graft(tool, user)
		return TRUE
	if(istype(tool, /obj/item/tool/shovel) && seed)
		dig_out(tool, user)
		return TRUE
	return FALSE

/obj/machinery/hydroponics/proc/take_graft(mob/user)
	if(!seed)
		balloon_alert(user, "nothing growing!")
		return
	if(dead || !harvest)
		to_chat(user, span_warning("A plant must be ready to harvest before you can take a graft."))
		return
	if(seed.immutable > 0)
		to_chat(user, span_warning("You can't get a usable graft from [seed.display_name]."))
		return
	if(grafts_taken >= ((tray_traits & TRAY_GRAFTS) ? 3 : 1))
		to_chat(user, span_warning("You can't take any more cuttings from this plant!"))
		return
	seed.register_line()
	var/obj/item/graft/graft = new(drop_location(), seed)
	grafts_taken++
	health -= 5
	playsound(src, 'sound/items/wirecutter.ogg', 25, TRUE)
	user.visible_message(span_notice("[user] cuts a graft from [src]."), span_notice("You carefully cut a graft from [src]."))
	user.put_in_inactive_hand(graft)
	check_level_sanity()
	update_icon()

/obj/machinery/hydroponics/proc/shear_gene(mob/user)
	if(!seed || dead)
		balloon_alert(user, "nothing growing!")
		return
	if(health <= GENE_SHEAR_MIN_HEALTH)
		to_chat(user, span_warning("This plant looks too unhealthy to be sheared right now."))
		return
	if(seed.immutable > 0)
		to_chat(user, span_warning("[seed.display_name] can't be changed."))
		return
	var/list/options = list()
	for(var/datum/plant_gene/gene AS in seed.genes + seed.get_reagent_genes())
		if(gene.mutability_flags & PLANT_GENE_REMOVABLE)
			options[gene.get_name()] = TRUE
	if(!length(options))
		to_chat(user, span_warning("There is nothing to cut out of this plant."))
		return
	var/choice = tgui_input_list(user, "What do you want to cut out of [seed.display_name]?", "Botanogenetic shears", options)
	if(!options[choice] || QDELETED(src) || !user.Adjacent(src) || user.incapacitated() || !istype(user.get_active_held_item(), /obj/item/geneshears))
		return
	cut_gene(choice, user)

/// Cuts out the trait or chemical with this name
/obj/machinery/hydroponics/proc/cut_gene(gene_name, mob/user)
	if(health <= GENE_SHEAR_MIN_HEALTH)
		return FALSE
	var/datum/seed/unique_seed = get_unique_seed()
	if(!unique_seed)
		return FALSE
	for(var/datum/plant_gene/gene AS in unique_seed.genes + unique_seed.get_reagent_genes())
		if(gene.get_name() != gene_name || !(gene.mutability_flags & PLANT_GENE_REMOVABLE))
			continue
		gene.remove_from(unique_seed)
		health -= 15
		playsound(src, 'sound/items/wirecutter.ogg', 25, TRUE)
		to_chat(user, span_notice("You carefully shear [lowertext(gene_name)] off [seed.display_name], leaving the plant looking weaker."))
		check_level_sanity()
		update_icon()
		return TRUE
	return FALSE

/obj/machinery/hydroponics/proc/apply_graft(obj/item/graft/graft, mob/user)
	if(!seed)
		if(!(tray_traits & TRAY_GRAFTS))
			to_chat(user, span_warning("A graft needs another plant to grow on, or a soil that lets it grow roots."))
			return
		plant_seed(graft.plant)
		to_chat(user, span_notice("You plant [graft]."))
		qdel(graft)
		return
	var/datum/seed/unique_seed = get_unique_seed()
	if(!unique_seed)
		to_chat(user, span_warning("The graft doesn't take."))
		return
	var/graft_type = graft.plant.graft_gene
	var/datum/plant_gene/trait/trait = new graft_type
	if(trait.add_to(unique_seed))
		to_chat(user, span_notice("You carefully graft the cutting onto [seed.display_name], granting it [lowertext(trait.get_name())]."))
	else
		to_chat(user, span_notice("You graft the cutting onto [seed.display_name]. It already has a trait like that, but it may still get stronger."))
	for(var/stat in list(PLANT_STAT_LIFESPAN, PLANT_STAT_ENDURANCE, PLANT_STAT_YIELD, PLANT_STAT_WEED_RATE, PLANT_STAT_WEED_CHANCE, PLANT_STAT_PRODUCTION))
		var/ours = unique_seed.get_stat(stat)
		var/theirs = graft.plant.get_stat(stat)
		if(theirs > ours)
			unique_seed.set_stat(stat, round(ours + (theirs - ours) * 2 / 3))
	qdel(graft)
	update_icon()

/obj/machinery/hydroponics/proc/dig_out(obj/item/tool/shovel/shovel, mob/user)
	if(shovel.folded)
		return
	user.visible_message(span_notice("[user] starts digging out [seed.display_name]..."), span_notice("You start digging out [seed.display_name]..."))
	playsound(src, 'sound/weapons/shovel.ogg', 25, TRUE)
	if(!do_after(user, 5 SECONDS, TRUE, src, BUSY_ICON_BUILD) || !seed)
		return
	to_chat(user, span_notice("You dig out [seed.display_name]."))
	clear_plant()

/obj/machinery/hydroponics/proc/clear_plant()
	seed = null
	dead = FALSE
	harvest = FALSE
	age = 0
	sampled = FALSE
	grafts_taken = 0
	yield_mod = 0
	mutation_mod = 0
	weedlevel = 0
	check_level_sanity()
	update_icon()
