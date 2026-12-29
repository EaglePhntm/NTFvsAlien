/*
 * How people look when nobody made a character: arrivals, response teams, patients, customers and other NPCs,
 * and the "randomize" button in the character editor. Everybody gets a species, and the colours, hair and body parts
 * that belong to it.
 */

/// Which species people without a character are, and how often. Robots and supersoldiers are built, not met.
GLOBAL_LIST_INIT(random_species_weights, list(
	"Human" = 60,
	"Anthro" = 11,
	"Reptilian" = 8,
	"Moth" = 5,
	"Akula" = 4,
	"Aquatic" = 3,
	"Skrell" = 3,
	"Insectoid" = 3,
	"Resurgentis" = 2,
	"Vatborn" = 1,
))

/// Looks by the name of their species. Null for species that don't have one.
GLOBAL_LIST_INIT(random_looks, init_random_looks())

/proc/init_random_looks()
	. = list()
	for(var/look_type in subtypesof(/datum/random_look))
		var/datum/random_look/look = new look_type
		for(var/species_name in look.species)
			.[species_name] = look

/proc/pick_random_species()
	var/list/weights = GLOB.random_species_weights & GLOB.all_species
	return pickweight(weights)

/datum/random_look
	/// Names of the species that look like this.
	var/list/species = list()
	/// Skin, scales or fur. Values are weights.
	var/list/colors = list()
	/// The lighter colour on the belly and inside of the ears.
	var/second_color
	/// Stripes and tips.
	var/third_color
	var/list/hair_colors = list("#0a0a0a" = 15, "#2b1b12" = 20, "#46291a" = 20, "#6b4423" = 15, "#8d8d8d" = 6, "#e6e6e6" = 4)
	/// The chance of having any hair on their head.
	var/hair_chance = 100
	var/beard_chance = 40
	var/list/eye_colors = list("#3b2314" = 30, "#64400f" = 25, "#5b7a3a" = 12, "#3f7f4f" = 10, "#2f5fa8" = 12, "#6aa7d6" = 10, "#7d8790" = 6)
	/// Body parts to pick from, by part: "tail" = list("Smooth", ...). Parts that aren't listed stay off.
	var/list/parts = list()

/// Everything about a look, as a list of variable names and values. Characters and character files use the same names.
/datum/random_look/proc/make_look(species_name, gender)
	. = list("body_color" = "#FFFFFF", "digitigrade_legs" = "Normal", "taur_body" = "None", "xenodorsal" = "None", "xenohead" = "None", "synth_antenna" = "None", "fluff" = "None", "grad_style" = "None", "body_markings" = list())
	for(var/part in list("tail", "snout", "ears", "horns", "wings"))
		.[part] = "None"
	var/body_color = pickweight(colors)
	.["body_color"] = body_color
	roll_parts(., body_color)

	var/hair_color = pickweight(get_hair_colors(body_color))
	set_rgb(., "hair", hair_color)
	set_rgb(., "facial", hair_color)
	set_rgb(., "grad", hair_color)
	set_rgb(., "eyes", pickweight(eye_colors))
	.["h_style"] = prob(hair_chance) ? random_hair_style(gender, species_name) : "Bald"
	.["f_style"] = (gender == MALE && prob(beard_chance)) ? random_facial_hair_style(gender, species_name) : "Shaved"

/datum/random_look/proc/get_hair_colors(body_color)
	return hair_colors

/datum/random_look/proc/roll_parts(list/look, body_color)
	set_parts(look, parts, body_color, second_color || BlendRGB(body_color, "#ffffff", 0.45), third_color || BlendRGB(body_color, "#000000", 0.5))

/datum/random_look/proc/set_parts(list/look, list/choices, first, second, third)
	for(var/part in choices)
		look[part] = pick(choices[part])
		look["[part]_color"] = first
		look["[part]_color_secondary"] = second
		look["[part]_color_tertiary"] = third

/datum/random_look/proc/set_rgb(list/look, suffix, color)
	var/list/channels = rgb2num(color)
	look["r_[suffix]"] = channels[1]
	look["g_[suffix]"] = channels[2]
	look["b_[suffix]"] = channels[3]

/datum/random_look/human
	species = list("Human", "Vatborn", "Vat-Grown", "Synthetic", "Early Synthetic")
	colors = list(
		"#F1D0B5" = 22, // Fair
		"#E6B98F" = 24, // Light
		"#D9A574" = 12,
		"#C8895A" = 16, // Medium
		"#A66A43" = 12, // Tan
		"#7A4A2E" = 9, // Brown
		"#4A2C1F" = 5, // Dark
	)
	/// Hair on people with fair and light skin.
	var/list/fair_hair_colors = list("#0a0a0a" = 8, "#2b1b12" = 16, "#46291a" = 20, "#6b4423" = 18, "#c9a35c" = 16, "#e0c68a" = 7, "#8c3b1c" = 9, "#8d8d8d" = 6, "#e6e6e6" = 3)
	var/list/dark_eye_colors = list("#2a170d" = 45, "#3b2314" = 35, "#64400f" = 15, "#5b7a3a" = 5)

/datum/random_look/human/get_hair_colors(body_color)
	return (body_color in list("#F1D0B5", "#E6B98F")) ? fair_hair_colors : hair_colors

/datum/random_look/human/make_look(species_name, gender)
	. = ..()
	if(.["body_color"] in list("#A66A43", "#7A4A2E", "#4A2C1F"))
		set_rgb(., "eyes", pickweight(dark_eye_colors))

/datum/random_look/reptilian
	species = list("Reptilian")
	colors = list("#5E8C4A" = 20, "#3F6B45" = 18, "#7C8A3C" = 14, "#8A6B3E" = 14, "#4C7F7A" = 10, "#A5532F" = 8, "#5A5F66" = 10, "#C2A15A" = 6)
	hair_chance = 0
	beard_chance = 0
	eye_colors = list("#d9a520" = 30, "#c4551c" = 20, "#7fae2e" = 20, "#b02a2a" = 10, "#2f8fa8" = 10)
	parts = list(
		"tail" = list("Smooth", "Short", "Spikes", "Dark Tiger", "Light Tiger"),
		"snout" = list("Sharp", "Round", "Sharp + Light", "Round + Light"),
		"horns" = list("None", "None", "Simple", "Short", "Curled", "Ram"),
	)

/datum/random_look/anthro
	species = list("Anthro")
	hair_chance = 45
	beard_chance = 0
	eye_colors = list("#64400f" = 25, "#d9a520" = 20, "#5b7a3a" = 15, "#2f5fa8" = 12, "#6aa7d6" = 10, "#2a170d" = 18)
	/// Animals: the colours of their fur, and the parts that go with it.
	var/list/animals = list(
		list("colors" = list("#D07A35", "#B9602A", "#8E8E94"), "second" = "#F2E8DA", "third" = "#33261F",
			"parts" = list("ears" = list("Fox"), "snout" = list("Mammal, Long"), "tail" = list("Fox"))),
		list("colors" = list("#8A8A90", "#66666E", "#A3988A", "#5A4A3E"), "second" = "#D9D4CA", "third" = "#2E2C30",
			"parts" = list("ears" = list("Wolf"), "snout" = list("Mammal, Long"), "tail" = list("Wolf"))),
		list("colors" = list("#D99A55", "#8C8378", "#4A464A", "#E3D5C0"), "second" = "#F1E9DC", "third" = "#5B4636",
			"parts" = list("ears" = list("Cat, normal", "Cat, Big"), "snout" = list("Tajaran, Normal"), "tail" = list("Cat"))),
		list("colors" = list("#A98A6A", "#D8CDBE", "#8B8782", "#6B4E38"), "second" = "#F0E6DA", "third" = "#5B4636",
			"parts" = list("ears" = list("Rabbit"), "snout" = list("Leporid"), "tail" = list("Rabbit"))),
		list("colors" = list("#6E737C", "#4F545E", "#8A6D55"), "second" = "#F0EEEA", "third" = "#2B2D33",
			"parts" = list("ears" = list("Husky"), "snout" = list("Husky"), "tail" = list("Husky"))),
		list("colors" = list("#A9744A", "#8C5D3A"), "second" = "#EBDCC6", "third" = "#4A3222",
			"parts" = list("ears" = list("Deer (ear)"), "snout" = list("Mammal, Short"), "tail" = list("Deer"), "horns" = list("None", "Antlers"))),
	)

/datum/random_look/anthro/New()
	. = ..()
	for(var/list/animal AS in animals)
		for(var/fur in animal["colors"])
			colors[fur] = 1

/datum/random_look/anthro/roll_parts(list/look, body_color)
	var/list/animal = pick(animals)
	var/fur = pick(animal["colors"])
	look["body_color"] = fur
	set_parts(look, animal["parts"], fur, animal["second"], animal["third"])

/datum/random_look/moth
	species = list("Moth")
	colors = list("#E5CD99" = 30, "#CDB48A" = 20, "#EFE6D2" = 15, "#A88C66" = 15, "#8F8578" = 10, "#C9A08A" = 10)
	hair_chance = 0
	beard_chance = 0
	eye_colors = list("#1a1214" = 50, "#3a1a1a" = 25, "#5a4a12" = 25)

/datum/random_look/moth/make_look(species_name, gender)
	. = ..()
	.["moth_wings"] = pick(GLOB.moth_wings_list - list("Burnt Off", "None"))

/datum/random_look/akula
	species = list("Akula")
	colors = list("#6F8AA6" = 25, "#4F6478" = 25, "#7D9A9E" = 15, "#8C93A0" = 20, "#3E4C63" = 15)
	second_color = "#E9EDF0"
	hair_chance = 60
	beard_chance = 0
	eye_colors = list("#d9a520" = 25, "#2f8fa8" = 30, "#3f7f4f" = 20, "#7d8790" = 25)
	parts = list(
		"tail" = list("Shark", "Akula"),
		"snout" = list("None", "Shark"),
	)

/datum/random_look/aquatic
	species = list("Aquatic")
	colors = list("#4F9A94" = 25, "#4C86A8" = 25, "#6FA886" = 20, "#5C6FA8" = 15, "#A87F9C" = 15)
	hair_chance = 60
	beard_chance = 0
	eye_colors = list("#d9a520" = 20, "#2f8fa8" = 30, "#1c2a3a" = 30, "#7fae2e" = 20)
	parts = list(
		"tail" = list("Fish"),
		"ears" = list("Fish"),
	)

/datum/random_look/skrell
	species = list("Skrell")
	colors = list("#4F8F9B" = 30, "#3E6FA0" = 25, "#5FA08A" = 25, "#7A6FB0" = 20)
	hair_chance = 0
	beard_chance = 0
	eye_colors = list("#141a20" = 60, "#2a2140" = 40)

/datum/random_look/insectoid
	species = list("Insectoid")
	colors = list("#6B5530" = 25, "#4E6B35" = 25, "#3F4458" = 15, "#8A6B2A" = 20, "#6B3530" = 15)
	hair_chance = 0
	beard_chance = 0
	eye_colors = list("#1a1214" = 50, "#8a1a1a" = 25, "#d9a520" = 25)
	parts = list(
		"tail" = list("None", "Insect"),
		"ears" = list("Insect antenna (coloring 2)", "Insect antenna 2 (coloring 2)"),
	)

/datum/random_look/resurgentis
	species = list("Resurgentis")
	colors = list("#780064" = 50, "#5E1A78" = 25, "#8A2A7A" = 25)
	// Their hair and eyes glow in the colour of their essence.
	hair_colors = list("#39ff7a" = 20, "#2fd8ff" = 20, "#ff4fd8" = 20, "#ffd23f" = 15, "#ff5a3c" = 15, "#b98cff" = 10)

/datum/random_look/resurgentis/make_look(species_name, gender)
	. = ..()
	.["r_eyes"] = .["r_hair"]
	.["g_eyes"] = .["g_hair"]
	.["b_eyes"] = .["b_hair"]

/// Rolls looks for this species. Null if it has none of its own.
/proc/roll_random_look(species_name, gender)
	var/datum/random_look/look = GLOB.random_looks[species_name]
	return look?.make_look(species_name, gender)

/// Gives them random looks that fit their species. FALSE if there are none for it.
/mob/living/carbon/human/proc/randomize_looks()
	var/list/look = roll_random_look(species.name, physique)
	if(!look)
		return FALSE
	for(var/variable in look)
		vars[variable] = look[variable]
	return TRUE

/// The same for a character file. The species is already picked.
/datum/preferences/proc/randomize_looks()
	var/list/look = roll_random_look(species, get_physique())
	if(!look)
		return FALSE
	for(var/variable in look)
		vars[variable] = look[variable]
	return TRUE
