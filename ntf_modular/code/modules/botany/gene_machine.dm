/**
 * Moves genes between seeds and disks. tgstation had this until 2020, when shears and grafts took its place.
 * Here you get both.
 */
/obj/machinery/plantgenes
	name = "plant DNA manipulator"
	desc = "An advanced device designed to manipulate plant genetic makeup."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "dnamod"
	density = TRUE
	anchored = TRUE
	wrenchable = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 40
	active_power_usage = 400
	var/obj/item/seeds/packet
	var/obj/item/disk/plantgene/disk
	/// What is about to be done, waiting for somebody to confirm it: list(what, gene)
	var/list/pending

/obj/machinery/plantgenes/Destroy()
	packet?.forceMove(drop_location())
	disk?.forceMove(drop_location())
	return ..()

/obj/machinery/plantgenes/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == packet)
		packet = null
	else if(gone == disk)
		disk = null
	else
		return
	pending = null
	if(!QDELETED(src))
		update_appearance(UPDATE_ICON)

/obj/machinery/plantgenes/power_change()
	. = ..()
	update_appearance(UPDATE_ICON)

/obj/machinery/plantgenes/update_icon_state()
	. = ..()
	icon_state = is_operational() ? "dnamod" : "dnamod-off"

/obj/machinery/plantgenes/update_overlays()
	. = ..()
	if(packet)
		. += "dnamod-dna"

/obj/machinery/plantgenes/examine(mob/user)
	. = ..()
	. += span_notice("It holds [packet || "no seeds"] and [disk || "no disk"]. <b>Right click</b> it with an empty hand to take them out.")

/obj/machinery/plantgenes/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return
	if(istype(I, /obj/item/seeds))
		var/obj/item/seeds/new_packet = I
		if(!new_packet.seed || new_packet.seed.immutable > 0)
			to_chat(user, span_warning("[I] is not compatible with our genetics technology."))
			return TRUE
		if(!user.transferItemToLoc(I, src))
			return TRUE
		var/obj/item/old_packet = packet
		if(old_packet)
			old_packet.forceMove(drop_location())
			user.put_in_hands(old_packet)
		packet = new_packet
	else if(istype(I, /obj/item/disk/plantgene))
		if(!user.transferItemToLoc(I, src))
			return TRUE
		var/obj/item/old_disk = disk
		if(old_disk)
			old_disk.forceMove(drop_location())
			user.put_in_hands(old_disk)
		disk = I
	else
		return
	pending = null
	balloon_alert(user, "inserted")
	update_appearance(UPDATE_ICON)
	interact(user)
	return TRUE

/obj/machinery/plantgenes/attack_hand_alternate(mob/living/user)
	. = ..()
	if(.)
		return
	for(var/obj/item/thing in list(packet, disk))
		thing.forceMove(drop_location())
		user.put_in_hands(thing)
	return TRUE

/// Every gene of the loaded seeds: list(stats, chemicals, traits)
/obj/machinery/plantgenes/proc/get_genes()
	var/datum/seed/plant = packet.seed
	return list("Stats" = plant.get_core_genes(), "Chemicals" = plant.get_reagent_genes(), "Traits" = plant.genes)

/// Finds a gene by what it's called in the window
/obj/machinery/plantgenes/proc/find_gene(gene_name)
	if(!packet)
		return
	var/list/groups = get_genes()
	for(var/group in groups)
		for(var/datum/plant_gene/gene AS in groups[group])
			if(gene.get_name() == gene_name)
				return gene

/obj/machinery/plantgenes/proc/can_extract(datum/plant_gene/gene)
	return disk && !disk.read_only && (gene.mutability_flags & PLANT_GENE_EXTRACTABLE)

/obj/machinery/plantgenes/proc/can_replace(datum/plant_gene/core/gene)
	var/datum/plant_gene/core/new_gene = disk?.gene
	return istype(gene) && istype(new_gene) && gene.stat == new_gene.stat && gene.value != new_gene.value

/obj/machinery/plantgenes/proc/can_insert()
	return packet && disk?.gene && !istype(disk.gene, /datum/plant_gene/core) && disk.gene.can_add(packet.seed)

/obj/machinery/plantgenes/interact(mob/user)
	. = ..()
	if(.)
		return
	var/datum/browser/popup = new(user, "plantdna", "Plant DNA Manipulator", 450, 600, src)
	popup.set_content(get_window())
	popup.open()
	return TRUE

/obj/machinery/plantgenes/proc/make_link(action, datum/plant_gene/gene, text)
	return "<a href='byond://?src=[REF(src)];op=[action];gene=[url_encode(gene?.get_name())]'>[text]</a> "

/obj/machinery/plantgenes/proc/get_window()
	var/list/dat = list()
	if(pending)
		var/operation = pending[1]
		var/gene_name = pending[2]
		dat += "<h3>Confirm Operation</h3><div class='statusDisplay'>"
		switch(operation)
			if("extract")
				dat += "Copy <b>[gene_name]</b> from [packet] onto the disk?<br><span class='bad'>The seeds will be destroyed in the process!</span>"
			if("remove")
				dat += "Remove <b>[gene_name]</b> from [packet]?"
			if("replace")
				dat += "Replace <b>[gene_name]</b> with <b>[disk.gene.get_name()]</b>?"
			if("insert")
				dat += "Insert <b>[disk.gene.get_name()]</b> into [packet]?"
		dat += "</div><a href='byond://?src=[REF(src)];confirm=1'>Confirm</a> <a href='byond://?src=[REF(src)];abort=1'>Abort</a>"
		return dat.Join()

	dat += "<div class='statusDisplay'>"
	dat += "<b>Plant sample:</b> [packet ? "[packet] <a href='byond://?src=[REF(src)];eject=seeds'>Eject</a>" : "none"]<br>"
	dat += "<b>Data disk:</b> [disk ? "[disk.gene ? disk.gene.get_name() : "empty"][disk.read_only ? " (write-protected)" : ""] <a href='byond://?src=[REF(src)];eject=disk'>Eject</a>" : "none"]"
	dat += "</div>"
	if(!packet)
		dat += "<br>Insert a packet of seeds to use this device. To move genes you also need a plant data disk."
		return dat.Join()
	var/list/groups = get_genes()
	for(var/group in groups)
		dat += "<h3>[group]</h3><div class='statusDisplay'><table>"
		for(var/datum/plant_gene/gene AS in groups[group])
			dat += "<tr><td width='240px'>[gene.get_name()]</td><td>"
			if(can_extract(gene))
				dat += make_link("extract", gene, "Extract")
			if(can_replace(gene))
				dat += make_link("replace", gene, "Replace")
			if(gene.mutability_flags & PLANT_GENE_REMOVABLE)
				dat += make_link("remove", gene, "Remove")
			dat += "</td></tr>"
		dat += "</table>"
		if(!length(groups[group]))
			dat += "None detected."
		dat += "</div>"
	if(can_insert())
		dat += "<br>[make_link("insert", null, "Insert: [disk.gene.get_name()]")]"
	return dat.Join()

/obj/machinery/plantgenes/Topic(href, list/href_list)
	. = ..()
	if(.)
		return
	if(!is_operational())
		return
	if(href_list["abort"])
		pending = null
	else if(href_list["confirm"])
		if(pending)
			finish_operation(pending[1], pending[2], usr)
			pending = null
	else if(href_list["eject"])
		var/obj/item/thing = href_list["eject"] == "disk" ? disk : packet
		if(thing)
			thing.forceMove(drop_location())
			usr.put_in_hands(thing)
	else if(href_list["op"] && packet)
		if(can_do(href_list["op"], href_list["gene"]))
			pending = list(href_list["op"], href_list["gene"])
	interact(usr)

/obj/machinery/plantgenes/proc/can_do(operation, gene_name)
	if(!packet)
		return FALSE
	if(operation == "insert")
		return can_insert()
	var/datum/plant_gene/gene = find_gene(gene_name)
	if(!gene)
		return FALSE
	switch(operation)
		if("extract")
			return can_extract(gene)
		if("replace")
			return can_replace(gene)
		if("remove")
			return gene.mutability_flags & PLANT_GENE_REMOVABLE
	return FALSE

/obj/machinery/plantgenes/proc/finish_operation(operation, gene_name, mob/user)
	if(!can_do(operation, gene_name))
		return FALSE
	var/datum/plant_gene/gene = find_gene(gene_name)
	if(operation == "extract")
		disk.gene = gene.copy()
		disk.update_appearance()
		var/obj/item/used_packet = packet
		qdel(used_packet)
		done(user)
		return TRUE
	packet.seed = packet.seed.make_unique(modified = TRUE)
	if(operation == "remove")
		gene = find_gene(gene_name) // The one on the copy
		gene.remove_from(packet.seed)
	else
		var/datum/plant_gene/new_gene = disk.gene.copy()
		new_gene.add_to(packet.seed)
	packet.update_appearance()
	done(user)
	return TRUE

/obj/machinery/plantgenes/proc/done(mob/user)
	use_power(active_power_usage)
	playsound(src, 'sound/machines/ping.ogg', 25, TRUE)
	update_appearance(UPDATE_ICON)
	log_game("[key_name(user)] changed plant genes in [src] at [AREACOORD(src)]: [packet ? "[packet]" : "[disk]"].")

// ---- The older machines ----
// These stand around on many maps with everything working except a window to use them with.

/obj/machinery/botany
	/// Whoever used this last, to show them the result
	var/datum/weakref/last_user

/obj/machinery/botany/interact(mob/user)
	. = ..()
	if(.)
		return
	var/datum/browser/popup = new(user, "botany_machine", capitalize(name), 450, 500, src)
	popup.set_content(get_window())
	popup.open()
	return TRUE

/obj/machinery/botany/proc/get_window()
	var/list/dat = list("<div class='statusDisplay'>")
	dat += "<b>Seeds:</b> [seed ? "[seed] <a href='byond://?src=[REF(src)];eject_packet=1'>Eject</a>" : "none"]<br>"
	dat += "<b>Disk:</b> [loaded_disk ? "[loaded_disk] <a href='byond://?src=[REF(src)];eject_disk=1'>Eject</a>" : "none"]</div><br>"
	if(active)
		dat += "The machine is working..."
	return dat.Join()

/obj/machinery/botany/finished_task()
	. = ..()
	refresh_window(last_user?.resolve())

/obj/machinery/botany/Topic(href, href_list)
	if(active || (href_list["get_gene"] && !GLOB.gene_tag_masks[href_list["get_gene"]]))
		return TRUE
	. = ..()
	if(.)
		return
	last_user = WEAKREF(usr)
	addtimer(CALLBACK(src, PROC_REF(refresh_window), usr), 1) // Once whatever was clicked on is done

/obj/machinery/botany/proc/refresh_window(mob/user)
	if(!QDELETED(user) && user.Adjacent(src))
		interact(user)

/obj/machinery/botany/extractor/get_window()
	. = ..()
	if(active)
		return
	if(seed)
		. += "<a href='byond://?src=[REF(src)];scan_genome=1'>Process the genome</a> This destroys the seeds."
	if(!genetics)
		. += "<br>No genome loaded."
		return
	. += "<br>Genome of <b>[genetics.display_name]</b>, [degradation]% degraded. <a href='byond://?src=[REF(src)];clear_buffer=1'>Clear</a><br>"
	if(!loaded_disk)
		. += "Insert an empty flora data disk to copy genes."
		return
	for(var/gene in GLOB.gene_tag_masks)
		. += "Gene [GLOB.gene_tag_masks[gene]] <a href='byond://?src=[REF(src)];get_gene=[gene]'>Extract</a><br>"

/obj/machinery/botany/editor/get_window()
	. = ..()
	if(active)
		return
	if(!seed || !loaded_disk)
		. += "Insert seeds and a flora data disk with a gene on it."
		return
	. += "The seeds are [min(seed.modified, 100)]% likely to be ruined by this.<br>"
	for(var/datum/plantgene/gene AS in loaded_disk.genes)
		. += "Gene [GLOB.gene_tag_masks[gene.genetype]] from [loaded_disk.genesource] "
	. += "<a href='byond://?src=[REF(src)];apply_gene=1'>Apply</a>"
