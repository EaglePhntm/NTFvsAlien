/*
 * The vendors in the base of the Cult of Evolution belong to its church front.
 * They don't shout slogans, and they don't look like they came from a marine ship or a shopping centre.
 */

/// What vendors are called in the church. The most specific type counts.
GLOBAL_LIST_INIT(church_vendor_names, list(
	/obj/machinery/vending/weapon = "church weapon stash",
	/obj/machinery/vending/uniform_supply = "church vestment rack",
	/obj/machinery/vending/armor_supply = "church armor rack",
	/obj/machinery/vending/medical = "church medicine cabinet",
	/obj/machinery/vending/MarineMed = "church infirmary supplies",
	/obj/machinery/vending/engivend = "church maintenance supplies",
	/obj/machinery/vending/tool = "church tool cabinet",
	/obj/machinery/vending/dinnerware = "church tableware",
	/obj/machinery/vending/marineFood = "church soup kitchen",
	/obj/machinery/vending/snack = "church snack machine",
	/obj/machinery/vending/cola = "church drinks machine",
	/obj/machinery/vending/coffee = "church hot drinks machine",
	/obj/machinery/vending/boozeomat = "church wine cellar",
	/obj/machinery/vending/cigarette = "church cigarette machine",
	/obj/machinery/vending/hydronutrients = "church garden fertilizer",
	/obj/machinery/vending/hydroseeds = "church garden seeds",
	/obj/machinery/marine_selector/clothes/synth = "church synthetic wardrobe",
))

/// Gives this its church name, if it is in the church. Returns TRUE if it is.
/obj/machinery/proc/join_church()
	if(!istype(get_area(src), /area/antag_ship/cult_base))
		return FALSE
	var/best_match
	for(var/vendor_type in GLOB.church_vendor_names)
		if(istype(src, vendor_type) && (!best_match || ispath(vendor_type, best_match)))
			best_match = vendor_type
	if(best_match)
		name = GLOB.church_vendor_names[best_match]
	return TRUE

/obj/machinery/vending/Initialize(mapload, ...)
	if(join_church())
		shut_up = TRUE
	return ..()

/obj/machinery/marine_selector/Initialize(mapload)
	. = ..()
	join_church()

/obj/machinery/vending/uniform_supply/icc/cult
	name = "church vestment rack"
	shut_up = TRUE

/obj/machinery/vending/armor_supply/icc/cult
	name = "church armor rack"
	shut_up = TRUE

/obj/machinery/vending/medical/cult
	name = "church medicine cabinet"
	shut_up = TRUE

/obj/machinery/vending/MarineMed/icc/cult
	name = "church infirmary supplies"
	shut_up = TRUE

/obj/machinery/vending/weapon/cult
	shut_up = TRUE

/obj/machinery/vending/engivend/cult
	name = "church maintenance supplies"
	shut_up = TRUE

/obj/machinery/quick_vendor/cult
	name = "church outfitter"

/obj/machinery/loadout_vendor/cult
	name = "church loadout wardrobe"
