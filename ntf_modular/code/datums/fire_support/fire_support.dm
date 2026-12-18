/datum/fire_support
	///time it takes to reload fully.
	var/solmode_rearm_duration = 3 MINUTES
	var/rearm_timer
	var/bino_cooldown_mult = 1
	var/always_available = FALSE

/datum/fire_support/gau/solmode
	fire_support_type = FIRESUPPORT_TYPE_GUN_SOLMODE
	uses = 4
	impact_quantity = 8
	solmode_rearm_duration = 10 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.2
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/laser/solmode
	fire_support_type = FIRESUPPORT_TYPE_LASER_SOLMODE
	uses = 4
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.1
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/rockets/solmode
	fire_support_type = FIRESUPPORT_TYPE_ROCKETS_SOLMODE
	uses = 3
	solmode_rearm_duration = 12 MINUTES
	cooldown_duration = 2 MINUTES
	bino_cooldown_mult = 0.5
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/cruise_missile/solmode
	fire_support_type = FIRESUPPORT_TYPE_CRUISE_MISSILE_SOLMODE
	uses = 2
	cooldown_duration = 1 MINUTES
	solmode_rearm_duration = 15 MINUTES
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/droppod/solmode
	fire_support_type = FIRESUPPORT_TYPE_SENTRY_POD_SOLMODE
	solmode_rearm_duration = 4
	bino_cooldown_mult = 0.1
	always_available = TRUE
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/droppod/supply/solmode
	fire_support_type = FIRESUPPORT_TYPE_SUPPLY_POD_SOLMODE
	solmode_rearm_duration = 4
	bino_cooldown_mult = 0.1
	always_available = TRUE
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/solmode
	fire_support_type = FIRESUPPORT_TYPE_HE_MORTAR_SOLMODE
	uses = 1
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.2
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/incendiary/solmode
	fire_support_type = FIRESUPPORT_TYPE_INCENDIARY_MORTAR_SOLMODE
	uses = 1
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.4
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/smoke/solmode
	fire_support_type = FIRESUPPORT_TYPE_SMOKE_MORTAR_SOLMODE
	uses = 2
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.2
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/smoke/acid/solmode
	fire_support_type = FIRESUPPORT_TYPE_ACID_SMOKE_MORTAR
	uses = 1
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.4
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

//som shit has also lasting fire and overall crazy so i gotta gut em a bit.
/datum/fire_support/volkite/solmode
	fire_support_type = FIRESUPPORT_TYPE_VOLKITE_SOLMODE
	uses = 3
	cooldown_duration = 1 MINUTES
	solmode_rearm_duration = 10 MINUTES
	bino_cooldown_mult = 0.2
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/incendiary_rockets/solmode
	uses = 2
	fire_support_type = FIRESUPPORT_TYPE_INCEND_ROCKETS_SOLMODE
	solmode_rearm_duration = 12 MINUTES
	cooldown_duration = 2 MINUTES
	bino_cooldown_mult = 0.5
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/rad_missile/solmode
	uses = 2
	cooldown_duration = 2 MINUTES
	fire_support_type = FIRESUPPORT_TYPE_RAD_MISSILE_SOLMODE
	solmode_rearm_duration = 15 MINUTES
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/tele_cope/solmode
	uses = 2
	fire_support_type = FIRESUPPORT_TYPE_TELE_COPE_SOLMODE
	solmode_rearm_duration = 5 MINUTES //free cope.
	bino_cooldown_mult = 0.1
	always_available = TRUE
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/som/solmode
	fire_support_type = FIRESUPPORT_TYPE_HE_MORTAR_SOM_SOLMODE
	uses = 1
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.2
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/incendiary/som/solmode
	fire_support_type = FIRESUPPORT_TYPE_INCENDIARY_MORTAR_SOM_SOLMODE
	uses = 1
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 1 MINUTES
	bino_cooldown_mult = 0.4
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/smoke/som/solmode
	fire_support_type = FIRESUPPORT_TYPE_SMOKE_MORTAR_SOM_SOLMODE
	uses = 2
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 2 MINUTES
	bino_cooldown_mult = 0.2
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/mortar/smoke/satrapine/solmode
	fire_support_type = FIRESUPPORT_TYPE_SATRAPINE_SMOKE_MORTAR
	uses = 1
	solmode_rearm_duration = 5 MINUTES
	cooldown_duration = 2 MINUTES
	bino_cooldown_mult = 0.4
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/napalm_missile/solmode
	fire_support_type = FIRESUPPORT_TYPE_NAPALM_MISSILE_SOLMODE
	uses = 2
	cooldown_duration = 1 MINUTES
	solmode_rearm_duration = 15 MINUTES
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/datum/fire_support/napalm_missile/select_target(turf/target_turf)
	explosion(target_turf, 2, 3, 4, explosion_cause = name)
	flame_radius(6, target_turf, 30, 60, 40, 20)
	var/datum/effect_system/smoke_spread/phosphorus/warcrime = new
	warcrime.set_up(6, target_turf, 5)
	warcrime.start()

/datum/fire_support/tfoot_missile/solmode
	fire_support_type = FIRESUPPORT_TYPE_TFOOT_MISSILE_SOLMODE
	uses = 2
	cooldown_duration = 1 MINUTES
	solmode_rearm_duration = 15 MINUTES
	fire_support_flags = FIRESUPPORT_AVAILABLE|FIRESUPPORT_ROUNDSTART

/obj/item/binoculars/fire_support/extended
	name = "pair of NTC command laser-designator"
	desc = "A pair of binoculars, used to mark targets for tactical strikes, connected directly to factional ship systems and squadrons. Unique action to toggle mode. Ctrl+Click when using to target something."
	fire_support_component_type = /datum/component/fire_support/extended
	faction = FACTION_TERRAGOV
	mode_list = list(
		FIRESUPPORT_TYPE_GUN_SOLMODE,
		FIRESUPPORT_TYPE_LASER_SOLMODE,
		FIRESUPPORT_TYPE_ROCKETS_SOLMODE,
		FIRESUPPORT_TYPE_HE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_INCENDIARY_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_SMOKE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_ACID_SMOKE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_CRUISE_MISSILE_SOLMODE,
		FIRESUPPORT_TYPE_NAPALM_MISSILE_SOLMODE,
		FIRESUPPORT_TYPE_TFOOT_MISSILE_SOLMODE,
		FIRESUPPORT_TYPE_SUPPLY_POD_SOLMODE,
		FIRESUPPORT_TYPE_SENTRY_POD_SOLMODE,
	)

	color = COLOR_RED_GRAY //so its distinguishable hopefully

/obj/item/binoculars/fire_support/extended/sl
	name = "pair of NTC SL laser-designator"
	mode_list = list(
		FIRESUPPORT_TYPE_GUN_SOLMODE,
		FIRESUPPORT_TYPE_LASER_SOLMODE,
		FIRESUPPORT_TYPE_ROCKETS_SOLMODE,
		FIRESUPPORT_TYPE_HE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_INCENDIARY_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_SMOKE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_ACID_SMOKE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_TFOOT_MISSILE_SOLMODE,
		FIRESUPPORT_TYPE_SUPPLY_POD_SOLMODE,
		FIRESUPPORT_TYPE_SENTRY_POD_SOLMODE,
	)

/obj/item/binoculars/fire_support/extended/som
	name = "pair of SOM command laser-designator"
	mode_list = list(
		FIRESUPPORT_TYPE_VOLKITE_SOLMODE,
		FIRESUPPORT_TYPE_INCEND_ROCKETS_SOLMODE,
		FIRESUPPORT_TYPE_HE_MORTAR_SOM_SOLMODE,
		FIRESUPPORT_TYPE_INCENDIARY_MORTAR_SOM_SOLMODE,
		FIRESUPPORT_TYPE_SMOKE_MORTAR_SOM_SOLMODE,
		FIRESUPPORT_TYPE_SATRAPINE_SMOKE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_RAD_MISSILE_SOLMODE,
		FIRESUPPORT_TYPE_TELE_COPE_SOLMODE,
	)
	faction = FACTION_SOM
	color = COLOR_BRIGHT_ORANGE

/obj/item/binoculars/fire_support/extended/som/sl
	name = "pair of SOM SL laser-designator"
	mode_list = list(
		FIRESUPPORT_TYPE_VOLKITE_SOLMODE,
		FIRESUPPORT_TYPE_INCEND_ROCKETS_SOLMODE,
		FIRESUPPORT_TYPE_HE_MORTAR_SOM_SOLMODE,
		FIRESUPPORT_TYPE_INCENDIARY_MORTAR_SOM_SOLMODE,
		FIRESUPPORT_TYPE_SMOKE_MORTAR_SOM_SOLMODE,
		FIRESUPPORT_TYPE_SATRAPINE_SMOKE_MORTAR_SOLMODE,
		FIRESUPPORT_TYPE_TELE_COPE_SOLMODE,
	)
