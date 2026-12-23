/// Exosuit sensors (head). Give vision, the head hardpoint and hold the software module.
/obj/item/mech_part/sensors
	part_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10)
	name = "exosuit sensors"
	icon_state = "loader_head"
	gender = NEUTER
	w_class = WEIGHT_CLASS_NORMAL
	has_hardpoints = list(HARDPOINT_HEAD)
	power_use = 0.75
	/// How far night vision lifts the dark while the sensor mode is active, as list(red, green, blue) out of
	/// 100. Null for none. Ordinary night vision goggles are list(10, 30, 10), and the best list(10, 50, 10).
	var/list/night_vision
	/// Sight flags given to pilots along with the night vision, such as SEE_MOBS for thermals.
	var/vision_flags = NONE
	/// The night vision picture has faint static.
	var/has_static = FALSE
	/// Software boards installed when prebuilt.
	var/list/prebuilt_software = list()
	/// Holds software boards.
	var/obj/item/mech_software_module/software

/obj/item/mech_part/sensors/Destroy()
	QDEL_NULL(software)
	return ..()

/obj/item/mech_part/sensors/prebuild()
	software = new(src)
	for(var/board_path in prebuilt_software)
		software.install_board(new board_path(software))

/obj/item/mech_part/sensors/update_components()
	software = locate() in src

/obj/item/mech_part/sensors/try_install_subpart(obj/item/thing, mob/user)
	if(istype(thing, /obj/item/mech_software_module))
		if(software)
			to_chat(user, span_warning("[src] already has a control module installed."))
			return TRUE
		install_subpart(thing, user)
		return TRUE
	return FALSE

/// TRUE if the pilot can see through these sensors.
/obj/item/mech_part/sensors/proc/is_functional()
	return get_total_damage() < 0.8 * max_damage

/// The software classes these sensors can run.
/obj/item/mech_part/sensors/proc/get_software()
	if(!software || !is_functional())
		return list()
	return software.installed_software

/obj/item/mech_part/sensors/get_diagnostics()
	. = ..()
	if(!software)
		. += " - Control module missing"
		return
	if(!length(software.installed_software))
		. += " - No software installed"
	for(var/program in software.installed_software)
		. += " - Software: [program]"

/obj/item/mech_part/sensors/powerloader
	part_armor = list(MELEE = 50, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 0)
	name = "exosuit sensors"
	gender = PLURAL
	exosuit_desc_string = "simple collision detection sensors"
	desc = "A primitive set of sensors, good enough for a loading dock. Has a dim night vision mode for working late."
	night_vision = list(4, 16, 4)
	has_static = TRUE
	max_damage = 100
	power_use = 0
	prebuilt_software = list(/obj/item/mech_software_board/utility)

/obj/item/mech_part/sensors/light
	part_armor = list(MELEE = 25, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0)
	name = "light sensors"
	gender = PLURAL
	exosuit_desc_string = "advanced sensor array"
	desc = "High resolution optical sensors. They overlay several images to give the pilot a clear, blue-tinted view even in total darkness."
	night_vision = list(40, 45, 55)
	icon_state = "light_head"
	max_damage = 50
	power_use = POWER_USAGE_MED
	prebuilt_software = list(/obj/item/mech_software_board/medical, /obj/item/mech_software_board/utility)

/obj/item/mech_part/sensors/heavy
	part_armor = list(MELEE = 65, BULLET = 50, LASER = 50, ENERGY = 15, BOMB = 25)
	name = "heavy sensors"
	exosuit_desc_string = "a reinforced monoeye"
	desc = "A single sensor moves inside a recessed slit in the armour plates. Has a dim night vision mode."
	night_vision = list(4, 16, 4)
	has_static = TRUE
	icon_state = "heavy_head"
	max_damage = 150
	power_use = 0
	prebuilt_software = list(/obj/item/mech_software_board/weapons)

/obj/item/mech_part/sensors/combat
	part_armor = list(MELEE = 50, BULLET = 50, LASER = 25, ENERGY = 15, BOMB = 5)
	name = "combat sensors"
	gender = PLURAL
	exosuit_desc_string = "high-resolution thermal sensors"
	desc = "Thermal and light-amplifying optics built for night fighting. They show the pilot a clear, blue-tinted view of the dark, better than any goggles, and body heat through walls."
	night_vision = list(40, 45, 55)
	vision_flags = SEE_MOBS
	icon_state = "combat_head"
	max_damage = 100
	power_use = POWER_USAGE_HIGH
	prebuilt_software = list(/obj/item/mech_software_board/weapons)

// Sensors stop working at 80% damage, which isn't a damage state boundary, so tell the
// exosuit about every change.
/obj/item/mech_part/sensors/update_health()
	. = ..()
	owner?.update_all_pilot_vision()
