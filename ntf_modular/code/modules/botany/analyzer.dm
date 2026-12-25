// The plant analyzer, now with everything there is to know about genes

/// Finds the plant in or behind something: a tray, a packet, a graft or something that was harvested
/proc/get_plant_of(atom/thing)
	if(istype(thing, /obj/machinery/hydroponics))
		var/obj/machinery/hydroponics/tray = thing
		return tray.seed
	if(istype(thing, /obj/item/seeds))
		var/obj/item/seeds/packet = thing
		return packet.seed
	if(isitem(thing))
		var/obj/item/product = thing
		return product.get_plant_seed()

/obj/item/tool/analyzer/plant_analyzer/afterattack(obj/target, mob/user, flag)
	if(!flag || istype(target, /obj/structure/rack) || istype(target, /obj/structure/table))
		return
	var/datum/seed/plant = get_plant_of(target)
	if(!plant && !istype(target, /obj/machinery/hydroponics))
		to_chat(user, span_warning("[src] can tell you nothing about [target]."))
		return
	user.visible_message(span_notice("[user] runs the scanner over [target]."))
	playsound(src, 'sound/machines/click.ogg', 15, TRUE)
	var/datum/browser/popup = new(user, "plant_analyzer", "<div align='center'>Plant data for [target]</div>", 450, 650)
	popup.set_content(get_report(target, plant))
	popup.open()

/obj/item/tool/analyzer/plant_analyzer/proc/get_report(obj/target, datum/seed/plant)
	var/list/dat = list()
	var/obj/machinery/hydroponics/tray = target
	if(istype(tray))
		dat += "<h2>Tray</h2><table>"
		dat += "<tr><td><b>Water</b></td><td>[round(tray.waterlevel, 0.1)] / 100</td></tr>"
		dat += "<tr><td><b>Nutrients</b></td><td>[round(tray.nutrilevel, 0.1)] / 10</td></tr>"
		dat += "<tr><td><b>Weeds</b></td><td>[round(tray.weedlevel, 0.1)] / 10</td></tr>"
		dat += "<tr><td><b>Pests</b></td><td>[round(tray.pestlevel, 0.1)] / 10</td></tr>"
		dat += "<tr><td><b>Toxins</b></td><td>[round(tray.toxins, 0.1)] / 10</td></tr>"
		if(plant)
			dat += "<tr><td><b>Plant health</b></td><td>[tray.dead ? "dead" : "[round(tray.health)] / [plant.endurance]"]</td></tr>"
			dat += "<tr><td><b>Plant age</b></td><td>[tray.age]</td></tr>"
			dat += "<tr><td><b>Grafts taken</b></td><td>[tray.grafts_taken]</td></tr>"
		dat += "</table>"
	if(!plant)
		return dat.Join()

	dat += "<h2>[capitalize(plant.display_name)]</h2><table>"
	for(var/datum/plant_gene/core/gene AS in plant.get_core_genes())
		dat += "<tr><td><b>[gene.stat]</b></td><td>[gene.value]</td></tr>"
	dat += "<tr><td><b>Maturation time</b></td><td>[plant.maturation]</td></tr></table>"

	dat += "<h2>Traits</h2>"
	if(!length(plant.genes))
		dat += "None.<br>"
	for(var/datum/plant_gene/trait/gene AS in plant.genes)
		dat += "<b>[gene.get_name()]</b>: [gene.description]<br>"
	var/datum/plant_gene/trait/graft_gene = plant.graft_gene
	dat += "A graft of this passes on <b>[initial(graft_gene.name)]</b>.<br>"

	dat += "<h2>Chemical genes</h2>"
	if(!length(plant.chems))
		dat += "None.<br>"
	for(var/datum/plant_gene/reagent/gene AS in plant.get_reagent_genes())
		dat += "[gene.get_name()]<br>"

	if(!istype(tray) && length(target.reagents?.reagent_list))
		dat += "<h2>This sample contains</h2>"
		for(var/datum/reagent/chemical AS in target.reagents.reagent_list)
			dat += "[chemical.name], [round(chemical.volume, 0.1)] unit\s<br>"

	var/list/mutations = list()
	for(var/mutant in plant.mutants)
		var/datum/seed/other = GLOB.seed_types[mutant]
		if(other)
			mutations += other.display_name
	if(length(mutations))
		dat += "<h2>Can mutate into</h2>[mutations.Join(", ")]<br>"

	dat += "<h2>Growing conditions</h2>"
	if(plant.immutable == -1)
		dat += "This plant is highly mutable.<br>"
	else if(plant.immutable > 0)
		dat += "This plant does not possess genetics that are alterable.<br>"
	if(!plant.requires_nutrients)
		dat += "It needs no nutrients.<br>"
	else if(plant.nutrient_consumption < 0.05)
		dat += "It consumes a small amount of nutrient fluid.<br>"
	else if(plant.nutrient_consumption > 0.2)
		dat += "It requires a heavy supply of nutrient fluid.<br>"
	else
		dat += "It requires a supply of nutrient fluid.<br>"
	if(!plant.requires_water)
		dat += "It needs no water.<br>"
	else if(plant.water_consumption < 1)
		dat += "It requires very little water.<br>"
	else if(plant.water_consumption > 5)
		dat += "It requires a large amount of water.<br>"
	else
		dat += "It requires a stable supply of water.<br>"
	for(var/list/tolerance AS in list(list("toxins", plant.toxins_tolerance), list("pests", plant.pest_tolerance), list("weeds", plant.weed_tolerance)))
		if(tolerance[2] < 3)
			dat += "It is highly sensitive to [tolerance[1]].<br>"
		else if(tolerance[2] > 6)
			dat += "It is remarkably resistant to [tolerance[1]].<br>"
	switch(plant.spread)
		if(1)
			dat += "It is capable of growing beyond the confines of a tray.<br>"
		if(2)
			dat += "It is a robust and vigorous vine that will spread rapidly.<br>"
	if(plant.carnivorous > 1)
		dat += "It is carnivorous and poses a significant threat to living things around it.<br>"
	if(plant.parasite)
		dat += "It is capable of parasitizing and gaining sustenance from tray weeds.<br>"
	return dat.Join()
