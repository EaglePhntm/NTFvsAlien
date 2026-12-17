/datum/xeno_caste/reaper
	caste_name = "Reaper"
	display_name = "Reaper"
	upgrade_name = ""
	caste_desc = "A gaunt harvester of the dead. It feeds on flesh and spends it to mend, shield and raise its sisters."
	base_strain_type = /mob/living/carbon/xenomorph/reaper
	caste_type_path = /mob/living/carbon/xenomorph/reaper
	tier = XENO_TIER_TWO
	upgrade = XENO_UPGRADE_BASETYPE
	wound_type = "reaper" //used to match appropriate wound overlays

	gib_anim = "gibbed-a-corpse"
	gib_flick = "gibbed-a"

	// *** Melee Attacks *** //
	melee_damage = 21

	// *** Speed *** //
	speed = -0.4
	weeds_speed_mod = -0.4

	// *** Plasma *** //
	plasma_max = 900
	plasma_gain = 45

	// *** Health *** //
	max_health = 400

	// *** Evolution *** //
	evolution_threshold = 225
	upgrade_threshold = TIER_TWO_THRESHOLD

	deevolves_to = /datum/xeno_caste/drone

	// *** Flags *** //
	caste_flags = CASTE_EVOLUTION_ALLOWED|CASTE_IS_BUILDER
	can_hold_eggs = CAN_HOLD_TWO_HANDS
	can_flags = parent_type::can_flags|CASTE_CAN_HOLD_FACEHUGGERS|CASTE_CAN_BE_GIVEN_PLASMA

	// *** Defense *** //
	soft_armor = list(MELEE = 35, BULLET = 35, LASER = 35, ENERGY = 35, BOMB = 10, BIO = 25, FIRE = 30, ACID = 25)

	// *** Pheromones *** //
	aura_strength = 3

	// *** Minimap Icon *** //
	minimap_icon = "hivelord"

	// *** Reaper *** //
	/// Passive flesh gain stops here.
	var/flesh_passive_cap = REAPER_FLESH_PASSIVE_CAP


	// *** Abilities *** //
	actions = list(
		/datum/action/ability/xeno_action/xeno_resting,
		/datum/action/ability/xeno_action/psychic_influence,
		/datum/action/ability/activable/xeno/tail_stab/reaper,
		/datum/action/ability/activable/xeno/reaper/flesh_harvest,
		/datum/action/ability/activable/xeno/reaper/rapture,
		/datum/action/ability/activable/xeno/reaper/flesh_bloom,
		/datum/action/ability/activable/xeno/reaper/carrion_mantle,
		/datum/action/ability/activable/xeno/reaper/red_gas,
		/datum/action/ability/activable/xeno/reaper/reanimate,
		/datum/action/ability/activable/xeno/corrosive_acid/drone,
		/datum/action/ability/activable/xeno/recycle,
		/datum/action/ability/activable/xeno/impregnate,
		/datum/action/ability/xeno_action/watch_xeno,
		/datum/action/ability/activable/xeno/psydrain,
		/datum/action/ability/activable/xeno/devour,
		/datum/action/ability/activable/xeno/cocoon,
		/datum/action/ability/activable/xeno/plant_weeds,
		/datum/action/ability/activable/xeno/secrete_resin,
		/datum/action/ability/activable/xeno/transfer_plasma,
		/datum/action/ability/xeno_action/create_edible_jelly,
		/datum/action/ability/xeno_action/place_stew_pod,
		/datum/action/ability/xeno_action/pheromones,
		/datum/action/ability/xeno_action/pheromones/emit_recovery,
		/datum/action/ability/xeno_action/pheromones/emit_warding,
		/datum/action/ability/xeno_action/pheromones/emit_frenzy,
		/datum/action/ability/activable/xeno/place_pattern,
	)

/datum/xeno_caste/reaper/normal
	upgrade = XENO_UPGRADE_NORMAL

/datum/xeno_caste/reaper/primordial
	upgrade_name = "Primordial"
	caste_desc = "The hive's undertaker. Nothing that falls near it stays dead for long."
	primordial_message = "The dead are ours to harvest, and ours to return."
	upgrade = XENO_UPGRADE_PRIMO
	flesh_passive_cap = 500
