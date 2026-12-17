// Pre-damaged floors for mapping wrecked buildings without var edits: each type starts broken or burnt,
// so StrongDMM shows the damage and update_icon_state() keeps it in game. Used by the Sector Alpha generator.

/turf/open/floor/plating/broken
	icon_state = "platingdmg1"
	broken = TRUE

/turf/open/floor/plating/broken/two
	icon_state = "platingdmg2"

/turf/open/floor/plating/broken/three
	icon_state = "platingdmg3"

/turf/open/floor/plating/burnt
	icon_state = "panelscorched"
	burnt = TRUE

/turf/open/floor/broken
	icon_state = "damaged1"
	broken = TRUE

/turf/open/floor/broken/two
	icon_state = "damaged2"

/turf/open/floor/broken/three
	icon_state = "damaged3"

/turf/open/floor/broken/four
	icon_state = "damaged4"

/turf/open/floor/broken/five
	icon_state = "damaged5"

/turf/open/floor/burnt
	icon_state = "floorscorched1"
	burnt = TRUE

/turf/open/floor/burnt/two
	icon_state = "floorscorched2"

// Wood uses the existing /turf/open/floor/wood/broken (burnt = TRUE); its damaged sprite is built from
// the initial icon_state, so a preset damaged icon_state would break it.
