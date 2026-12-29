/*
 * Web Weaver: a tier two relative of the Widow, and the only xeno that can build webs (see code/modules/xenomorph/webs.dm).
 *
 * It has the Widow's silk but none of her spiderlings, and builds plain walls and doors instead of thick
 * ones, with no bulletproof, fireproof or hardy walls.
 */
/mob/living/carbon/xenomorph/web_weaver
	caste_base_type = /datum/xeno_caste/web_weaver
	name = "Web Weaver"
	desc = "A towering, slickly blue xenomorph, with a large sac on its back. Your eyes are drawn to the glimmering, iridescent pearls on what must be its spine."
	icon = 'ntf_modular/icons/Xeno/castes/web_weaver.dmi'
	icon_state = "Web Weaver Walking"
	bubble_icon = "alienroyal"
	health = 400
	maxHealth = 400
	plasma_stored = 200
	pixel_x = -16
	tier = XENO_TIER_TWO
	upgrade = XENO_UPGRADE_NORMAL

/mob/living/carbon/xenomorph/web_weaver/Initialize(mapload, do_not_set_as_ruler, _hivenumber)
	. = ..()
	ADD_TRAIT(src, TRAIT_LIGHT_STEP, XENO_TRAIT)

/mob/living/carbon/xenomorph/web_weaver/primordial
	upgrade = XENO_UPGRADE_PRIMO
	upgrade_stored = TIER_TWO_THRESHOLD

/datum/xeno_caste/web_weaver
	caste_name = "Web Weaver"
	display_name = "Web Weaver"
	upgrade_name = ""
	caste_desc = "A cousin of the Widow that raises webs instead of young. Watch your step."
	base_strain_type = /mob/living/carbon/xenomorph/web_weaver
	caste_type_path = /mob/living/carbon/xenomorph/web_weaver
	tier = XENO_TIER_TWO
	upgrade = XENO_UPGRADE_BASETYPE
	wound_type = "reaper" // Its body is drawn from the Reaper's, so the wounds are too.

	// *** Melee Attacks *** //
	melee_damage = 20

	// *** Speed *** //
	speed = -0.4

	// *** Plasma *** //
	plasma_max = 900
	plasma_gain = 50

	// *** Health *** //
	max_health = 400

	// *** Evolution *** //
	evolution_threshold = 225
	upgrade_threshold = TIER_TWO_THRESHOLD

	deevolves_to = /datum/xeno_caste/drone

	// *** Flags *** //
	caste_flags = CASTE_EVOLUTION_ALLOWED|CASTE_IS_BUILDER|CASTE_MUTATIONS_ALLOWED
	can_hold_eggs = CAN_HOLD_TWO_HANDS
	can_flags = parent_type::can_flags|CASTE_CAN_BE_GIVEN_PLASMA

	// *** Defense *** //
	soft_armor = list(MELEE = 25, BULLET = 25, LASER = 25, ENERGY = 25, BOMB = 10, BIO = 10, FIRE = 15, ACID = 10)

	// *** Pheromones *** //
	aura_strength = 3

	// *** Minimap Icon *** //
	minimap_icon = "widow"

	// *** Abilities *** //
	resin_max_range = 1

	actions = list(
		/datum/action/ability/xeno_action/xeno_resting,
		/datum/action/ability/xeno_action/psychic_influence,
		/datum/action/ability/xeno_action/watch_xeno,
		/datum/action/ability/activable/xeno/psydrain,
		/datum/action/ability/activable/xeno/devour,
		/datum/action/ability/activable/xeno/cocoon,
		/datum/action/ability/activable/xeno/plant_weeds,
		/datum/action/ability/activable/xeno/secrete_resin/web_weaver,
		/datum/action/ability/activable/xeno/tail_stab,
		/datum/action/ability/activable/xeno/web_spit,
		/datum/action/ability/activable/xeno/leash_ball,
		/datum/action/ability/activable/xeno/web_hook,
		/datum/action/ability/xeno_action/burrow,
		/datum/action/ability/activable/xeno/corrosive_acid/drone,
		/datum/action/ability/activable/xeno/transfer_plasma,
		/datum/action/ability/activable/xeno/recycle,
		/datum/action/ability/xeno_action/lay_egg,
		/datum/action/ability/xeno_action/create_edible_jelly,
		/datum/action/ability/xeno_action/place_stew_pod,
		/datum/action/ability/xeno_action/pheromones,
		/datum/action/ability/xeno_action/pheromones/emit_recovery,
		/datum/action/ability/xeno_action/pheromones/emit_warding,
		/datum/action/ability/xeno_action/pheromones/emit_frenzy,
		/datum/action/ability/activable/xeno/place_pattern,
	)

	mutations = list(
		/datum/mutation_upgrade/shell/hive_toughness,
		/datum/mutation_upgrade/spur/web_yank,
		/datum/mutation_upgrade/veil/weed_specialist
	)

/datum/xeno_caste/web_weaver/on_caste_applied(mob/living/carbon/xenomorph/xenomorph)
	. = ..()
	xenomorph.AddElement(/datum/element/wall_speedup, WIDOW_SPEED_BONUS)

/datum/xeno_caste/web_weaver/on_caste_removed(mob/living/carbon/xenomorph/xenomorph)
	. = ..()
	xenomorph.RemoveElement(/datum/element/wall_speedup, WIDOW_SPEED_BONUS)

/datum/xeno_caste/web_weaver/normal
	upgrade = XENO_UPGRADE_NORMAL

/datum/xeno_caste/web_weaver/primordial
	upgrade_name = "Primordial"
	caste_desc = "Every surface near it is strung with silk, and every thread leads back to it."
	primordial_message = "We weave threads through our claws. Let them fall into our webbing."
	upgrade = XENO_UPGRADE_PRIMO

	actions = list(
		/datum/action/ability/xeno_action/xeno_resting,
		/datum/action/ability/xeno_action/psychic_influence,
		/datum/action/ability/xeno_action/watch_xeno,
		/datum/action/ability/activable/xeno/psydrain,
		/datum/action/ability/activable/xeno/devour,
		/datum/action/ability/activable/xeno/cocoon,
		/datum/action/ability/activable/xeno/plant_weeds,
		/datum/action/ability/activable/xeno/secrete_resin/web_weaver,
		/datum/action/ability/activable/xeno/tail_stab,
		/datum/action/ability/activable/xeno/web_spit,
		/datum/action/ability/activable/xeno/leash_ball,
		/datum/action/ability/activable/xeno/web_hook,
		/datum/action/ability/xeno_action/burrow,
		/datum/action/ability/activable/xeno/corrosive_acid,
		/datum/action/ability/activable/xeno/transfer_plasma,
		/datum/action/ability/activable/xeno/recycle,
		/datum/action/ability/xeno_action/lay_egg,
		/datum/action/ability/xeno_action/sow,
		/datum/action/ability/xeno_action/create_edible_jelly,
		/datum/action/ability/xeno_action/place_stew_pod,
		/datum/action/ability/xeno_action/pheromones,
		/datum/action/ability/xeno_action/pheromones/emit_recovery,
		/datum/action/ability/xeno_action/pheromones/emit_warding,
		/datum/action/ability/xeno_action/pheromones/emit_frenzy,
		/datum/action/ability/activable/xeno/place_pattern,
	)

/// Pictures for the webs in the build menu
GLOBAL_LIST_INIT(web_images_list, list(
	RESIN_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web1-0"),
	HEALING_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web_healing1-0"),
	ARMORED_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web_armored1-0"),
	THORNY_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web_thorny1-0"),
	POISON_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web_thorny_poison1-0"),
	SLEEPY_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web_thorny_sleepy1-0"),
	EMP_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web_thorny_emp1-0"),
	STICKY_WEB = image('ntf_modular/icons/Xeno/xeno_webs.dmi', icon_state = "web_sticky1-0"),
))

/datum/action/ability/activable/xeno/secrete_resin/web_weaver
	desc = "Builds whatever resin or web you selected"
	buildable_structures = list(
		/turf/closed/wall/resin/regenerating,
		/turf/closed/wall/resin/membrane,
		/obj/alien/resin/sticky,
		/obj/structure/mineral_door/resin,
		/obj/structure/bed/nest,
		/obj/structure/xeno/lighttower,
		/obj/alien/resin/sticky/web,
		/obj/alien/resin/sticky/web/healing,
		/obj/alien/resin/sticky/web/armored,
		/obj/alien/resin/sticky/web/thorny,
		/obj/alien/resin/sticky/web/thorny/poison,
		/obj/alien/resin/sticky/web/thorny/sleepy,
		/obj/alien/resin/sticky/web/thorny/emp,
		/obj/alien/resin/sticky/web/sticky,
	)

/datum/action/ability/activable/xeno/secrete_resin/web_weaver/get_resin_images()
	. = list()
	for(var/structure in buildable_structures)
		var/key = GLOB.xeno_resin_keys[structure]
		.[key] = GLOB.web_images_list[key] || GLOB.resin_images_list[key]
