/**
 * CM-SS13's hive look for our weeds, walls and doors.
 * The icons come from CM-SS13, see ntf_modular/icons/cmss13/ATTRIBUTION.md. The joined_ files are its corner sprites put
 * together as the ready-made tiles our smoothing uses.
 */
/obj/alien/weeds
	icon = 'ntf_modular/icons/cmss13/weeds_joined.dmi'

/obj/alien/weeds/weedwall
	icon = 'ntf_modular/icons/cmss13/joined_weedwall.dmi'

/obj/alien/weeds/weedwall/update_icon_state()
	. = ..()
	set_weedwall_icon()

/obj/alien/weeds/weedwall/window/update_icon_state()
	. = ..()
	set_weedwall_icon()

/// The base procs pick an icon file by the kind of weed, so pick ours after them
/obj/alien/weeds/weedwall/proc/set_weedwall_icon()
	switch(color_variant)
		if("purple")
			icon = 'ntf_modular/icons/cmss13/joined_weedwall_sticky.dmi'
		if("green")
			icon = 'ntf_modular/icons/cmss13/joined_weedwall_resting.dmi'
		else
			icon = 'ntf_modular/icons/cmss13/joined_weedwall.dmi'

/// The sacs in the menus have the colour of their weeds
/datum/action/ability/activable/xeno/plant_weeds/update_button_icon()
	var/image/weed_image = GLOB.weed_images_list[weed_type::name]
	if(weed_image)
		action_icon = weed_image.icon
	return ..()

/turf/closed/wall/resin
	icon = 'ntf_modular/icons/cmss13/joined_resin.dmi'
	icon_state = "resin-0"
	base_icon_state = "resin"
	walltype = "resin"

/turf/closed/wall/resin/thick
	icon = 'ntf_modular/icons/cmss13/joined_thickresin.dmi'
	icon_state = "thickresin-0"
	base_icon_state = "thickresin"
	walltype = "thickresin"

/turf/closed/wall/resin/regenerating/thick
	name = "thick resin wall"
	desc = "Weird slime solidified into a thick wall."
	icon = 'ntf_modular/icons/cmss13/joined_thickresin.dmi'
	icon_state = "thickresin-0"
	base_icon_state = "thickresin"
	walltype = "thickresin"

/turf/closed/wall/resin/membrane
	icon = 'ntf_modular/icons/cmss13/joined_membrane.dmi'
	icon_state = "membrane-0"
	base_icon_state = "membrane"
	walltype = "membrane"
	alpha = 255 // CM's membranes are drawn see-through already

/turf/closed/wall/resin/membrane/thick
	icon = 'ntf_modular/icons/cmss13/joined_thickmembrane.dmi'
	icon_state = "thickmembrane-0"
	base_icon_state = "thickmembrane"
	walltype = "thickmembrane"

/obj/structure/mineral_door/resin
	icon = 'ntf_modular/icons/cmss13/joined_door.dmi'

/obj/structure/mineral_door/resin/thick
	name = "thick resin door"
	icon = 'ntf_modular/icons/cmss13/joined_door_thick.dmi'

/obj/alien/resin/sticky
	icon = 'ntf_modular/icons/cmss13/hive_things.dmi'

/obj/alien/egg/hugger
	icon = 'ntf_modular/icons/cmss13/hive_things.dmi'

/obj/structure/xeno/trap
	icon = 'ntf_modular/icons/cmss13/hive_things.dmi'

/obj/structure/bed/nest
	icon = 'ntf_modular/icons/cmss13/hive_things.dmi'

/obj/structure/xeno/plant
	icon = 'ntf_modular/icons/cmss13/plants.dmi'

/obj/structure/xeno/recovery_pylon
	icon = 'ntf_modular/icons/cmss13/structures64x64.dmi'
	icon_state = "recovery"

// CM has nothing like the ones below, so these are our own sprites in its resin colours.
/obj/structure/xeno/silo
	icon = 'ntf_modular/icons/cmss13/adapted_silo.dmi'

/obj/structure/xeno/xeno_turret
	icon = 'ntf_modular/icons/cmss13/adapted_turret.dmi'

/obj/structure/xeno/xeno_turret/sticky
	icon = 'ntf_modular/icons/cmss13/adapted_turret.dmi'

/obj/structure/xeno/pherotower
	icon = 'ntf_modular/icons/cmss13/adapted_1x1.dmi'

/obj/structure/xeno/mutation_chamber
	icon = 'ntf_modular/icons/cmss13/adapted_1x1.dmi'

/obj/structure/xeno/evotower
	icon = 'ntf_modular/icons/cmss13/adapted_2x2.dmi'

/obj/structure/xeno/psychictower
	icon = 'ntf_modular/icons/cmss13/adapted_2x2.dmi'

/obj/structure/xeno/resin_gargoyle
	icon = 'ntf_modular/icons/cmss13/adapted_2x2.dmi'

/obj/structure/xeno/acid_maw/acid_jaws
	icon = 'ntf_modular/icons/cmss13/adapted_2x2.dmi'

/obj/structure/xeno/acidwell
	icon = 'ntf_modular/icons/cmss13/adapted_well.dmi'

/obj/structure/xeno/resin_jelly_pod
	icon = 'ntf_modular/icons/cmss13/adapted_pod.dmi'

/obj/structure/xeno/tunnel/Initialize(mapload, _hivenumber)
	. = ..()
	if(icon_state == "hole") // Tunnels in cities are manholes instead
		icon = 'ntf_modular/icons/cmss13/hive_things.dmi'
