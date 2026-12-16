/*
 * What items are worth to the destructive analyzer.
 *
 * Deconstructing an item gives its points the first time a faction deconstructs that kind of item.
 * Artifacts also give insight toward the hidden techs every time; which artifact kinds reveal which
 * hidden tech is rolled each round (see /datum/rnd_node/var/possible_sources).
 *
 * Entries match subtypes too; the most specific entry wins. Text paths are allowed for types that
 * may not exist in every codebase. Add new loot (intel, xenoarchaeology finds...) here.
 */

/// Artifact kinds, and the name players see for them.
GLOBAL_LIST_INIT(rnd_artifact_kinds, list(
	RND_ARTIFACT_INTEL = "intel",
	RND_ARTIFACT_EXCAVATION = "excavation finds",
	RND_ARTIFACT_ALIEN = "alien remains",
	RND_ARTIFACT_SALVAGE = "advanced salvage",
))

/// type -> list(points, artifact kind or null, insight). Built by rnd_item_value_table().
GLOBAL_LIST_EMPTY(rnd_item_values)

/proc/rnd_item_value_table()
	if(length(GLOB.rnd_item_values))
		return GLOB.rnd_item_values
	var/list/entries = list(
		// Artifacts: map loot, intel and alien remains. Insight reveals hidden techs.
		/obj/item/disk/intel_disk = list(300, RND_ARTIFACT_INTEL, 3),
		/obj/item/disk/data = list(60, RND_ARTIFACT_INTEL, 1),
		/obj/item/research_resource/money = list(100, RND_ARTIFACT_EXCAVATION, 1),
		/obj/item/research_resource/xeno = list(150, RND_ARTIFACT_ALIEN, 1),
		/obj/item/research_resource/xenofluid = list(50, null, 0),
		/obj/item/research_resource/humanfluid = list(30, null, 0),
		/obj/item/organ/xenos = list(150, RND_ARTIFACT_ALIEN, 1),
		/obj/item/organ/xenos/hivenode = list(300, RND_ARTIFACT_ALIEN, 2),
		/obj/item/organ/xenos/eggsac = list(400, RND_ARTIFACT_ALIEN, 3),
		/obj/item/organ/brain/xeno = list(300, RND_ARTIFACT_ALIEN, 2),
		/obj/item/alien_embryo = list(250, RND_ARTIFACT_ALIEN, 2),
		/obj/item/clothing/mask/facehugger/dead = list(200, RND_ARTIFACT_ALIEN, 1),
		/obj/item/xenos_claw = list(100, RND_ARTIFACT_ALIEN, 1),
		/obj/item/alienjar = list(150, RND_ARTIFACT_ALIEN, 1),
		/obj/item/circuitboard/aicore = list(300, RND_ARTIFACT_SALVAGE, 2),
		/obj/item/armored_weapon = list(300, RND_ARTIFACT_SALVAGE, 2),
		/obj/item/mecha_parts/mecha_equipment/melee_core = list(200, RND_ARTIFACT_SALVAGE, 1),
		// Ordinary equipment: points the first time each kind is taken apart.
		/obj/item/weapon/gun = list(100, null, 0),
		/obj/item/weapon/gun/energy = list(200, null, 0),
		/obj/item/stock_parts = list(30, null, 0),
		/obj/item/stock_parts/matter_bin/adv = list(80, null, 0),
		/obj/item/stock_parts/manipulator/nano = list(80, null, 0),
		/obj/item/stock_parts/micro_laser/high = list(80, null, 0),
		/obj/item/stock_parts/scanning_module/adv = list(80, null, 0),
		/obj/item/stock_parts/capacitor/adv = list(80, null, 0),
		/obj/item/stock_parts/matter_bin/super = list(150, null, 0),
		/obj/item/stock_parts/manipulator/pico = list(150, null, 0),
		/obj/item/stock_parts/micro_laser/ultra = list(150, null, 0),
		/obj/item/stock_parts/scanning_module/phasic = list(150, null, 0),
		/obj/item/stock_parts/capacitor/super = list(150, null, 0),
		/obj/item/cell = list(40, null, 0),
		/obj/item/cell/super = list(100, null, 0),
		/obj/item/cell/hyper = list(150, null, 0),
		/obj/item/tool = list(25, null, 0),
		/obj/item/implanter = list(200, null, 0),
		/obj/item/armor_module/module = list(80, null, 0),
		/obj/item/healthanalyzer = list(30, null, 0),
		/obj/item/defibrillator = list(80, null, 0),
		/obj/item/reagent_containers/hypospray = list(60, null, 0),
		/obj/item/explosive/grenade = list(30, null, 0),
		/obj/item/clothing/glasses = list(30, null, 0),
		/obj/item/coin = list(20, null, 0),
		/obj/item/ore = list(15, null, 0),
		/obj/item/ore/diamond = list(60, null, 0),
		/obj/item/jetpack_marine = list(250, null, 0),
		"/obj/item/mech_part" = list(150, null, 0),
	)
	for(var/key in entries)
		var/path = istext(key) ? text2path(key) : key
		if(ispath(path))
			GLOB.rnd_item_values[path] = entries[key]
	return GLOB.rnd_item_values

/// list(points, artifact kind or null, insight) for an item, from its most specific entry; null if it has no value.
/proc/rnd_item_value(atom/movable/item)
	var/list/table = rnd_item_value_table()
	for(var/type = item.type; type; type = type2parent(type))
		if(table[type])
			return table[type]
	return null
