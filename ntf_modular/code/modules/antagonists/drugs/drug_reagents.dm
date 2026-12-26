/*
 * Made-up drugs from made-up plants. Nothing here is real, or made the way anything real is.
 * What turns into what is in drug_recipes.dm.
 */
/datum/reagent/street
	name = "Street Ingredient"
	description = "Ground-up plant or mineral."
	taste_description = "dirt"
	custom_metabolism = REAGENTS_METABOLISM
	can_synth = FALSE
	medbayblacklist = TRUE
	/// What the notebook says about it.
	var/notes = ""

// Straight from the ground.
/datum/reagent/street/glimmer
	name = "Glimmer Pulp"
	color = "#7be8c8"
	taste_description = "glowing mushroom"

/datum/reagent/street/dusk
	name = "Dusk Juice"
	color = "#5a3d7a"
	taste_description = "wet bark"

/datum/reagent/street/grit
	name = "Blue Grit"
	color = "#3f6fd8"
	taste_description = "sand"

/datum/reagent/street/syrup
	name = "Thorn Syrup"
	color = "#d8862b"
	taste_description = "sour fruit"

/datum/reagent/street/jelly
	name = "Static Jelly"
	color = "#e8e05a"
	taste_description = "a tingling tongue"

// Halfway there.
/datum/reagent/street/lantern_paste
	name = "Lantern Paste"
	color = "#b8f0a0"
	taste_description = "warm light"

/datum/reagent/street/dusk_resin
	name = "Dusk Resin"
	color = "#3a2a5a"
	taste_description = "tar and flowers"

// The product.
/datum/reagent/street/product
	/// How strong a speed change it gives. Below zero is faster.
	var/slowdown = 0
	/// How much it dulls pain.
	var/pain_relief = 0
	/// Stamina it gives back at a time.
	var/stamina = 0
	/// How bright the colours get.
	var/trip = 10
	/// What people feel now and then.
	var/list/feelings = list("You feel strange.")
	/// What they feel when it wears off, and how tired it makes them.
	var/comedown = "You feel empty."
	var/comedown_stamina = 20
	custom_metabolism = REAGENTS_METABOLISM * 0.5
	overdose_threshold = 20
	overdose_crit_threshold = 35

/datum/reagent/street/product/on_mob_add(mob/living/L, metabolism)
	. = ..()
	note_drug_customer(L)
	if(slowdown)
		L.add_movespeed_modifier(type, TRUE, 0, NONE, TRUE, slowdown)

/datum/reagent/street/product/on_mob_delete(mob/living/L, metabolism)
	. = ..()
	L.remove_movespeed_modifier(type)
	to_chat(L, span_warning(comedown))
	L.adjustStaminaLoss(comedown_stamina)

/datum/reagent/street/product/on_mob_life(mob/living/L, metabolism)
	L.reagent_pain_modifier += pain_relief
	if(stamina)
		L.adjustStaminaLoss(-stamina)
	L.set_drugginess(trip)
	if(prob(5))
		to_chat(L, span_notice(pick(feelings)))
	return ..()

/datum/reagent/street/product/overdose_process(mob/living/L, metabolism)
	L.jitter(5)
	L.hallucinate(5)
	L.apply_damage(0.5, TOX)

/datum/reagent/street/product/overdose_crit_process(mob/living/L, metabolism)
	L.apply_damages(0, 0, 2)
	if(prob(10))
		L.Unconscious(4 SECONDS)

/datum/reagent/street/product/halo
	name = "Halo"
	description = "A pale green street drug that puts a glow around everything."
	color = "#c8ffd8"
	taste_description = "mint and pennies"
	notes = "Everything glows and everybody is your friend. Takes the edge off pain."
	pain_relief = PAIN_REDUCTION_LIGHT
	trip = 15
	feelings = list("Everybody has a soft glow around them.", "The lights are singing.", "You love this place.")
	comedown = "The glow fades. Everything looks grey."

/datum/reagent/street/product/slowfall
	name = "Slowfall"
	description = "A thick purple street drug that makes time crawl."
	color = "#7a5ab8"
	taste_description = "cold honey"
	notes = "Like sinking into a warm bath. Kills a lot of pain, and makes you slow."
	pain_relief = PAIN_REDUCTION_HEAVY
	slowdown = 0.4
	trip = 5
	feelings = list("Your arms weigh nothing.", "There's no hurry.", "You sink a little further into the floor.")
	comedown = "You hit the ground, very softly."

/datum/reagent/street/product/redline
	name = "Redline"
	description = "A crackling orange street drug for people with somewhere to be."
	color = "#ff7a3a"
	taste_description = "lightning"
	notes = "You run and never tire. The bill comes at the end."
	slowdown = -0.25
	stamina = 3
	trip = 5
	overdose_threshold = 16
	overdose_crit_threshold = 26
	feelings = list("GO. GO. GO.", "Your heart is a drum.", "Everybody else is standing still!")
	comedown = "Your legs give out from under you."
	comedown_stamina = 70

/datum/reagent/street/product/ghostlight
	name = "Ghostlight"
	description = "A street drug that shines faintly in the dark. Users talk to people who aren't there."
	color = "#a0d8ff"
	taste_description = "somebody else's memory"
	notes = "You see things. Some of them are really there. Barely any pain gets through."
	pain_relief = PAIN_REDUCTION_VERY_HEAVY
	trip = 30
	feelings = list("Somebody just walked through that wall.", "Your grandmother says hello.", "There's a door in the sky.")
	comedown = "The people who weren't there leave without saying goodbye."

/datum/reagent/street/product/ghostlight/on_mob_life(mob/living/L, metabolism)
	if(prob(20))
		L.hallucinate(5)
	return ..()

/datum/reagent/street/product/comet
	name = "Comet"
	description = "A white-hot street drug that is hard to make and dangerous to take."
	color = "#ffffff"
	taste_description = "falling, upwards"
	notes = "Everything at once: speed, endurance and no pain at all. Two pills are one too many."
	pain_relief = PAIN_REDUCTION_VERY_HEAVY
	slowdown = -0.35
	stamina = 4
	trip = 40
	overdose_threshold = 9 // Two pills of the usual size are too many.
	overdose_crit_threshold = 18
	feelings = list("You are on fire and it is WONDERFUL.", "You can see your own thoughts leaving a trail.", "Nothing can touch you.")
	comedown = "You burn up on the way down."
	comedown_stamina = 100
