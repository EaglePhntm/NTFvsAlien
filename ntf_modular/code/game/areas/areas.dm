/area/antag_ship
	name = "Outside Territory"
	requires_power = FALSE
	always_unpowered = TRUE
	ceiling = CEILING_METAL
	outside = FALSE
	icon_state = "yellow"

// NTC Nine Tailed Fox. These replace the off-ship areas (Sulaco, Delta Station, Valhalla...) the map used to borrow.
/area/mainship/nine_tailed_fox
	name = "Nine Tailed Fox"

/area/mainship/nine_tailed_fox/cargo
	name = "Cargo Bay"
	icon_state = "req"
	ceiling = CEILING_GLASS
	outside = TRUE
	minimap_color = MINIMAP_AREA_REQ

/area/mainship/nine_tailed_fox/captain_room
	name = "Captain's Room"
	icon_state = "bridge"
	minimap_color = MINIMAP_AREA_COMMAND

/area/mainship/nine_tailed_fox/ceo_office
	name = "CEO Office"
	icon_state = "corporatespace"
	minimap_color = MINIMAP_AREA_COMMAND

/area/mainship/nine_tailed_fox/cryo
	name = "Cryogenic Storage"
	icon_state = "cryo"

/area/mainship/nine_tailed_fox/bathroom
	name = "Bathrooms"
	icon_state = "livingspace"

/area/mainship/nine_tailed_fox/security_checkpoint
	name = "Security Checkpoint"
	icon_state = "brig"
	minimap_color = MINIMAP_AREA_SEC

/area/mainship/nine_tailed_fox/engineering
	name = "Engineering"
	icon_state = "engineering"
	minimap_color = MINIMAP_AREA_ENGI

/area/mainship/nine_tailed_fox/engineering/monitoring
	name = "Engine Monitoring"
	icon_state = "uppermonitoring"

/area/mainship/nine_tailed_fox/engineering/smes
	name = "Engineering SMES"
	icon_state = "coreroom"

/area/mainship/nine_tailed_fox/engineering/lower_power
	name = "Lower Power"
	icon_state = "lowerengineering"
