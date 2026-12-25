// The seed extractor also stores seeds, sorted by what they can do

/obj/machinery/seed_extractor
	/// How many packets fit in here
	var/max_seeds = 1000

/obj/machinery/seed_extractor/examine(mob/user)
	. = ..()
	. += span_notice("It holds [length(contents)] of [max_seeds] packets of seeds. Put in packets or a whole plant bag to store them, and <b>use it with an empty hand</b> to take some out.")

/obj/machinery/seed_extractor/Destroy()
	for(var/obj/item/seeds/packet in src)
		packet.forceMove(drop_location())
	return ..()

/obj/machinery/seed_extractor/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/seeds))
		if(length(contents) >= max_seeds)
			balloon_alert(user, "full!")
		else if(user.transferItemToLoc(I, src))
			balloon_alert(user, "stored")
		return TRUE
	if(istype(I, /obj/item/storage/bag/plants))
		var/stored = 0
		for(var/obj/item/seeds/packet in I)
			if(length(contents) >= max_seeds)
				break
			if(I.storage_datum.remove_from_storage(packet, src, user))
				stored++
		balloon_alert(user, "[stored] packet\s stored")
		return TRUE
	return ..()

/// Packets that are alike, in the form text = list of packets
/obj/machinery/seed_extractor/proc/get_piles()
	. = list()
	for(var/obj/item/seeds/packet in src)
		var/datum/seed/plant = packet.seed
		if(!plant)
			continue
		var/list/traits = list()
		for(var/datum/plant_gene/gene AS in plant.genes + plant.get_reagent_genes())
			traits += gene.get_name()
		var/list/row = list(capitalize(plant.seed_name), plant.potency, plant.yield, plant.production, plant.maturation, plant.endurance, plant.lifespan, plant.instability, traits.Join(", "))
		var/key = "<td>[row.Join("</td><td>")]</td>"
		if(!.[key])
			.[key] = list()
		.[key] += packet

/obj/machinery/seed_extractor/interact(mob/user)
	. = ..()
	if(.)
		return
	var/list/dat = list()
	var/list/piles = get_piles()
	if(!length(piles))
		dat += "There are no seeds in here."
	else
		dat += "<table><tr><th>[list("Name", "Potency", "Yield", "Production", "Maturation", "Endurance", "Lifespan", "Instability", "Genes", "").Join("</th><th>")]</th></tr>"
		for(var/key in sort_list(assoc_to_keys(piles)))
			var/list/packets = piles[key]
			dat += "<tr>[key]<td><a href='byond://?src=[REF(src)];take=[REF(packets[1])]'>Take ([length(packets)])</a></td></tr>"
		dat += "</table>"
	var/datum/browser/popup = new(user, "seed_extractor", "Seed Storage", 900, 500, src)
	popup.set_content(dat.Join())
	popup.open()
	return TRUE

/obj/machinery/seed_extractor/Topic(href, list/href_list)
	. = ..()
	if(.)
		return
	if(href_list["take"])
		var/obj/item/seeds/packet = locate(href_list["take"]) in src
		if(packet)
			packet.forceMove(drop_location())
			usr.put_in_hands(packet)
		interact(usr)
