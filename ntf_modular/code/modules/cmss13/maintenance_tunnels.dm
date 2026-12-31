/**
 * Xeno tunnels that look like part of the building, for mappers. They work like any other tunnel.
 * Based on CM-SS13's, code/modules/cm_aliens/structures/tunnel.dm (AGPL v3).
 */
/obj/structure/xeno/tunnel/maintenance
	name = "maintenance hatch"
	desc = "An entrance to a maintenance tunnel. You can see bits of slime and resin within. Pieces of debris keep you from getting a closer look."
	icon = 'ntf_modular/icons/cmss13/maintenance_tunnels.dmi'
	icon_state = "hatchclosed"

/obj/structure/xeno/tunnel/maintenance/Initialize(mapload, _hivenumber)
	. = ..()
	icon_state = initial(icon_state) // Tunnels in cities turn into open manholes. We already have a look of our own.

/obj/structure/xeno/tunnel/maintenance/dark
	icon_state = "maintenancehatch_alt"

/obj/structure/xeno/tunnel/maintenance/sewer
	name = "sewer manhole"
	desc = "An entrance to a sewage maintenance tunnel. You can see bits of slime and resin within. Pieces of debris keep you from getting a closer look."
	icon_state = "wymanhole"
