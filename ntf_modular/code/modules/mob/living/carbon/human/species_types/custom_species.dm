/datum/species/resurgentis
	name = "Resurgentis"
	icobase = BODYPART_ICON_HUMAN
	unarmed_type = /datum/unarmed_attack/punch/medium
	species_flags = HAS_LIPS|HAS_UNDERWEAR|HAS_SKIN_COLOR
	count_human = TRUE
	joinable_roundstart = TRUE
	limb_type = SPECIES_LIMB_SPLURT
	splurt_limb_prefix = "human"
	screams = list(MALE = SFX_MALE_SCREAM, FEMALE = SFX_FEMALE_SCREAM)
	paincries = list(MALE = SFX_MALE_PAIN, FEMALE = SFX_FEMALE_PAIN)
	goredcries = list(MALE = SFX_MALE_GORED, FEMALE = SFX_FEMALE_GORED)
	gasps = list(MALE = SFX_MALE_GASP, FEMALE = SFX_FEMALE_GASP)
	coughs = list(MALE = SFX_MALE_COUGH, FEMALE = SFX_FEMALE_COUGH)
	warcries = list(MALE = SFX_MALE_WARCRY, FEMALE = SFX_FEMALE_WARCRY)
	special_death_message = "<big>You have perished.</big><br><small>But it is not the end of you yet... if you still have your body with your head still attached, wait until somebody can resurrect you...</small>"
	flesh_color = "#780064"
	base_color =  "#780064"
	total_health = 115
	brute_mod = 0.9
	burn_mod = 1.1
	hunger_mult = 1.3
	taste_sensitivity = TASTE_SENSITIVE
	force_emissives = TRUE
	force_hair_emissive = TRUE
	force_eye_emissive = TRUE
	species_description = "<br /><br /><b>Lore</b>:<br /><br /> \
	The Resurgentis are one of the oldest species of humanoids after humans, they are the primary population of phantom city, the now biggest free city of the new world.<br /><br /> \
	They have been -allegedly-, ancestrally created by the death god although they are not undead or anything, legends say, they are made from altered semi-undead humans who were supposed to be the superior race...<br /><br /> \
	While their ancestors are semi-undead, their offspring, therefore entirety of the race except the tree originals are entirely living.<br /><br /> \
	They usually aren't happy to hear about the racist remark towards them, 'reapers' to shorten their species name, for the reason their ancestors and certain today's groups have been associated with cannibalism,<br /><br /> \
	alongside certain cannibal tribes in 'middle ages' of the New World and even todays in no mans land.<br /><br /><br /><br /> \
	<b>Physiology</b>:<br /><br /> \
	Due to their allegedly designed physiology, they have a greater tolerance to pain and damage, mostly due to their denser muscles, slightly larger size and unique blood.<br /><br /> \
	However they are also more vulnerable to burning damage due to their poor body insulation and temperature regulation due to larger size and also due to their blood. <br /><br /> \
	They are also known for their purple skin and unique glowing neon colored 'essence' (or the mentioned blood) of many colors, which determine the color of their glowing hair, glowing iris-invisible eyes, colors, their blood is oddly compatible with humans given the types match as usual (although resurgentis have more blood types than humans).<br /><br /><br /><br /> \
	The luminosity of their blood is lost shortly after upon exiting their circulatory system, as if indicating life force, similiarly older resurgentis tend to have a dimmer glow. <br /><br />\
	Resurgentis males' muscles are naturally built to be stronger while female are more wired for agility and dexterity while still being slightly stronger than the average human. <br /><br /> \
	Mismatched color of glowing parts are a rare sight but not unheard of, though some people may call them murk blood or mutants, there is no evidence to support these claims. <br /><br /> \
	Crossbreeds with resurgentis are usually sterile and with potential for disabilities such as muteness or else, due to the strange genes of resurgentis, and the said dominant genes make the crossbreeds \
	result in largely resurgentis-appearing offspring with features from the other race. <br /><br />\
	The resurgentis have extremely low birth rate due to the short lifespan of eggs of females and scarcer ovulation cycles, therefore putting their species at risk of extinction due to the high violence of Phantom City and overall the world, <br /><br /><br /><br /> \
	They can't have black essence color, and white is considered extremely rare, being more resillient to psionics and mind control for unknown reasons and is seen as a gift from the death god, made to protect themselves from the corruption in the world.<br /><br /><br /><br /> \
	<b>Psychology</b>:<br /><br /> \
	They are largely human-like behaving although somewhat more impulsive and prone to acting on their instincts.<br /><br /> \
	Cryostatis is more disorienting to resurgentis than to other species, mentally and physically.<br /><br /> \
	Resurgentis are the prime prey of Corrupted (the shadowy monsters that started emerging after the great war.), they are able to be corrupted into one of them through 'mind flayers' fog, except the white essence resurgentis, phantom city had to fight sieges of those things in the past.<br /><br />\
	They are known for their aggressive behavior and tendency to go into a berserk rage when injured or provoked, especially if they are of weak will.<br /><br /><br /><br /> \
	<br /><br /><b>Mechanics:</b><br /><br /> \
	-Last Stand-<br /><br />\
	Resurgentis have a unique ability to go into a berserk rage when critically injured, granting them temporary healing, boosts to their speed and making them withstand dying out of pure rage and determination for its short duration, but leaving them exhausted once the effect ends. Cooldown is automatically refreshed in 5 minutes.<br /><br /> \
	-Dense Muscles-<br /><br />\
	Resurgentis have slightly more brute resistance than humans, slight more health and somewhat stronger punches, but they get hungry 30% faster.<br /><br />\
	-Temperature unregulation-<br /><br />\
	Resurgentis have poor body insulation and temperature regulation, making them more vulnerable to burning damage due to their larger size and phsiology.<br /><br /> \
	-Glowing Essence-<br /><br />\
	Resurgentis have a unique glowing neon colored 'essence' (or the mentioned blood) of many colors, which determine the color of their glowing hair, glowing iris-invisible eyes, colors. <b>This makes them impossible to hide in the dark without covering those up."

	inherent_actions = list(/datum/action/ability/last_stand)

/datum/species/resurgentis/proc/random_essence_color()
	var/static/list/essence_colors = list(
		"#FF00FF", // magenta
		"#00FFFF", // cyan
		"#39FF14", // neon green
		"#FF3131", // neon red
		"#FFD700", // gold
		"#FF6EC7", // neon pink
		"#8A2BE2", // violet
		"#FF8C00", // orange
		"#1E90FF", // blue
		"#00FF7F", // spring green
		"#FF4500", // orange red
		"#7DF9FF", // electric blue
	)
	if(prob(2))
		return "#FFFFFF" // Extremely rare white essence.
	return pick(essence_colors)

/datum/species/resurgentis/proc/apply_essence_color_to_human(mob/living/carbon/human/H, essence_color)
	var/red = hex2num(copytext(essence_color, 2, 4))
	var/green = hex2num(copytext(essence_color, 4, 6))
	var/blue = hex2num(copytext(essence_color, 6, 8))
	H.r_hair = red
	H.g_hair = green
	H.b_hair = blue
	H.r_facial = red
	H.g_facial = green
	H.b_facial = blue
	H.r_grad = red
	H.g_grad = green
	H.b_grad = blue
	H.r_eyes = red
	H.g_eyes = green
	H.b_eyes = blue
	H.hair_emissive = TRUE
	H.eye_emissive = TRUE
	H.allow_emissives = TRUE
	H.character_blood_color = essence_color

/datum/species/resurgentis/proc/apply_essence_color_to_preferences(datum/preferences/prefs, essence_color)
	var/red = hex2num(copytext(essence_color, 2, 4))
	var/green = hex2num(copytext(essence_color, 4, 6))
	var/blue = hex2num(copytext(essence_color, 6, 8))
	prefs.r_hair = red
	prefs.g_hair = green
	prefs.b_hair = blue
	prefs.r_facial = red
	prefs.g_facial = green
	prefs.b_facial = blue
	prefs.r_grad = red
	prefs.g_grad = green
	prefs.b_grad = blue
	prefs.r_eyes = red
	prefs.g_eyes = green
	prefs.b_eyes = blue
	prefs.blood_color = essence_color
	prefs.hair_emissive = TRUE
	prefs.eye_emissive = TRUE
	prefs.allow_emissives = TRUE

/datum/species/resurgentis/randomize_npc_appearance(mob/living/carbon/human/H)
	var/essence_color = random_essence_color()
	if(base_color)
		H.body_color = base_color
	apply_essence_color_to_human(H, essence_color)

/datum/species/resurgentis/randomize_character_preferences(datum/preferences/prefs)
	var/essence_color = random_essence_color()
	if(base_color)
		prefs.body_color = base_color
	apply_essence_color_to_preferences(prefs, essence_color)

/datum/species/resurgentis/apply_damage(damage, damagetype, def_zone, blocked, sharp, edge, updating_health, penetration, mob/living/attacker, mob/living/carbon/human/victim, organ_share = 0)
	. = ..()
	var/health = (victim.status_flags & GODMODE) ? victim.maxHealth : (victim.maxHealth - victim.getFireLoss() - victim.getBruteLoss())
	if(health <= victim.get_death_threshold())
		return
	var/datum/action/ability/last_stand/rage_ability = victim.actions_by_path[/datum/action/ability/last_stand]
	if(!rage_ability)
		return
	if(health > victim.health_threshold_crit)
		return
	if(!rage_ability.action_cooldown_finished() || !rage_ability.can_use_action(silent = TRUE))
		return
	rage_ability.action_activate()

/datum/unarmed_attack/punch/medium
	attack_verb = list("punches","busts","jabs")
	damage = 6

/datum/action/ability/last_stand
	name = "Last Stand"
	action_icon_state = "frenzy"
	desc = "Your body is wired to go into a rage when you are critically injured, you are able to withstand dying out of rage and determination for it's short duration, but it leaves you severely exhausted once the effect ends. Power scales with how hurt you are. <br><br> Triggers automatically when your health drops to critical. Cooldown is automatically refreshed in 5 minutes."
	cooldown_duration = 5 MINUTES
	use_state_flags = ABILITY_USE_BUCKLED|ABILITY_USE_BUSY|ABILITY_USE_HANDCUFFED|ABILITY_USE_INCAP|ABILITY_USE_LYING|ABILITY_USE_STAGGERED|ABILITY_USE_NOTTURF
	COOLDOWN_DECLARE(footstep_cd)

//basically stolen from rav but shittier
/datum/action/ability/last_stand/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/carbon/carbon_owner = owner
	if(!carbon_owner)
		return FALSE
	if(carbon_owner.stat == DEAD)
		return FALSE
	if(carbon_owner.health > (carbon_owner.maxHealth * 0.5)) //can be manually triggered below half health
		if(!silent)
			to_chat(owner, span_danger("Your health isn't low enough to rage! You must take [carbon_owner.health - (carbon_owner.maxHealth * 0.5)] more damage!"))
		return FALSE


/datum/action/ability/last_stand/action_activate()
	var/mob/living/carbon/carbon_owner = owner
	if(!carbon_owner)		return FALSE
	var/chealth = carbon_owner.health
	if(chealth < 0)
		chealth = ((-1 * chealth) + carbon_owner.maxHealth) //they lost their entire health and went negative so we consider that.
	else
		chealth = carbon_owner.maxHealth - chealth
	var/rage_power = (chealth / carbon_owner.maxHealth)
	rage_power = max(0.5, rage_power) // Calculate the power of our rage; scales with difference between current and max HP.
	var/rage_power_radius = CEILING(rage_power, 1) //Define radius of the SFX

	carbon_owner.visible_message(span_danger("\The [carbon_owner] becomes frenzied, bellowing with a roar!"), \
	span_userdanger("You bellow as your fury overtakes you!"))
	carbon_owner.do_jitter_animation(1000)

	carbon_owner.reagents.add_reagent(/datum/reagent/medicine/adrenaline, round(rage_power*4), no_overdose = TRUE)
	carbon_owner.reagents.add_reagent(/datum/reagent/medicine/regen, 15, no_overdose = TRUE)
	carbon_owner.reagents.add_reagent(/datum/reagent/medicine/tramadol, 15, no_overdose = TRUE)
	carbon_owner.adjustBruteLoss(-carbon_owner.getBruteLoss(TRUE) * (max(0.30, rage_power/3)))
	carbon_owner.adjustFireLoss(-carbon_owner.getFireLoss(TRUE) * (max(0.30, rage_power/3)))
	carbon_owner.Stun(1 SECONDS)
	carbon_owner.emote("me", 1, "slams their fist to the ground.")
	carbon_owner.health_threshold_crit = -100 //stop when u dead
	playsound(carbon_owner.loc, 'ntf_modular/sound/effects/ut-heavy-hit.ogg', 50)

	for(var/turf/affected_tiles AS in RANGE_TURFS(rage_power_radius, carbon_owner.loc))
		affected_tiles.Shake(duration = 1 SECONDS) //SFX

	for(var/mob/living/affected_mob in cheap_get_living_near(carbon_owner, rage_power_radius)) //Roar that applies cool SFX
		if(affected_mob == carbon_owner)
			continue
		if(factions_are_allied(carbon_owner.faction, affected_mob.faction))
			continue
		if(affected_mob.stat || affected_mob == carbon_owner) //We don't care about the dead/unconsious
			continue

		affected_mob.adjust_stagger(1 SECONDS)
		shake_camera(affected_mob, 1 SECONDS, 1)
		affected_mob.Shake(duration = 1 SECONDS) //SFX

		if(rage_power >= RAVAGER_RAGE_SUPER_RAGE_THRESHOLD && affected_mob.hud_used) //If we're super pissed it's time to get crazy
			var/atom/movable/plane_master_controller/game_plane_master_controller = affected_mob.hud_used.plane_master_controllers[PLANE_MASTERS_GAME]
			game_plane_master_controller.add_filter("rage_outcry", 2, radial_blur_filter(0.07))
			for(var/dm_filter/filt AS in game_plane_master_controller.get_filters("rage_outcry"))
				animate(filt, size = 0.12, time = 5, loop = -1)
			addtimer(CALLBACK(game_plane_master_controller, TYPE_PROC_REF(/datum, remove_filter), "rage_outcry"), 1 SECONDS)

	carbon_owner.add_filter("last_stand_outline", 5, outline_filter(1.5, COLOR_RED)) //Set our cool aura; also confirmation we have the buff
	carbon_owner.set_stagger(0)

	//Too angry to be stunned/slowed/staggered/knocked down
	ADD_TRAIT(carbon_owner, TRAIT_PAIN_IMMUNE, "[type]")
	ADD_TRAIT(carbon_owner, TRAIT_STUNIMMUNE, "[type]")
	ADD_TRAIT(carbon_owner, TRAIT_SLOWDOWNIMMUNE, "[type]")
	ADD_TRAIT(carbon_owner, TRAIT_STAGGERIMMUNE, "[type]")

	RegisterSignal(carbon_owner, COMSIG_HUMAN_MOVED, PROC_REF(sound_footstep))
	addtimer(CALLBACK(src, PROC_REF(rage_warning)), RAVAGER_RAGE_DURATION * RAVAGER_RAGE_WARNING)
	addtimer(CALLBACK(src, PROC_REF(rage_deactivate)), RAVAGER_RAGE_DURATION)

	log_combat(owner, src, "activated", "strength = [rage_power], radius = [rage_power_radius] (injected [round(rage_power*4)] adrenaline)")
	succeed_activate()
	add_cooldown()

/datum/action/ability/last_stand/proc/sound_footstep()
	if(COOLDOWN_FINISHED(src, footstep_cd))
		COOLDOWN_START(src, footstep_cd, 0.5 SECONDS)
		playsound(owner.loc, pick(list('ntf_modular/sound/effects/dt-step-1.ogg', 'ntf_modular/sound/effects/dt-step-2.ogg')), 100)

///Warns the user when his rage is about to end.
/datum/action/ability/last_stand/proc/rage_warning()
	if(QDELETED(owner))
		return
	to_chat(owner,span_userdanger("Your rage begins to subside... [initial(name)] will only last for only [RAVAGER_RAGE_DURATION * (1-RAVAGER_RAGE_WARNING) * 0.1] more seconds!"))

///Called when we want to end the Rage effect
/datum/action/ability/last_stand/proc/rage_deactivate()
	if(QDELETED(owner))
		return
	UnregisterSignal(owner, COMSIG_HUMAN_MOVED)
	var/mob/living/carbon/carbon_owner = owner
	carbon_owner.health_threshold_dead = initial(carbon_owner.health_threshold_dead)
	carbon_owner.health_threshold_crit = initial(carbon_owner.health_threshold_crit)
	owner.do_jitter_animation(1000)
	owner.remove_filter("last_stand_outline")
	owner.visible_message(span_warning("[owner] seems to tire out."), \
	span_userdanger("Your rage subsides and its power leaves your body, leaving you exhausted."))

	owner.remove_movespeed_modifier(MOVESPEED_ID_RAVAGER_RAGE) //Reset speed

	REMOVE_TRAIT(owner, TRAIT_PAIN_IMMUNE, "[type]")
	REMOVE_TRAIT(owner, TRAIT_STUNIMMUNE, "[type]")
	REMOVE_TRAIT(owner, TRAIT_SLOWDOWNIMMUNE, "[type]")
	REMOVE_TRAIT(owner, TRAIT_STAGGERIMMUNE, "[type]")
