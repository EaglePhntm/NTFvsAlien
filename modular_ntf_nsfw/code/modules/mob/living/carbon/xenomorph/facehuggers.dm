// There are two kinds of facehugger. The normal ones are the parent type: they can go for three slots, leave an embryo and die.
// Latching ones are their children, further down, and stay on. What all huggers do belongs on the parent.
/obj/item/clothing/mask/facehugger
	equip_slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_UNDERWEAR|ITEM_SLOT_SHIRT
	worn_item_state_slots = list(slot_wear_mask_str = "facehugger_face", slot_underwear_str = "facehugger_crotch", slot_shirt_str = "facehugger_back")
	worn_icon_list = list(slot_wear_mask_str = 'ntf_modular/icons/Xeno/Effects.dmi', slot_underwear_str = 'ntf_modular/icons/Xeno/Effects.dmi', slot_shirt_str = 'ntf_modular/icons/Xeno/Effects.dmi')

//facehuggers which dont die after job's done but persist and are harder to remove.
/obj/item/clothing/mask/facehugger/latching
	name = "evolved larval facehugger"
	desc = "It has some sort of weird pulsating gigantic (for it's size) alien cock with bountiful massive balls and a strong boney tail."
	face_tint = TINT_5 //we want those to let more sight since they are persistent
	var/filter_color
	var/datum/reagent/injected_chemical_type
	var/amount_injected = 8
	var/special_effect_delay = 20 SECONDS
	var/mob/living/carbon/human/wearer
	var/cock_flavor = "girthy cock"
	var/harmless = FALSE
	strip_delay = 6 SECONDS //actually if you get facehugged you lose 10 seconds as is, crotch hugs are less disadvantageous for you tho.
	can_self_remove = TRUE
	COOLDOWN_DECLARE(implant_cooldown)
	var/last_came = 0

/obj/item/clothing/mask/facehugger/latching/check_lifecycle()
	if(attached) //we got a timer that adds check lifecycle for being dropped anyway.
		return
	. = ..()

/obj/item/clothing/mask/facehugger/latching/proc/burn_moment(datum/source, fire_stacks)
	SIGNAL_HANDLER
	kill_hugger()

/obj/item/clothing/mask/facehugger/latching/Initialize(mapload, ...)
	. = ..()
	if(filter_color)
		add_filter("base_color", -10, color_matrix_filter(filter_color))

/obj/item/clothing/mask/facehugger/latching/proc/special_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(can_implant_embryo(wearer) && !sterile)
		if(!wearer.client || flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_lovebold("[src] roughly slams it's [cock_flavor] into [wearer]'s [target_hole], a round bulge visibly sliding through as it inserts something into [wearer]!"),
			span_lovebold("[src] roughly thrusts it's [cock_flavor] into your [target_hole], a round bulge visibly sliding through as it inserts something into you!"),
			span_notice("You hear squelching."), vision_distance = 1)
		else
			wearer.visible_message(span_danger("[src] implants [wearer] with something!"),
			span_danger("[src] implants you with something!"),
			span_notice("You hear something."), vision_distance = 1)
		if(source && issamexenohive(source))
			implant_embryo(wearer, target_hole, 1, source = source)
		else
			implant_embryo(wearer, target_hole, 1, force_xenohive = hivenumber)
	else
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_lovebold("[src]'s [cock_flavor] cums thick globs of acidic cum into [wearer]'s [target_hole]!"),
			span_lovebold("[src]'s [cock_flavor] pumps thick globs of acidic cum into your [target_hole]!"),
			span_notice("You hear spurting."), vision_distance = 1)
			wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 10)
		else
			wearer.visible_message(span_danger("[src] injects [wearer] with a corrosive substance!"),
			span_danger("[src] injects you with a corrosive substance! It burns!"),
			span_notice("You hear injecting."), vision_distance = 1)
			wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/sfw, 10)
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 10)
	else
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/sfw, 10)
	if(!harmless)
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.reagents.add_reagent(/datum/reagent/toxin/acid/xeno_cum, 1)
		else
			wearer.reagents.add_reagent(/datum/reagent/toxin/acid/xeno_cum, 1)

/obj/item/clothing/mask/facehugger/latching/proc/thrust_effect()
	if(wearer?.client)
		var/flags = wearer.client.prefs.sex_pref_flags
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.sexcon.adjust_arousal(5)
		else
			wearer.adjustOxyLoss(1)
	else
		wearer.adjustOxyLoss(1)

//changed so we dont honk mimi when idling
/obj/item/clothing/mask/facehugger/latching/go_idle(hybernate = FALSE, no_activate = FALSE)
	if(stat == DEAD)
		return FALSE
	deltimer(jumptimer) //Clear jump timers
	deltimer(activetimer)
	remove_danger_overlay() //Remove the danger overlay
	if(stat == CONSCIOUS)
		update_icon()
	if(!attached && !(stasis || no_activate))
		activetimer = addtimer(CALLBACK(src, PROC_REF(go_active)), activate_time, TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_DELETE_ME)
		lifetimer = addtimer(CALLBACK(src, PROC_REF(check_lifecycle)), initial(lifecycle), TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_DELETE_ME)

/obj/item/clothing/mask/facehugger/latching/try_impregnate(mob/living/carbon/human/target)
	return

/obj/item/clothing/mask/facehugger/latching/process()
	if(stat == DEAD)
		return PROCESS_KILL
	INVOKE_ASYNC(src, PROC_REF(sex_process)) //so we can have random delays to make it less robotic between two huggers

/obj/item/clothing/mask/facehugger/latching/proc/sex_process()
	sleep(rand(1,6)) //tiny sleep to make it off-sync with self and other huggers
	if(!attached) //dont go further without a puss
		return
	if(!wearer)
		reset_attach_status()
		return
	if(wearer.stat == DEAD)
		reset_attach_status()
		return
	if((wearer.key && (wearer.afk_status == MOB_RECENTLY_DISCONNECTED || wearer.afk_status == MOB_DISCONNECTED)) || HAS_TRAIT(wearer, TRAIT_STASIS))
		wearer.visible_message(span_loveextreme("[src] loses interest in [wearer] as they seem absent."))
		reset_attach_status()
		return
	var/as_planned = wearer?.wear_mask == src || wearer?.w_underwear == src  || wearer?.w_undershirt == src
	if(!as_planned)
		reset_attach_status()
		return
	if(COOLDOWN_FINISHED(src, implant_cooldown))
		COOLDOWN_START(src, implant_cooldown, special_effect_delay)
		last_came = world.time
		special_effect()
		playsound(src, 'modular_ntf_nsfw/sound/misc/mat/endin.ogg', 50, TRUE, 7, ignore_walls = FALSE)
	else
		var/flags = SEXPREF_ALL
		if(wearer?.client)
			flags = wearer.client.prefs.sex_pref_flags
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_loveextreme("[src] roughly thrusts it's [cock_flavor] into [wearer]'s [target_hole]!"),
			span_loveextreme("[src] roughly thrusts it's [cock_flavor] into your [target_hole]!"),
			span_notice("You hear squelching."), vision_distance = 1)
			playsound(wearer, 'modular_ntf_nsfw/sound/misc/mat/segso.ogg', 50, TRUE, 5, ignore_walls = FALSE)
		thrust_effect()

/obj/item/clothing/mask/facehugger/latching/dropped(mob/user)
	clear_latching_user()
	if(QDELETED(src))
		return
	reset_attach_status()
	if(QDELETED(src))
		return
	activetimer = addtimer(CALLBACK(src, PROC_REF(go_active)), activate_time*2, TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_DELETE_ME)
	update_icon()

//claw
/obj/item/clothing/mask/facehugger/latching/clawer
	name = "evolved clawed facehugger"
	desc = "It has some sort of horrifying ribbed alien cock with small balls... And has sharp claws too. Fortunately it is easy to remove since most of its legs would be clawing at you."
	filter_color = COLOR_RED
	special_effect_delay = 15 SECONDS
	cock_flavor = "ribbed cock"
	strip_delay = 4 SECONDS //some claws are busy clawing instead of holding i guess

/obj/item/clothing/mask/facehugger/latching/clawer/special_effect()
	wearer.emote("scream")
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.visible_message(span_danger("[src] goes in a fucking-frenzy into [wearer]'s [target_hole] with it's [cock_flavor] while cumming!"),span_danger("[src] goes on a fucking-frenzy and shreds your [target_hole] sloppily with it's cumming [cock_flavor]!"), vision_distance = 1)
	else
		wearer.visible_message(span_danger("[src] goes in a frenzy!"),span_danger("[src] goes on a frenzy!"), vision_distance = 1)
	wearer.do_attack_animation(wearer, ATTACK_EFFECT_REDSLASH)
	wearer.do_attack_animation(wearer, ATTACK_EFFECT_CLAW)
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.sexcon.adjust_arousal(5)
	else
		wearer.adjustOxyLoss(1)
	wearer.apply_damage(CARRIER_SLASH_HUGGER_DAMAGE*2, BRUTE, BODY_ZONE_PRECISE_GROIN, MELEE)
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 7)
		wearer.reagents.add_reagent(/datum/reagent/toxin/acid/xeno_cum, 3)
	else
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/sfw, 7)
		wearer.reagents.add_reagent(/datum/reagent/toxin/acid/xeno_cum/sfw, 3)

/obj/item/clothing/mask/facehugger/latching/clawer/thrust_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.sexcon.adjust_arousal(5)
	else
		wearer.adjustOxyLoss(1)
	if(prob(20))
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_danger("[src] roughly fucks [wearer] with a [cock_flavor], damaging [wearer.p_their()] [target_hole]!"),span_danger("[src] churns your [target_hole] painfully with it's [cock_flavor]!"), vision_distance = 1)
		wearer.apply_damage(CARRIER_SLASH_HUGGER_DAMAGE/2, BRUTE, BODY_ZONE_PRECISE_GROIN, MELEE)
	if(prob(20))
		var/the_damage = CARRIER_SLASH_HUGGER_DAMAGE
		var/gangbang = 0
		for(var/obj/item/clothing/mask/facehugger/combat/slash/frens in orange(3, loc))
			gangbang ++
			break //we just need one confirmed rest dont matter.
		if(gangbang) //less damage if we got frens around cause we are op.
			the_damage *= 0.5
		wearer.do_attack_animation(wearer, ATTACK_EFFECT_REDSLASH)
		playsound(loc, SFX_ALIEN_CLAW_FLESH, 25, 1)
		var/affecting = ran_zone(null, 0)
		if(!affecting) //Still nothing??
			affecting = BODY_ZONE_CHEST //Gotta have a torso?!
		the_damage = wearer.check_shields(COMBAT_MELEE_ATTACK, the_damage, MELEE, shield_flags = SHIELD_FLAG_XENOMORPH)
		wearer.apply_damage(the_damage, BRUTE, affecting, MELEE) //Crap base damage after armour...
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_danger("[src] frantically claws [wearer] while fucking [wearer.p_their()] [target_hole]!"),span_danger("[src] frantically fucks your [target_hole] and claws you!"), vision_distance = 1)
		else
			wearer.visible_message(span_danger("[src] frantically claws [wearer]!"),span_danger("[src] frantically claws you!"), vision_distance = 1)

//chemical base -----------------------------
/obj/item/clothing/mask/facehugger/latching/chemical
	name = "evolved chemical facehugger base"
	desc = "It has some sort of weird slimy wriggly thick alien cock with MASSIVE balls storing chemicals..."
	injected_chemical_type = /datum/reagent/toxin/acid/potent_xenocum
	filter_color = COLOR_GREEN
	special_effect_delay = 20 SECONDS
	strip_delay = 6 SECONDS
	//not all are used but helpful
	var/static/list/hugger_smoke_list = list(
		/datum/reagent/toxin/xeno_neurotoxin = /datum/effect_system/smoke_spread/xeno/neuro/light,
		/datum/reagent/toxin/xeno_hemodile = /datum/effect_system/smoke_spread/xeno/hemodile,
		/datum/reagent/toxin/xeno_transvitox = /datum/effect_system/smoke_spread/xeno/transvitox,
		/datum/reagent/toxin/xeno_ozelomelyn = /datum/effect_system/smoke_spread/xeno/ozelomelyn,
		/datum/reagent/toxin/xeno_aphrotoxin = /datum/effect_system/smoke_spread/xeno/aphrotoxin,
		/datum/reagent/toxin/acid/potent_xenocum = /datum/effect_system/smoke_spread/xeno/acid/light,
		/datum/reagent/toxin/acid/potent_xenocum/sfw = /datum/effect_system/smoke_spread/xeno/acid/light,
	)


/obj/item/clothing/mask/facehugger/latching/chemical/special_effect()
	wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 10)
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.visible_message(span_loveextreme("[src] slams it's [cock_flavor] ballsdeep into [wearer]'s [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"),span_loveextreme("[src] slams it's [cock_flavor] ballsdeep into your [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"), vision_distance = 1)
		wearer.visible_message(span_lovebold("[injected_chemical_type.name] gas explodes out of [wearer]'s [target_hole], around [src]'s [cock_flavor]!"),span_lovebold("[injected_chemical_type.name] gas explodes out of your [target_hole], around [src]'s [cock_flavor]!"), vision_distance = 1)
	else
		wearer.visible_message(span_danger("[injected_chemical_type.name] gas vents out of [src]!"),span_danger("[injected_chemical_type.name] gas vents out of [src]!"), vision_distance = 1)
	var/smoke_choice = hugger_smoke_list[injected_chemical_type]
	if(smoke_choice)
		var/datum/effect_system/smoke_spread/smoke = new smoke_choice(get_turf(wearer))
		smoke.set_up(1, get_turf(wearer), 2)
		playsound(src, 'sound/effects/airhiss.ogg', 25)
		smoke.start()
	if(wearer.reagents.get_reagent_amount(injected_chemical_type) < 50)
		wearer.reagents.add_reagent(injected_chemical_type, amount_injected, no_overdose = TRUE)

/obj/item/clothing/mask/facehugger/latching/chemical/thrust_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(prob(5))
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_love("[src] slams it's [cock_flavor] ballsdeep into [wearer]'s [target_hole]! Leaking slightly..!"),span_love("[src] slams it's [cock_flavor] ballsdeep into your [target_hole]! Leaking slightly..!"), vision_distance = 1)
			wearer.sexcon.adjust_arousal(5)
		else
			wearer.visible_message(span_danger("[src] injects [wearer] with something!"),span_danger("[src] injects you with something!"), vision_distance = 1)
			wearer.adjustOxyLoss(1)
		wearer.reagents.add_reagent(injected_chemical_type, 1)
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.sexcon.adjust_arousal(5)
	else
		wearer.adjustOxyLoss(1)

/obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin
	name = "aphrotoxin hugger"
	injected_chemical_type = /datum/reagent/toxin/xeno_aphrotoxin
	filtercolor = COLOR_PINK

//aphrotox
/obj/item/clothing/mask/facehugger/latching/chemical/aphrotox
	name = "evolved aphrotoxin facehugger"
	desc = "It has some sort of weird slimy wriggly thick alien cock with MASSIVE balls storing some <b>pink</b> glowing chemical..."
	cock_flavor = "tentacle-like cock"
	injected_chemical_type = /datum/reagent/toxin/xeno_aphrotoxin
	filter_color = COLOR_PINK

/obj/item/clothing/mask/facehugger/latching/chemical/aphrotox/thrust_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(prob(5))
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_love("[src] slams it's [cock_flavor] ballsdeep into [wearer] and seemingly writhes it around [wearer.p_their()] [target_hole]! Rubbing pheromones inside..."),span_love("[src] slams it's [cock_flavor] ballsdeep into your [target_hole] writhes it around! You feel hotter..."), vision_distance = 1)
			wearer.sexcon.adjust_arousal(5)
		else
			wearer.visible_message(span_danger("[src] injects [wearer] with something!"),span_danger("[src] injects you with something!"), vision_distance = 1)
			wearer.adjustOxyLoss(1)
		wearer.reagents.add_reagent(injected_chemical_type, 1)
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.sexcon.adjust_arousal(5)
	else
		wearer.adjustOxyLoss(1)

/obj/item/clothing/mask/facehugger/latching/chemical/ozelomelyn
	name = "evolved ozelomelyn facehugger"
	desc = "It has some sort of knotted, thick alien cock with MASSIVE balls storing some <b>white</b> glowing chemical... Seems it uses the knot to pressurize gas inside it's victims before making it explode out all at once."
	cock_flavor = "knotted cock"
	injected_chemical_type = /datum/reagent/toxin/xeno_ozelomelyn
	filter_color = COLOR_MAGENTA

/obj/item/clothing/mask/facehugger/latching/chemical/neuro
	name = "evolved neurotoxin facehugger"
	desc = "It has some sort of knotted, thick alien cock with MASSIVE balls storing some <b>dark orange</b> glowing chemical... Seems it uses the knot to pressurize gas inside it's victims before making it explode out all at once."
	filter_color = COLOR_DARK_ORANGE
	injected_chemical_type = /datum/reagent/toxin/xeno_neurotoxin

/obj/item/clothing/mask/facehugger/latching/chemical/neuro
	name = "evolved neurotoxin facehugger"
	desc = "It has some sort of knotted, thick alien cock with MASSIVE balls storing some <b>dark orange</b> glowing chemical... Seems it uses the knot to pressurize gas inside it's victims before making it explode out all at once."
	filter_color = COLOR_DARK_ORANGE
	injected_chemical_type = /datum/reagent/toxin/xeno_neurotoxin

//acid
/obj/item/clothing/mask/facehugger/latching/chemical/acid
	name = "evolved acid facehugger"
	desc = "This repulsive looking thing's balls are bloated with throbbing, MASSIVE putrescent green sacks of flesh beneath massive similiarly green and massive shaft."
	cock_flavor = "acid-dripping cock"
	filter_color = COLOR_GREEN
	impact_time = 1 SECONDS
	activate_time = 1.5 SECONDS
	jump_cooldown = 1.5 SECONDS
	proximity_time = 0.5 SECONDS
	special_effect_delay = 20 SECONDS
	strip_delay = 6 SECONDS
	injected_chemical_type = /datum/reagent/toxin/acid/potent_xenocum
	amount_injected = 5

/obj/item/clothing/mask/facehugger/latching/chemical/acid/special_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		injected_chemical_type = /datum/reagent/toxin/acid/potent_xenocum
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 10)
		wearer.visible_message(span_loveextreme("[src] slams it's [cock_flavor] ballsdeep into [wearer]'s [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"),span_loveextreme("[src] slams it's [cock_flavor] ballsdeep into your [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"), vision_distance = 1)
		wearer.visible_message(span_danger("Acid spurts from [wearer]'s [target_hole] around [src]'s [cock_flavor]!!!"),span_danger("Acid spurts from your [target_hole] around [src]'s [cock_flavor]!!!"), vision_distance = 1)
	else
		injected_chemical_type = /datum/reagent/toxin/acid/potent_xenocum/sfw
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/sfw, 10)
		wearer.visible_message(span_danger("acid explodes out of [src]!"), vision_distance = 1)
	playsound(loc, 'sound/bullets/acid_impact1.ogg', 50, 1)
	for(var/turf/acid_tile AS in RANGE_TURFS(1, loc))
		xenomorph_spray(acid_tile, 2 SECONDS, 5, null, TRUE)
	if(wearer.reagents.get_reagent_amount(injected_chemical_type) < 50)
		wearer.reagents.add_reagent(injected_chemical_type, amount_injected, no_overdose = TRUE)
//resin
/obj/item/clothing/mask/facehugger/latching/chemical/resin
	name = "evolved resin facehugger"
	desc = "This truly bizzare creature has MASSIVE, purple, bloated balls and it's sticky massive cock drips with purple, viscous resin."
	cock_flavor = "resin-coated cock"
	filter_color = COLOR_STRONG_VIOLET
	impact_time = 1 SECONDS
	activate_time = 1.5 SECONDS
	jump_cooldown = 1.5 SECONDS
	proximity_time = 0.5 SECONDS
	special_effect_delay = 20 SECONDS
	strip_delay = 6 SECONDS
	injected_chemical_type = /datum/reagent/consumable/nutriment/cum/xeno/resin

/obj/item/clothing/mask/facehugger/latching/chemical/resin/special_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	wearer.emote("scream")
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		injected_chemical_type = /datum/reagent/consumable/nutriment/cum/xeno/resin
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/resin, 5)
		wearer.reagents.add_reagent(/datum/reagent/toxin/acid/xeno_cum, 1)
		wearer.visible_message(span_lovebold("[src] slams it's [cock_flavor] ballsdeep into [wearer]'s [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"),span_lovebold("[src] slams it's [cock_flavor] ballsdeep into your [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"), vision_distance = 1)
		wearer.visible_message(span_danger("Sticky resin spurts from [wearer]'s [target_hole] around [src]'s [cock_flavor]!"),span_danger("Sticky resin spurts from your [target_hole] around [src]'s [cock_flavor]!"), vision_distance = 1)
	else
		injected_chemical_type = /datum/reagent/consumable/nutriment/cum/xeno/resin/sfw
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/resin/sfw, 5)
		wearer.reagents.add_reagent(/datum/reagent/toxin/acid/xeno_cum/sfw, 1)
		wearer.visible_message(span_danger("resin explodes out of [src]!"),span_danger("resin explodes out of [src]!"), vision_distance = 1)
	playsound(loc, 'sound/bullets/acid_impact1.ogg', 50, 1)
	new /obj/alien/resin/sticky(get_turf(wearer), hivenumber) //no area effect but non thin sticky
	wearer.adjust_stagger(3 SECONDS)
	wearer.adjust_slowdown(15)
	if(wearer.reagents.get_reagent_amount(injected_chemical_type) < 50)
		wearer.reagents.add_reagent(injected_chemical_type, amount_injected, no_overdose = TRUE)

/obj/item/clothing/mask/facehugger/latching/chemical/resin/thrust_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(prob(5))
		if(flags & SEXPREF_FACEHUGGER_LEWD)
			wearer.visible_message(span_love("[src] slams it's [cock_flavor] ballsdeep into [wearer] and gets stuck in the resin filled [target_hole] for a moment! Leaking more resin inside..."),span_love("[src] slams it's [cock_flavor] ballsdeep into your [target_hole] and seems to get stuck in the resin packed hole for a moment! Leaking more resin inside..."), vision_distance = 1)
			wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/resin, 2)
			wearer.sexcon.adjust_arousal(5)
		else
			wearer.visible_message(span_danger("[src] covers [wearer] in resin!"),span_danger("[src] covers you in resin!"), vision_distance = 1)
			wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno/resin/sfw, 2)
			wearer.adjustOxyLoss(1)
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.sexcon.adjust_arousal(5)
	else
		wearer.adjustOxyLoss(1)


//lets change eggs to have a new state of maturity

/datum/action/ability/xeno_action/lay_egg
	/// What advanced eggs have in them when we can't select a hugger
	var/hugger_to_use = /obj/item/clothing/mask/facehugger/latching

/datum/action/ability/xeno_action/lay_egg/advanced
	name = "Lay Egg (Latching)"
	desc = "Create an egg that will grow a larval hugger after a short delay. Empty eggs can have huggers inserted into them. Right click to toggle laying alternate latching variant."
	action_icon_state = "lay_egg_adv_off"
	can_use_adv_huggers = TRUE

/datum/action/ability/xeno_action/lay_egg/advanced/queen
	name = "Lay Egg (Queen)"
	desc = "Create an egg that will grow a larval hugger after a short delay. Empty eggs can have huggers inserted into them. Right click to toggle laying alternate latching variant."

GLOBAL_LIST_INIT(hugger_to_latching, list(
		/obj/item/clothing/mask/facehugger/larval = /obj/item/clothing/mask/facehugger/latching,
		/obj/item/clothing/mask/facehugger/combat/slash = /obj/item/clothing/mask/facehugger/latching/clawer,
		/obj/item/clothing/mask/facehugger/combat/chem_injector/neuro = /obj/item/clothing/mask/facehugger/latching/chemical/neuro,
		/obj/item/clothing/mask/facehugger/combat/chem_injector/ozelomelyn = /obj/item/clothing/mask/facehugger/latching/chemical/ozelomelyn,
		/obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin = /obj/item/clothing/mask/facehugger/latching/chemical/aphrotox,
		/obj/item/clothing/mask/facehugger/combat/acid = /obj/item/clothing/mask/facehugger/latching/chemical/acid,
		/obj/item/clothing/mask/facehugger/combat/resin = /obj/item/clothing/mask/facehugger/latching/chemical/resin,
		/obj/item/clothing/mask/facehugger/combat/chem_injector/tricordrazine = /obj/item/clothing/mask/facehugger/latching/chemical/tricordrazine,
		))

/datum/action/ability/xeno_action/lay_egg/alternate_action_activate()
	. = ..()
	if(!can_use_adv_huggers) //using this like an unlock
		return
	use_advanced_huggers = !use_advanced_huggers
	xeno_owner.balloon_alert(xeno_owner, "[use_advanced_huggers ? "Latching" : "Normal"]")
	if(use_advanced_huggers)
		action_icon_state = "lay_egg_adv_on"
	else
		action_icon_state = "lay_egg_adv_off"
	update_button_icon()


/datum/action/ability/xeno_action/lay_egg/proc/advanced_plant_egg(turf/current_turf, mob/living/carbon/xenomorph/xeno, mob/living/carbon/xenomorph/user)
	var/the_hugger = hugger_to_use
	if(use_selected_hugger && xeno.selected_hugger_type)
		the_hugger = GLOB.hugger_to_latching[xeno_owner.selected_hugger_type]
	new /obj/alien/egg/hugger(current_turf, xeno.get_xeno_hivenumber(), the_hugger, hand_attach_time_multiplier)

//harmless corrupted special pet huggers
/obj/item/clothing/mask/facehugger/latching/friendly
	name = "Jamal"
	desc = "It has some sort of weird pulsating gigantic (for his size) alien cock with bountiful massive balls and a strong boney tail. This one seems to be modified to not have acidic-enough cum to hurt anyone and does not expire in a short time unlike usual huggers. Friend shaped? doubt. It's non-expirity cost it, it's fertility."
	filter_color = COLOR_RED_LIGHT
	hivenumber = XENO_HIVE_CORRUPTED
	harmless = TRUE
	strip_delay = 2 SECONDS
	special_effect_delay = 30 SECONDS

/obj/item/clothing/mask/facehugger/latching/friendly/special_effect()
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.visible_message(span_lovebold("[src]'s [cock_flavor] cums thick globs of acidic cum into [wearer]'s [target_hole]!"),
		span_lovebold("[src]'s [cock_flavor] pumps thick globs of acidic cum into your [target_hole]!"),
		span_notice("You hear spurting."), vision_distance = 1)
		wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 10)
	else
		//why are you here
		reset_attach_status()

//immortal
/obj/item/clothing/mask/facehugger/latching/friendly/check_lifecycle()
	return FALSE


/obj/item/clothing/mask/facehugger/latching/chemical/medical
	name = "medi-hugger"
	desc = "This truly bizzare creature has MASSIVE, bloated balls and his slippery, massive cock drips with strange reagents... \
	This one has the Novamed and Ninetails Corp logo tattooed on his left and right ballsack seperately. Looks like it can reproduce <b>injected</b> chemicals given \
	time and inject people in his own way or can be removed by drawing from it using a syringe perhaps. \ <br><br>Clearly this creature is one of a kind, bioengineered greatenss and can not be replaced without assistance of high command and research division's efforts all over again. Handle with care and keep away from ungas."
	cock_flavor = "medicine-coated cock"
	hivenumber = XENO_HIVE_CORRUPTED
	filter_color = COLOR_CYAN
	strip_delay = 2 SECONDS
	special_effect_delay = 30 SECONDS
	amount_injected = 15
	harmless = TRUE
	resistance_flags = UNACIDABLE //acid injection
	leap_range = 2 //carrying all that balls must be hard
	var/datum/reagent/producing_reagent = null


/obj/item/clothing/mask/facehugger/latching/chemical/medical/examine(mob/user)
	. = ..()
	if(producing_reagent)
		. += span_notice("His balls <span style='color: [initial(producing_reagent.color)]'><b>glow</b></span> with a <span style='color: [initial(producing_reagent.color)]'>faint hue</span>.")
	else
		. += span_notice("His balls are sad and empty... Waiting something to be injected to replicate it.</span>")
	if(last_came && (last_came + 3 MINUTES) > world.time)
		. += span_notice("He looks happy, easy to tell due to his cock throbbing, likely boosting chemical production.</span>")
	if(!reagents.total_volume)
		. += span_notice("\The [src]'s balls are empty!")
	else if (reagents.total_volume<= reagents.maximum_volume*0.3)
		. += span_notice("\The [src]'s balls are almost empty!")
	else if (reagents.total_volume<= reagents.maximum_volume*0.6)
		. += span_notice("\The [src]'s balls are moderately full.")
	else if (reagents.total_volume<= reagents.maximum_volume*0.9)
		. += span_notice("\The [src]'s balls are almost full!")
	else
		. += span_notice("\The [src]'s balls are full!")

/obj/item/clothing/mask/facehugger/latching/chemical/medical/Initialize(mapload, ...)
	. = ..()
	create_reagents(60, INJECTABLE|DRAWABLE)
	START_PROCESSING(SSobj, src) //normally huggers start processing on equip but this dont

/obj/item/clothing/mask/facehugger/latching/chemical/medical/process()
	if(stat == DEAD)
		return PROCESS_KILL
	if(producing_reagent && reagents.total_volume < reagents.maximum_volume && prob(10))
		var/produced_amount = rand(1,2)
		visible_message(span_notice("[src]'s balls churn as it produces some more reagents..."), vision_distance = 1)
		playsound(get_turf(src), 'sound/effects/bubbles.ogg', 10, TRUE, 1)
		if(last_came && (last_came + 3 MINUTES) > world.time) //sex boost
			produced_amount *= 3
		if(reagents.has_reagent(/datum/reagent/toxin/acid))
			Shake(duration = 0.5 SECONDS)
			produced_amount += round(max(1,reagents.get_reagent_amount(/datum/reagent/toxin/acid)))
			reagents.remove_all_type(/datum/reagent/toxin/acid)
		reagents.add_reagent(producing_reagent.type, produced_amount)
	. = ..()

/obj/item/clothing/mask/facehugger/latching/chemical/medical/sex_process()
	if(!attached) //dont go further without a puss
		return
	if(!wearer)
		reset_attach_status()
		return
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(!(flags & SEXPREF_FACEHUGGER_LEWD))
		visible_message(span_warning("[src] wonders what the hell you want from it with your prefs disabled."), vision_distance = 1)
		reset_attach_status()
	if(!producing_reagent && reagents.total_volume < 2)
		visible_message(span_warning("[src]'s [cock_flavor] is semi-hard and the balls are empty, they can't perform without a chemical introduced to them."), vision_distance = 1)
		reset_attach_status()
		return
	else if(reagents.total_volume < 2)
		visible_message(span_love("[src]'s [cock_flavor] pops out of [wearer]'s [target_hole] as the balls are finally empty and he is satisfied."), vision_distance = 1)
		reset_attach_status()
		return
	. = ..()

/obj/item/clothing/mask/facehugger/latching/chemical/medical/attackby(obj/item/I, mob/user, params)
	if(isreagentcontainer(I))
		return
	if(istype(I, /obj/item/healthanalyzer))
		to_chat(user,"Registered Xenomorph, reagents found: [english_list(reagents.reagent_list)].")
		playsound(user.loc, 'sound/items/healthanalyzer.ogg', 45)
		return
	. = ..()

/obj/item/clothing/mask/facehugger/latching/chemical/medical/on_reagent_change()
	if(reagents.has_reagent(/datum/reagent/hypervene))
		Shake(duration = 3 SECONDS)
		visible_message(span_green("[src] shakes violently and spurts all of his balls' contents onto the floor, though it looks painful,"), vision_distance = 2)
		playsound(loc, 'sound/voice/alien/facehugger_dies.ogg', 25, 1)
		playsound(loc, 'sound/items/hypospray.ogg', 50, 1)
		producing_reagent = null
		reagents.clear_reagents()
		return
	if(!producing_reagent)
		Shake(duration = 1 SECONDS)
		producing_reagent = reagents.reagent_list[1].type //take first thing when injected with anything
		visible_message(span_green("[src] shakes briefly and the glow on his balls change <span style='color: [initial(producing_reagent.color)]'>color</span> afterwards."), vision_distance = 2)


/obj/item/clothing/mask/facehugger/latching/chemical/medical/special_effect()
	wearer.reagents.add_reagent(/datum/reagent/consumable/nutriment/cum/xeno, 5)
	wearer.visible_message(span_loveextreme("[src] slams it's [cock_flavor] ballsdeep into [wearer]'s [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"),span_loveextreme("[src] slams it's [cock_flavor] ballsdeep into your [target_hole] and it's balls start to throb strongly, pumping thick globs of something inside!"), vision_distance = 1)
	wearer.visible_message(span_lovebold("[initial(producing_reagent.name)] gas explodes out of [wearer]'s [target_hole], around [src]'s [cock_flavor]!"),span_lovebold("[initial(producing_reagent.name)] gas explodes out of your [target_hole], around [src]'s [cock_flavor]!"), vision_distance = 1)
	var/datum/effect_system/smoke_spread/chem/smoke = new(get_turf(wearer))
	reagents.trans_to(smoke.chemholder, amount_injected/2)
	smoke.set_up(smoke.chemholder.reagents, 1, get_turf(wearer), 2)
	playsound(src, 'sound/effects/airhiss.ogg', 25)
	smoke.start()
	reagents.trans_to(wearer, amount_injected/2)

/obj/item/clothing/mask/facehugger/latching/chemical/medical/thrust_effect()
	if(prob(15))
		wearer.visible_message(span_love("[src] slams it's [cock_flavor] ballsdeep into [wearer]'s [target_hole]! Leaking slightly..!"),span_love("[src] slams it's [cock_flavor] ballsdeep into your [target_hole]! Leaking slightly..!"), vision_distance = 1)
		reagents.trans_to(wearer, 2)
		wearer.sexcon.adjust_arousal(5)
	wearer.sexcon.adjust_arousal(5)


//immortal
/obj/item/clothing/mask/facehugger/latching/chemical/medical/check_lifecycle()
	return FALSE

/obj/item/clothing/mask/facehugger/combat/chem_injector/tricordrazine
	name = "tricordrazine hugger"
	injected_chemical_type = /datum/reagent/medicine/tricordrazine
	filtercolor = COLOR_REAGENT_TRICORDRAZINE

/obj/item/clothing/mask/facehugger/latching/chemical/tricordrazine
	name = "evolved tricordrazine facehugger"
	desc = "It has some sort of weird jelly-like floppy thick alien cock with MASSIVE balls storing some <b>gray</b> glowing chemical... It can also fix overdose of tricordrazine."
	cock_flavor = "jelly-like cock"
	injected_chemical_type = /datum/reagent/medicine/tricordrazine
	filter_color = COLOR_REAGENT_TRICORDRAZINE

/obj/item/clothing/mask/facehugger/latching/chemical/tricordrazine/special_effect()
	. = ..()
	if(wearer.reagents.get_reagent_amount(injected_chemical_type) > REAGENTS_OVERDOSE)
		wearer.reagents.remove_all_type(injected_chemical_type)
	var/flags = SEXPREF_ALL
	if(wearer?.client)
		flags = wearer.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		wearer.visible_message(span_love("[src] ferociously slams it's [cock_flavor] ballsdeep into [wearer]'s [target_hole], expelling excess chemicals..!"),span_love("[src] ferociously slams it's [cock_flavor] ballsdeep into your [target_hole], expelling excess chemicals ..!"), vision_distance = 1)
		wearer.sexcon.adjust_arousal(5)
	else
		wearer.visible_message(span_notice("[src] filters something out of [wearer]'s blood!"),span_notice("[src] filters something out of your blood!"), vision_distance = 1)
		wearer.adjustOxyLoss(1)

// The following overrides restore the adult attachment and impregnation paths.

/obj/item/clothing/mask/facehugger/try_attach(mob/living/hugged, mob/user, no_evade)
	set_throwing(FALSE)
	leaping = FALSE
	update_icon()

	if(!iscarbon(hugged))
		return FALSE

	if(attached)
		return TRUE

	if((hugged.status_flags & GODMODE) || isxeno(hugged))
		return FALSE

	if(!can_implant_embryo(hugged))
		return FALSE // False if we are at the max embryos.

	if(isxeno(loc)) //Being carried? Drop it
		var/mob/living/carbon/xenomorph/X = loc
		X.dropItemToGround(src)
		X.update_icons()

	if(iscarbon(hugged))
		var/mob/living/carbon/huggedc = hugged
		if(!no_evade && huggedc.dir != dir && !huggedc.incapacitated() && huggedc.in_throw_mode)
			var/catch_chance = 80
			if(huggedc.dir == REVERSE_DIR(dir))
				catch_chance += 20
			var/mob/living/carbon/carbon_huggedc = huggedc
			if(istype(carbon_huggedc))
				catch_chance -= max(carbon_huggedc.shock_stage * 0.3, huggedc.getStaminaLoss() * 0.25)
			else
				catch_chance -= max(huggedc.getStaminaLoss() * 0.25)
			if(huggedc.get_inactive_held_item())
				catch_chance  *= 0.7
			if(huggedc.get_active_held_item())
				catch_chance *= 0.45
			if(huggedc.status_flags & XENO_HOST)
				catch_chance *= 0.25

			if(prob(catch_chance))
				huggedc.visible_message("<span class='notice'>[huggedc] snatches [src] out of the air and [pickweight(list("clobbers" = 30, "kills" = 30, "squashes" = 25, "dunks" = 10, "dribbles" = 5))] it!")
				kill_hugger()
				huggedc.throw_mode_off()
				return TRUE

	var/blocked = null //To determine if the hugger just rips off the protection or can infect.
	if(ishuman(hugged))
		var/mob/living/carbon/human/H = hugged
		if(attempt_lewd_attach(H))
			return TRUE

		if(!H.has_limb(HEAD))
			visible_message(span_warning("[src] looks for a face to hug on [H], but finds none!"))
			return FALSE

		if(H.head)
			var/obj/item/clothing/head/D = H.head
			if(istype(D))
				if(D.anti_hug > 0 || HAS_TRAIT(D, TRAIT_NODROP))
					blocked = D
					//D.anti_hug = max(0, --D.anti_hug)
					H.visible_message("<span class='danger'>[src] smashes against [H]'s [D.name], damaging it!")
					return FALSE
				else
					H.update_inv_head()

	if(hugged.wear_mask)
		var/obj/item/clothing/mask/W = hugged.wear_mask
		if(istype(W))
			if(istype(W, /obj/item/clothing/mask/facehugger))
				var/obj/item/clothing/mask/facehugger/hugger = W
				if(hugger.stat != DEAD)
					return FALSE

			if(W.anti_hug > 0 || HAS_TRAIT(W, TRAIT_NODROP))
				if(!blocked)
					blocked = W
				W.anti_hug = max(0, --W.anti_hug)
				hugged.visible_message(span_danger("[src] smashes against [hugged]'s [blocked]!"))
				return FALSE

			if(!blocked)
				hugged.visible_message(span_danger("[src] smashes against [hugged]'s [W.name] and rips it off!"))
				hugged.dropItemToGround(W)

				if(ishuman(hugged))
					var/mob/living/carbon/human/H = hugged
					var/obj/item/radio/headset/mainship/headset = H.wear_ear
					if(istype(headset))
						headset.disable_locator(40 SECONDS)
	if(blocked)
		hugged.visible_message(span_danger("[src] smashes against [hugged]'s [blocked]!"))
		return FALSE

	hugged.equip_to_slot(src, SLOT_WEAR_MASK)
	return TRUE

/obj/item/clothing/mask/facehugger/proc/attempt_lewd_attach(mob/living/carbon/human/target)
	target_hole = pick(HOLE_MOUTH, HOLE_VAGINA, HOLE_ASS)
	if(target.wear_mask)
		var/obj/item/clothing/mask/W = target.wear_mask
		if(istype(W))
			if(istype(W, /obj/item/clothing/mask/facehugger))
				var/obj/item/clothing/mask/facehugger/hugger = W
				if(hugger.stat != DEAD)
					target_hole = pick(HOLE_VAGINA, HOLE_ASS) //we try the others

		if(target_hole == HOLE_VAGINA || target_hole == HOLE_ASS) //check other holes if face full
			if(target.wear_suit)
				var/obj/item/clothing/suit/S = target.wear_suit
				if(istype(S))
					if(istype(S, /obj/item/clothing/mask/facehugger))
						var/obj/item/clothing/mask/facehugger/hugger = S
						if(hugger.stat != DEAD)
							return FALSE //face full, bottom full

					if(S.anti_hug > 0 || HAS_TRAIT(S, TRAIT_NODROP))
						return FALSE //couldnt grab bottoms either

	//there is atleast bottoms to hug.
	if(target_hole != HOLE_MOUTH)
		//try attach to undies first
		var/obj/item/clothing/undie = target.w_underwear
		var/obj/item/clothing/mask/facehugger/uhugger = target.w_underwear
		if(!undie || (!istype(uhugger) || (uhugger.stat == DEAD)) && !HAS_TRAIT(undie, TRAIT_NODROP))
			target.dropItemToGround(target.w_underwear)
			target.w_underwear = null
			if(target.w_underwear)
				visible_message("<span class='warning'>[src] rips into [target]'s [undie.name] and latches onto their pelvis!</span>")
			else
				visible_message("<span class='warning'>[src] latches onto [target]'s pelvis!</span>")
			target.equip_to_slot(src, SLOT_UNDERWEAR)
			return TRUE
		//try undershirt last
		var/obj/item/clothing/undershirt = target.w_undershirt
		var/obj/item/clothing/mask/facehugger/ushugger = target.w_undershirt
		if(!undershirt || (!istype(ushugger) || (ushugger.stat == DEAD)) && !HAS_TRAIT(undershirt, TRAIT_NODROP))
			target.dropItemToGround(target.w_undershirt)
			target.w_undershirt = null
			if(target.w_undershirt)
				visible_message("<span class='warning'>[src] rips into [target]'s [undershirt.name] and latches onto their back!</span>")
			else
				visible_message("<span class='warning'>[src] latches onto [target]'s back!</span>")
			target.equip_to_slot(src, SLOT_SHIRT)
			return TRUE
	target_hole = HOLE_MOUTH //default to mouth
	return FALSE //will mean its a non lewd hug if there is nothing blocking face and it picked mouth.

/obj/item/clothing/mask/facehugger/try_impregnate(mob/living/carbon/human/target)
	//ADD_TRAIT(src, TRAIT_NODROP, HUGGER_TRAIT)
	var/as_planned = target?.wear_mask == src  || target?.w_underwear == src || target?.w_undershirt == src
	var/flags = SEXPREF_ALL
	if(target?.client)
		flags = target.client.prefs.sex_pref_flags
	if((target.can_be_facehugged(src, FALSE, FALSE, TRUE)) && !sterile && as_planned && can_implant_embryo(target)) //is hugger still on face and can they still be impregnated
		if(source && (hivenumber == source.get_xeno_hivenumber()))
			implant_embryo(target, target_hole, source = source)
		else
			implant_embryo(target, target_hole, force_xenohive = hivenumber)
		sterile = TRUE
		kill_hugger()
	else
		reset_attach_status(as_planned)
		playsound(loc, 'sound/voice/alien/facehugger_dies.ogg', 25, 1, MEDIUM_SOUND_RANGE)
		activetimer = addtimer(CALLBACK(src, PROC_REF(go_active)), activate_time, TIMER_STOPPABLE|TIMER_UNIQUE)
		update_icon()
	if(as_planned)
		var/damage = 15
		if(sterile || target.status_flags & XENO_HOST)
			if(!target.client || (flags & SEXPREF_FACEHUGGER_LEWD))
				switch(target_hole)
					if(HOLE_MOUTH)
						target.visible_message("<span class='danger'>[src] falls limp after fucking [target]'s face with it's proboscis!</span>")
					if(HOLE_ASS)
						target.visible_message("<span class='danger'>[src] falls limp after fucking [target]'s ass!</span>")
					if(HOLE_VAGINA)
						target.visible_message("<span class='danger'>[src] falls limp after fucking [target.gender==MALE ? "itself on [target]'s cock" : "[target]'s vagina"]!</span>")
			if(ismonkey(target))
				damage = target.check_shields(COMBAT_MELEE_ATTACK, damage, MELEE, shield_flags = SHIELD_FLAG_XENOMORPH)
				if(damage)
					target.apply_damage(damage, BRUTE, BODY_ZONE_PRECISE_GROIN, MELEE, updating_health = TRUE)
		else //Huggered but not impregnated, deal damage.
			if((flags & SEXPREF_FACEHUGGER_LEWD))
				target.visible_message(span_danger("[src] frantically claws and fucks [target] before falling down!"),span_danger("[src] frantically claws and fucks you before falling down! Auugh!"))
			else
				target.visible_message(span_danger("[src] frantically claws [target] before falling down!"),span_danger("[src] frantically claws you before falling down! Auugh!"))
			damage = target.check_shields(COMBAT_MELEE_ATTACK, damage, MELEE, shield_flags = SHIELD_FLAG_XENOMORPH)
			if(damage)
				target.apply_damage(damage, BRUTE, BODY_ZONE_PRECISE_GROIN, MELEE, updating_health = TRUE)

/// Kills the hugger, should be self explanatory

/mob/living/carbon/human/can_be_facehugged(obj/item/clothing/mask/facehugger/F, check_death = TRUE, check_mask = TRUE, provoked = FALSE)
	if(check_death && stat == DEAD)
		return FALSE

	if(!provoked && F.issamexenohive(src)) //Check for our hive
		return FALSE

	if(F.combat_hugger) //Combat huggers will attack anything else
		return TRUE

	if((status_flags & GODMODE) || F.stat == DEAD)
		return FALSE

	if(species?.species_flags & SPECIES_NO_HUG)
		return FALSE

	if(!can_implant_embryo(src))
		return FALSE // False if we are at the max embryos.

	if(is_on_fire())
		return FALSE

	if(check_mask)
		if(wear_mask)
			var/obj/item/W = wear_mask
			if(HAS_TRAIT(W, TRAIT_NODROP))
				return FALSE
			if(istype(W, /obj/item/clothing/mask/facehugger)) //unholy if pyramid
				var/obj/item/clothing/mask/facehugger/hugger = W
				if(hugger.stat != DEAD)
					if(w_underwear)
						var/obj/item/U = w_underwear
						if(istype(U, /obj/item/clothing/mask/facehugger))
							var/obj/item/clothing/mask/facehugger/suithugger = U
							if(suithugger.stat != DEAD)
								if(w_undershirt)
									var/obj/item/Us = w_undershirt
									if(istype(Us, /obj/item/clothing/mask/facehugger))
										var/obj/item/clothing/mask/facehugger/shirthugger = U
										if(shirthugger.stat != DEAD)
											return FALSE

	return TRUE

// Restore the original NTF lewd attachment behavior for facehuggers only when
// the module is compiled. The non-adult base only targets the mask slot.
/obj/item/clothing/mask/facehugger/facehugger_register_source(mob/living/carbon/xenomorph/S)
	. = ..()
	if(!isxenofacehugger(source))
		return
	worn_item_state_slots = list(slot_wear_mask_str = "facehugger_face_slow", slot_underwear_str = "facehugger_crotch_slow", slot_shirt_str = "facehugger_back_slow")
	var/flags = SEXPREF_ALL
	if(S?.client)
		flags = S.client.prefs.sex_pref_flags
	if(!(flags & SEXPREF_FACEHUGGER_LEWD))
		worn_item_state_slots = list(slot_wear_mask_str = "facehugger_face_stop", slot_underwear_str = "facehugger_crotch_stop", slot_shirt_str = "facehugger_back_stop")

/obj/item/clothing/mask/facehugger/equipped(mob/living/user, slot)
	. = ..()
	if(!user)
		return
	if(slot != SLOT_WEAR_MASK && slot != SLOT_UNDERWEAR && slot != SLOT_SHIRT)
		return
	if(stat == DEAD)
		return
	var/flags = SEXPREF_ALL
	if(user.client)
		flags = user.client.prefs.sex_pref_flags
	if(!(flags & SEXPREF_FACEHUGGER_LEWD))
		worn_item_state_slots = list(slot_wear_mask_str = "facehugger_face_stop", slot_underwear_str = "facehugger_crotch_stop", slot_shirt_str = "facehugger_back_stop")
	if(slot == SLOT_WEAR_MASK)
		target_hole = HOLE_MOUTH
	else
		if(!issamexenohive(user))
			if(!user.has_status_effect(/datum/status_effect/facehugger_resistance))
				user.ParalyzeNoChain(10 SECONDS)
				user.apply_damage(50, STAMINA)
				user.apply_status_effect(/datum/status_effect/facehugger_resistance)
			else
				user.apply_damage(25, STAMINA)
		attached = TRUE
		go_idle(FALSE, TRUE)
		if(!sterile)
			addtimer(CALLBACK(src, PROC_REF(try_impregnate), user), IMPREGNATION_TIME)
	if(!sterile && (!user.client || (flags & SEXPREF_FACEHUGGER_LEWD)) && !istype(src, /obj/item/clothing/mask/facehugger/latching))
		playsound(src, 'modular_ntf_nsfw/sound/effects/alien_plapping.ogg', 5)

/// Latching huggers do what every hugger does when put on, and then hold on to their wearer
/obj/item/clothing/mask/facehugger/latching/equipped(mob/living/user, slot)
	. = ..()
	if(!user || stat == DEAD || (slot != SLOT_WEAR_MASK && slot != SLOT_UNDERWEAR && slot != SLOT_SHIRT))
		clear_latching_user()
		return
	setup_latching(user)

/obj/item/clothing/mask/facehugger/latching/proc/setup_latching(mob/living/user)
	if(user.sexcon && !user.sexcon.can_use_vagina() && target_hole == HOLE_VAGINA)
		target_hole = HOLE_ASS
	clear_latching_user() // It may go from one slot to another.
	wearer = user
	COOLDOWN_START(src, implant_cooldown, special_effect_delay/2)
	RegisterSignal(wearer, COMSIG_LIVING_IGNITED, PROC_REF(burn_moment))
	START_PROCESSING(SSobj, src)

/obj/item/clothing/mask/facehugger/latching/proc/clear_latching_user()
	if(wearer)
		UnregisterSignal(wearer, COMSIG_LIVING_IGNITED)
	wearer = null
	STOP_PROCESSING(SSobj, src)

// Restore the adult latching-hugger branch in the lay-egg action.

/datum/action/ability/xeno_action/lay_egg/action_activate(mob/living/carbon/xenomorph/user)
	var/mob/living/carbon/xenomorph/xeno = owner
	var/turf/current_turf = get_turf(owner)

	if(!current_turf.check_alien_construction(owner, planned_building = /obj/alien/egg/hugger))
		return fail_activate()

	if(!xeno.loc_weeds_type)
		to_chat(user, span_xenowarning("Our eggs wouldn't grow well enough here. Lay them on resin."))
		return fail_activate()

	owner.visible_message(span_xenonotice("[owner] starts planting an egg."), \
		span_xenonotice("We start planting an egg."), null, 5)

	if(!do_after(owner, 2.5 SECONDS, NONE, current_turf, BUSY_ICON_BUILD, extra_checks = CALLBACK(current_turf, TYPE_PROC_REF(/turf, check_alien_construction), owner)))
		return fail_activate()

	if(!xeno.loc_weeds_type)
		return fail_activate()

	if(!use_advanced_huggers)
		new /obj/alien/egg/hugger(current_turf, xeno.get_xeno_hivenumber(), use_selected_hugger ? xeno_owner.selected_hugger_type : null, hand_attach_time_multiplier)
	else
		advanced_plant_egg(current_turf, xeno, user)

	playsound(current_turf, 'sound/effects/splat.ogg', 15, 1, SHORT_SOUND_RANGE)

	succeed_activate()
	add_cooldown()
	owner.record_traps_created()
