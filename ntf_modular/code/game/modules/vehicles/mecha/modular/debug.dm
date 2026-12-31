/**
 * Modular exosuit test kit. Admin spawn this (Spawn > modular_mech_test_kit) to get everything
 * needed to build, fit and test a modular exosuit in one place. Not for mapping.
 */
/obj/effect/modular_mech_test_kit
	name = "modular exosuit test kit"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x"
	invisibility = INVISIBILITY_ABSTRACT

/obj/effect/modular_mech_test_kit/Initialize(mapload)
	. = ..()
	var/turf/here = get_turf(src)
	// A finished exosuit to pilot and shoot at.
	new /obj/vehicle/sealed/mecha/modular/premade/combat(here)
	// Everything needed to build a second one: wrench the chassis down, then fit the rest.
	var/turf/next = get_step(here, EAST) || here
	for(var/part_type in list(/obj/item/mech_part/chassis/light, /obj/item/mech_part/arms/light, /obj/item/mech_part/arms/combat, /obj/item/mech_part/legs/spider, /obj/item/mech_part/legs/combat, /obj/item/mech_part/legs/combat, /obj/item/mech_part/legs/light, /obj/item/mech_part/sensors/light))
		var/obj/item/mech_part/part = new part_type(next)
		part.prebuild()
	// Sub-parts, for testing installs on bare parts.
	new /obj/item/mech_part/arms/heavy(here)
	new /obj/item/mech_part/arms/heavy(here)
	new /obj/item/cell/high(here)
	new /obj/item/mech_software_module(here)
	new /obj/item/mech_wiring_harness(here)
	new /obj/item/stack/nanopaste(here)
	new /obj/item/mech_software_board/utility(here)
	// Equipment for hardpoint checks.
	new /obj/item/mecha_parts/mecha_equipment/repair_droid(here)
	new /obj/item/mecha_parts/mecha_equipment/hydraulic_clamp(here)
	new /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/ion(here)
	new /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/lmg(here)
	new /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle(here)
	new /obj/item/mecha_ammo/exosuit_556(here)
	// Bay-style equipment.
	new /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter(here)
	new /obj/item/mecha_parts/mecha_equipment/modular_clamp(here)
	new /obj/item/mecha_parts/mecha_equipment/towing_winch(here)
	new /obj/item/mecha_parts/mecha_equipment/binoculars(here)
	new /obj/item/mecha_parts/mecha_equipment/resin_builder/loaded(here)
	new /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun(here)
	new /obj/item/mecha_parts/mecha_equipment/mech_shovel(here)
	new /obj/item/mecha_parts/mecha_equipment/mech_jetpack(here)
	new /obj/item/mecha_parts/mecha_equipment/gravity_catapult(here)
	new /obj/item/mecha_parts/mecha_equipment/mech_machete(here)
	new /obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark(here)
	new /obj/item/mecha_parts/mecha_equipment/drill/modular(here)
	new /obj/item/mecha_parts/mecha_equipment/mender(here)
	new /obj/item/mecha_parts/mecha_equipment/ballistic_shield(here)
	new /obj/item/mecha_parts/mecha_equipment/shield_generator(here)
	new /obj/structure/closet/crate(get_step(here, WEST) || here)
	new /obj/structure/crate_rack(get_step(here, WEST) || here)
	new /obj/vehicle/train/cargo/trolley(get_step(here, SOUTH) || here)
	new /obj/item/tool/shovel(here)
	new /obj/item/stack/sandbags_empty(here, 25)
	// Materials and tools.
	new /obj/item/stack/rods(here, 50)
	new /obj/item/stack/sheet/metal(here, 50)
	new /obj/item/stack/cable_coil(here, 30)
	new /obj/item/storage/toolbox/mechanical(here)
	new /obj/item/tool/weldingtool/largetank(here)
	new /obj/item/tool/multitool(here)
	new /obj/item/toy/crayon/exosuit_painter(here)
	new /obj/item/mech_decal_kit(here)
	return INITIALIZE_HINT_QDEL
