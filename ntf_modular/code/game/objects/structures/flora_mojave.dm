// Forest-floor clutter and dry grass tufts for green outdoor maps, using sprites from Mojave Sun
// (icons CC BY-NC-SA 3.0, see ntf_modular/icons/obj/flora/mojave_flora.LICENSE.txt).
// Used by the Sector Alpha map to break up open ground under trees and in meadows.

/obj/structure/flora/mojave
	name = "deadfall"
	icon = 'ntf_modular/icons/obj/flora/mojave_flora.dmi'
	icon_state = "branch"
	anchored = TRUE

/obj/structure/flora/mojave/log
	name = "fallen log"
	desc = "A tree trunk that came down and was left to rot. You could take cover behind it."
	icon_state = "tree_log"
	density = TRUE
	coverage = 50
	max_integrity = 120

/obj/structure/flora/mojave/timber
	name = "cut timber"
	desc = "Logs sawn and stacked by someone who never came back for them."
	icon_state = "tree_timber"
	density = TRUE
	coverage = 60
	max_integrity = 150

/obj/structure/flora/mojave/branch
	name = "branch"
	desc = "A fallen branch."
	icon_state = "branch"

/obj/structure/flora/mojave/branch/broken
	icon_state = "branch_broken"

/obj/structure/flora/mojave/brushwood
	name = "brushwood"
	desc = "Dead twigs and undergrowth."
	icon_state = "brushwood"

/obj/structure/flora/mojave/brushwood/alt
	icon_state = "brushwood_alt"

/obj/structure/flora/mojave/drygrass
	name = "dry grass"
	desc = "A tuft of long grass, gone straw-coloured in the sun."
	icon_state = "tall_grass_5"
	layer = ABOVE_MOB_LAYER

/obj/structure/flora/mojave/drygrass/b
	icon_state = "tall_grass_6"

/obj/structure/flora/mojave/drygrass/c
	icon_state = "tall_grass_7"

/obj/structure/flora/mojave/drygrass/d
	icon_state = "tall_grass_8"
