/*
 * Cybernetics in the R&D tree (needs the rnd_system patch): two Biotech techs whose designs print
 * cybernetic implanters at the protolathe.
 */

/datum/rnd_node/cybernetics_1
	id = "cybernetics_1"
	name = "Cybernetics I"
	desc = "Basic augments: replacement optics and knuckle plating."
	group = "Biotech"
	cost = 3000
	prereq_ids = list("biotech_2")
	design_ids = list("cyber_meson_eyes", "cyber_welding_eyes", "cyber_knuckles")

/datum/rnd_node/cybernetics_2
	id = "cybernetics_2"
	name = "Cybernetics II"
	desc = "Advanced augments: low-light optics, leg actuators, the pry arm and the trauma response pump."
	group = "Biotech"
	cost = 6000
	prereq_ids = list("cybernetics_1", "parts_2")
	experiment_ids = list("scan_implant")
	design_ids = list("cyber_night_eyes", "cyber_legs", "cyber_pry_arm", "cyber_heart")

/datum/rnd_design/cybernetic
	category = "Cybernetics"
	build_time = 15 SECONDS

/datum/rnd_design/cybernetic/meson_eyes
	id = "cyber_meson_eyes"
	build_path = /obj/item/implanter/cybernetic/meson_eyes
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 200, RND_MAT_SILVER = 50)

/datum/rnd_design/cybernetic/welding_eyes
	id = "cyber_welding_eyes"
	build_path = /obj/item/implanter/cybernetic/welding_eyes
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 250)

/datum/rnd_design/cybernetic/knuckles
	id = "cyber_knuckles"
	build_path = /obj/item/implanter/cybernetic/knuckles
	materials = list(RND_MAT_METAL = 200, RND_MAT_PLASTEEL = 100)

/datum/rnd_design/cybernetic/night_eyes
	id = "cyber_night_eyes"
	build_path = /obj/item/implanter/cybernetic/night_eyes
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 200, RND_MAT_URANIUM = 50)

/datum/rnd_design/cybernetic/legs
	id = "cyber_legs"
	build_path = /obj/item/implanter/cybernetic/legs
	materials = list(RND_MAT_METAL = 300, RND_MAT_PLASTEEL = 150, RND_MAT_SILVER = 50)

/datum/rnd_design/cybernetic/pry_arm
	id = "cyber_pry_arm"
	build_path = /obj/item/implanter/cybernetic/pry_arm
	materials = list(RND_MAT_METAL = 400, RND_MAT_PLASTEEL = 200)

/datum/rnd_design/cybernetic/heart
	id = "cyber_heart"
	build_path = /obj/item/implanter/cybernetic/heart
	materials = list(RND_MAT_METAL = 200, RND_MAT_GLASS = 100, RND_MAT_GOLD = 50, RND_MAT_PHORON = 100)
	build_time = 25 SECONDS
