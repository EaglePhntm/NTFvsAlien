/*
 * Premade modular exosuits. Map-spawnable and admin-spawnable, built with all sub-parts.
 */
/obj/vehicle/sealed/mecha/modular/premade
	name = "exosuit"
	/// Paint for every part, or null to keep each part's default.
	var/paint
	/// Decal for every part, or null.
	var/decal

/obj/vehicle/sealed/mecha/modular/premade/Initialize(mapload)
	. = ..()
	for(var/obj/item/mech_part/part as anything in get_parts())
		if(paint)
			part.color = paint
		if(decal)
			part.decal = decal
	update_appearance()

/obj/vehicle/sealed/mecha/modular/premade/update_name_and_desc()
	return

/obj/vehicle/sealed/mecha/modular/premade/powerloader
	name = "power loader"
	desc = "An ancient but well-liked cargo handling exosuit."
	body_type = /obj/item/mech_part/chassis/powerloader
	arms_type = /obj/item/mech_part/arms/powerloader
	legs_type = /obj/item/mech_part/legs/powerloader
	head_type = /obj/item/mech_part/sensors/powerloader
	paint = "#d5a330"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/modular_clamp,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/drill/modular,
	)

/obj/vehicle/sealed/mecha/modular/premade/light
	name = "light exosuit"
	desc = "A light and agile exosuit, built for speed and fine work."
	body_type = /obj/item/mech_part/chassis/light
	arms_type = /obj/item/mech_part/arms/light
	legs_type = /obj/item/mech_part/legs/light
	head_type = /obj/item/mech_part/sensors/light
	paint = "#a8b4b8"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/mender,
		HARDPOINT_BACK = /obj/item/mecha_parts/mecha_equipment/medical/sleeper,
	)

/obj/vehicle/sealed/mecha/modular/premade/heavy
	name = "heavy exosuit"
	desc = "A heavily armoured exosuit."
	body_type = /obj/item/mech_part/chassis/heavy
	arms_type = /obj/item/mech_part/arms/heavy
	legs_type = /obj/item/mech_part/legs/heavy
	head_type = /obj/item/mech_part/sensors/heavy
	paint = "#5a5f4b"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/ballistic_shield,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/ion,
		HARDPOINT_BACK = /obj/item/mecha_parts/mecha_equipment/shield_generator,
	)

/obj/vehicle/sealed/mecha/modular/premade/combat
	name = "combat exosuit"
	desc = "A sleek, modern combat exosuit."
	body_type = /obj/item/mech_part/chassis/combat
	arms_type = /obj/item/mech_part/arms/combat
	legs_type = /obj/item/mech_part/legs/combat
	head_type = /obj/item/mech_part/sensors/combat
	paint = "#3f4a5c"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/laser,
		HARDPOINT_LEFT_SHOULDER = /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser,
		HARDPOINT_RIGHT_SHOULDER = /obj/item/mecha_parts/mecha_equipment/mech_flash,
	)

/obj/vehicle/sealed/mecha/modular/premade/pod
	name = "pod exosuit"
	desc = "A cheap spherical cockpit on a set of quadlegs."
	body_type = /obj/item/mech_part/chassis/pod
	arms_type = /obj/item/mech_part/arms/light
	legs_type = /obj/item/mech_part/legs/spider
	head_type = /obj/item/mech_part/sensors/light
	paint = "#b8b8a8"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/modular_clamp,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter,
	)

/obj/vehicle/sealed/mecha/modular/premade/security
	name = "security exosuit"
	desc = "A combat exosuit fitted out for containment security: rifle and shield in hand, a PDW and a grenade launcher on the shoulders."
	body_type = /obj/item/mech_part/chassis/combat
	arms_type = /obj/item/mech_part/arms/combat
	legs_type = /obj/item/mech_part/legs/combat
	head_type = /obj/item/mech_part/sensors/combat
	paint = "#33415c"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/ballistic_shield,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle,
		HARDPOINT_LEFT_SHOULDER = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher,
		HARDPOINT_RIGHT_SHOULDER = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/pdw,
	)

/obj/vehicle/sealed/mecha/modular/premade/crawler
	name = "crawler exosuit"
	desc = "A crawler exosuit, the chassis is a solid block of armor, however, it's only protected from the front."
	body_type = /obj/item/mech_part/chassis/crawler
	legs_type = /obj/item/mech_part/legs/tracks
	paint = "#5c5c4a"
	initial_systems = list(
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/loaded,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/stun_baton,
	)

/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons
	name = "heavy weapons exosuit"
	desc = "A reinforced chassis on armoured tracks, carrying a machine gun and an anti-materiel rifle."
	body_type = /obj/item/mech_part/chassis/heavy
	arms_type = /obj/item/mech_part/arms/heavy
	legs_type = /obj/item/mech_part/legs/tracks
	head_type = /obj/item/mech_part/sensors/heavy
	paint = "#4b4f3a"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/machine_gun,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/antimateriel,
		HARDPOINT_BACK = /obj/item/mecha_parts/mecha_equipment/shield_generator,
	)

/obj/vehicle/sealed/mecha/modular/premade/recovery
	name = "recovery exosuit"
	desc = "An open-cage loader on wide tracks with a clamp in each hand and a towing winch on its back."
	body_type = /obj/item/mech_part/chassis/powerloader
	arms_type = /obj/item/mech_part/arms/powerloader
	legs_type = /obj/item/mech_part/legs/tracks
	head_type = /obj/item/mech_part/sensors/powerloader
	paint = "#c8702a"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_RIGHT_SHOULDER = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_LEFT_HAND = /obj/item/mecha_parts/mecha_equipment/modular_clamp,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/modular_clamp,
		HARDPOINT_BACK = /obj/item/mecha_parts/mecha_equipment/towing_winch,
	)

/obj/vehicle/sealed/mecha/modular/premade/scout
	name = "scout exosuit"
	desc = "A light, fast exosuit with combat sensors, a PDW in hand and a rifle on the shoulder."
	body_type = /obj/item/mech_part/chassis/light
	arms_type = /obj/item/mech_part/arms/light
	legs_type = /obj/item/mech_part/legs/light
	head_type = /obj/item/mech_part/sensors/combat
	paint = "#6b7a5e"
	initial_systems = list(
		HARDPOINT_HEAD = /obj/item/mecha_parts/mecha_equipment/spotlight,
		HARDPOINT_RIGHT_HAND = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/pdw,
		HARDPOINT_LEFT_SHOULDER = /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle,
	)

/obj/vehicle/sealed/mecha/modular/premade/random
	name = "mismatched exosuit"
	desc = "It seems to have been roughly thrown together and then spraypainted a single colour."
	var/list/paint_palette = list(
		MECH_COLOR_GUNMETAL, COLOR_GRAY, COLOR_SILVER, COLOR_BEIGE,
		COLOR_NAVY, COLOR_TEAL, COLOR_OLIVE, COLOR_BRIGHT_BLUE,
		COLOR_RED, COLOR_ORANGE, COLOR_YELLOW, COLOR_VIOLET,
	)
	var/paint_parts_separately = FALSE

/obj/vehicle/sealed/mecha/modular/premade/random/Initialize(mapload)
	if(!body_type)
		body_type = pick(subtypesof(/obj/item/mech_part/chassis))
	if(!legs_type)
		legs_type = pick(subtypesof(/obj/item/mech_part/legs))

	// The crawler chassis installs its own claws and has no sensor mount.
	if(!ispath(body_type, /obj/item/mech_part/chassis/crawler))
		if(!arms_type)
			arms_type = pick(subtypesof(/obj/item/mech_part/arms) - typesof(/obj/item/mech_part/arms/integrated))
		if(!head_type)
			head_type = pick(subtypesof(/obj/item/mech_part/sensors))

	if(!paint && !paint_parts_separately)
		paint = pick(paint_palette)

	. = ..()
	if(paint_parts_separately && !paint)
		for(var/obj/item/mech_part/part as anything in get_parts())
			part.color = pick(paint_palette)
		update_appearance()

// Keep the paired assemblies on the normal install path. Single limbs get a fresh right-side roll.
/obj/vehicle/sealed/mecha/modular/premade/random/install_limb_pair(part_type)
	if(initial(part_type:paired))
		return ..()

	var/limb_family = ispath(part_type, /obj/item/mech_part/arms) ? /obj/item/mech_part/arms : /obj/item/mech_part/legs
	var/list/right_choices = list()
	for(var/limb_type as anything in subtypesof(limb_family))
		if(!initial(limb_type:paired))
			right_choices += limb_type

	var/obj/item/mech_part/left_part = new part_type(src)
	if(!install_part(left_part, prebuild = TRUE, side = MECH_SIDE_LEFT))
		qdel(left_part)
		return

	var/right_type = pick(right_choices)
	install_part(new right_type(src), prebuild = TRUE, side = MECH_SIDE_RIGHT)

/obj/vehicle/sealed/mecha/modular/premade/random/normal

/obj/vehicle/sealed/mecha/modular/premade/random/boring
	paint_palette = list(
		MECH_COLOR_GUNMETAL, COLOR_GRAY, COLOR_SILVER,
		COLOR_BEIGE, COLOR_DARK_BROWN, COLOR_OLIVE,
	)

/obj/vehicle/sealed/mecha/modular/premade/random/extra
	paint_parts_separately = TRUE
