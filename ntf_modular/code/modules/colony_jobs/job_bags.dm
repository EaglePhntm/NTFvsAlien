// Work bags from tgstation. Each one only takes the things of one trade, but takes a lot of them.

/obj/item/storage/bag/chemistry
	name = "chemistry bag"
	desc = "A bag for storing pills, vials and bottles."
	icon = 'ntf_modular/icons/obj/bags.dmi'
	icon_state = "chembag"
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')
	worn_icon_state = "chembag"
	w_class = WEIGHT_CLASS_NORMAL
	storage_type = /datum/storage/bag/chemistry

/datum/storage/bag/chemistry
	storage_slots = 50
	max_storage_space = 200
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/storage/bag/chemistry/New(atom/parent)
	. = ..()
	set_holdable(list(
		/obj/item/reagent_containers/pill,
		/obj/item/storage/pill_bottle,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/reagent_containers/glass/bottle,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/hypospray/autoinjector,
	))

/obj/item/storage/bag/bio
	name = "bio bag"
	desc = "A bag for the safe transportation and disposal of biowaste, organs and blood."
	icon = 'ntf_modular/icons/obj/bags.dmi'
	icon_state = "biobag"
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')
	worn_icon_state = "biobag"
	w_class = WEIGHT_CLASS_NORMAL
	storage_type = /datum/storage/bag/bio

/datum/storage/bag/bio
	storage_slots = 25
	max_storage_space = 200
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/storage/bag/bio/New(atom/parent)
	. = ..()
	set_holdable(list(
		/obj/item/organ,
		/obj/item/limb,
		/obj/item/healthanalyzer,
		/obj/item/reagent_containers/blood,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/reagent_containers/glass/bottle,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/hypospray/autoinjector,
		/obj/item/reagent_containers/food/snacks/monkeycube,
	))

/obj/item/storage/bag/science
	name = "science bag"
	desc = "A bag for the storage and transport of research samples."
	icon = 'ntf_modular/icons/obj/bags.dmi'
	icon_state = "xenobag"
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')
	worn_icon_state = "xenobag"
	w_class = WEIGHT_CLASS_NORMAL
	storage_type = /datum/storage/bag/science

/datum/storage/bag/science
	storage_slots = 25
	max_storage_space = 200
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/storage/bag/science/New(atom/parent)
	. = ..()
	set_holdable(list(
		/obj/item/research_product,
		/obj/item/research_resource,
		/obj/item/organ,
		/obj/item/limb,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/reagent_containers/glass/bottle,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/food/snacks/monkeycube,
	))

/obj/item/storage/bag/construction
	name = "construction bag"
	desc = "A bag for storing small construction components."
	icon = 'ntf_modular/icons/obj/bags.dmi'
	icon_state = "construction_bag"
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')
	worn_icon_state = "construction_bag"
	equip_slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_POCKET
	w_class = WEIGHT_CLASS_NORMAL
	storage_type = /datum/storage/bag/construction

/datum/storage/bag/construction
	storage_slots = 50
	max_storage_space = 100
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/storage/bag/construction/New(atom/parent)
	. = ..()
	set_holdable(list(
		/obj/item/assembly,
		/obj/item/circuitboard,
		/obj/item/stock_parts,
		/obj/item/frame,
		/obj/item/cell,
		/obj/item/light_bulb,
		/obj/item/stack/cable_coil,
		/obj/item/stack/rods,
	))

/obj/item/storage/bag/books
	name = "book bag"
	desc = "A bag for books and paperwork."
	icon = 'ntf_modular/icons/obj/bags.dmi'
	icon_state = "bookbag"
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')
	worn_icon_state = "bookbag"
	w_class = WEIGHT_CLASS_NORMAL
	storage_type = /datum/storage/bag/books

/datum/storage/bag/books
	storage_slots = 14
	max_storage_space = 60
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/storage/bag/books/New(atom/parent)
	. = ..()
	set_holdable(list(
		/obj/item/book,
		/obj/item/paper,
		/obj/item/clipboard,
		/obj/item/tool/pen,
	))

/obj/item/storage/bag/ore/holding
	name = "mining satchel of holding"
	desc = "A revolution in convenience, this satchel allows for huge amounts of ore storage."
	icon = 'ntf_modular/icons/obj/bags.dmi'
	icon_state = "satchel_bspace"
	storage_type = /datum/storage/bag/ore/holding

/datum/storage/bag/ore/holding
	storage_slots = 250
	max_storage_space = 1000

/obj/item/storage/bag/trash/holding
	name = "trash bag of holding"
	desc = "The latest and greatest in custodial convenience, a trash bag that can hold vast quantities of garbage."
	icon = 'ntf_modular/icons/obj/bags.dmi'
	icon_state = "bluetrashbag"
	worn_icon_state = "bluetrashbag"
	storage_type = /datum/storage/bag/trash/holding

/obj/item/storage/bag/trash/holding/update_icon_state()
	. = ..()
	icon_state = "bluetrashbag"

/datum/storage/bag/trash/holding
	max_w_class = WEIGHT_CLASS_NORMAL
	storage_slots = 60
	max_storage_space = 200

// The older bags had no picture on the belt.
/obj/item/storage/bag/ore
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')
	worn_icon_state = "satchel"

/obj/item/storage/bag/plants
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')
	worn_icon_state = "plantbag"

/obj/item/storage/bag/trash
	worn_icon_list = list(slot_belt_str = 'ntf_modular/icons/mob/bags_worn.dmi')

// ---- Getting them ----

/datum/crafting_recipe/work_bag
	name = "Chemistry Bag"
	result = /obj/item/storage/bag/chemistry
	time = 4 SECONDS
	reqs = list(/obj/item/stack/sheet/cloth = 4)
	category = CAT_MISC

/datum/crafting_recipe/work_bag/bio
	name = "Bio Bag"
	result = /obj/item/storage/bag/bio

/datum/crafting_recipe/work_bag/science
	name = "Science Bag"
	result = /obj/item/storage/bag/science

/datum/crafting_recipe/work_bag/construction
	name = "Construction Bag"
	result = /obj/item/storage/bag/construction

/datum/crafting_recipe/work_bag/books
	name = "Book Bag"
	result = /obj/item/storage/bag/books

/datum/crafting_recipe/work_bag/plants
	name = "Plant Bag"
	result = /obj/item/storage/bag/plants

/datum/supply_packs/engineering/work_bags
	name = "Assorted work bags"
	contains = list(
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/bag/bio,
		/obj/item/storage/bag/science,
		/obj/item/storage/bag/construction,
		/obj/item/storage/bag/books,
		/obj/item/storage/bag/plants,
		/obj/item/storage/bag/trash,
	)
	cost = 30

/datum/supply_packs/engineering/holding_bags
	name = "Bags of holding"
	contains = list(
		/obj/item/storage/bag/ore/holding,
		/obj/item/storage/bag/trash/holding,
	)
	cost = 150

/obj/structure/closet/secure_closet/chemical/PopulateContents()
	. = ..()
	new /obj/item/storage/bag/chemistry(src)

/obj/structure/closet/secure_closet/medical1/PopulateContents()
	. = ..()
	new /obj/item/storage/bag/bio(src)

/obj/structure/closet/secure_closet/scientist/PopulateContents()
	. = ..()
	new /obj/item/storage/bag/science(src)

// Miners all start with a pickaxe and a satchel. The heavy hammer moves to the other hand.
/datum/outfit/job/survivor/miner
	l_hand = /obj/item/tool/pickaxe
	r_hand = /obj/item/weapon/twohanded/sledgehammer
	belt = /obj/item/storage/bag/ore

/datum/outfit/job/civindep/miner
	l_hand = /obj/item/tool/pickaxe
	r_hand = /obj/item/weapon/twohanded/sledgehammer
	belt = /obj/item/storage/bag/ore

/datum/outfit/job/eastvietzhuan/miner
	belt = /obj/item/storage/bag/ore

/datum/outfit/job/survivor/botanist
	belt = /obj/item/storage/bag/plants

/datum/outfit/job/civindep/botanist
	belt = /obj/item/storage/bag/plants

/datum/outfit/job/eastvietzhuan/botanist
	belt = /obj/item/storage/bag/plants

/datum/outfit/job/survivor/chemist
	l_hand = /obj/item/storage/bag/chemistry

/datum/outfit/job/civindep/chemist
	l_hand = /obj/item/storage/bag/chemistry

/datum/outfit/job/survivor/doctor
	l_hand = /obj/item/storage/bag/bio

/datum/outfit/job/civindep/doctor
	l_hand = /obj/item/storage/bag/bio

/datum/outfit/job/eastvietzhuan/doctor
	l_hand = /obj/item/storage/bag/bio

/datum/outfit/job/survivor/scientist
	belt = /obj/item/storage/bag/science

/datum/outfit/job/civindep/scientist
	belt = /obj/item/storage/bag/science

/datum/outfit/job/survivor/atmos
	l_hand = /obj/item/storage/bag/construction

/datum/outfit/job/civindep/atmos
	l_hand = /obj/item/storage/bag/construction

/datum/outfit/job/eastvietzhuan/technician
	belt = /obj/item/storage/bag/construction

/datum/outfit/job/survivor/roboticist
	l_hand = /obj/item/storage/bag/construction

/datum/outfit/job/civindep/roboticist
	l_hand = /obj/item/storage/bag/construction

/datum/outfit/job/civindep/officeworker
	belt = /obj/item/storage/bag/books

/datum/outfit/job/eastvietzhuan/archaelogist
	belt = /obj/item/storage/bag/books
	r_hand = /obj/item/tool/shovel
