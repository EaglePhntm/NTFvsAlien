// ***************************************
// *********** Pulsing Reaper tiles
// ***************************************

/// A tile effect a Reaper leaves behind that pulses once a second until it expires.
/obj/effect/xenomorph/reaper_tile
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	/// The hive it sides with: its xenos are never hurt by it.
	var/hivenumber = XENO_HIVE_NORMAL
	/// The Reaper that made it, for logs.
	var/mob/living/carbon/xenomorph/creator
	var/lifetime = 1 SECONDS

/obj/effect/xenomorph/reaper_tile/Initialize(mapload, mob/living/carbon/xenomorph/reaper)
	. = ..()
	if(reaper)
		creator = reaper
		hivenumber = reaper.get_xeno_hivenumber()
		RegisterSignal(reaper, COMSIG_QDELETING, PROC_REF(clear_creator))
	QDEL_IN(src, lifetime)
	START_PROCESSING(SSprocessing, src)
	pulse()

/obj/effect/xenomorph/reaper_tile/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	creator = null
	return ..()

/obj/effect/xenomorph/reaper_tile/proc/clear_creator(datum/source)
	SIGNAL_HANDLER
	creator = null

/obj/effect/xenomorph/reaper_tile/process()
	pulse()

/obj/effect/xenomorph/reaper_tile/proc/pulse()
	for(var/mob/living/victim in loc)
		if(victim.stat == DEAD || (victim.status_flags & GODMODE))
			continue
		if(victim.get_xeno_hivenumber() == hivenumber)
			affect_ally(victim)
			continue
		affect_enemy(victim)

/obj/effect/xenomorph/reaper_tile/proc/affect_ally(mob/living/ally)
	return

/obj/effect/xenomorph/reaper_tile/proc/affect_enemy(mob/living/enemy)
	return

// *** Flesh Bloom *** //

/obj/effect/xenomorph/reaper_bloom
	parent_type = /obj/effect/xenomorph/reaper_tile
	name = "flesh bloom"
	desc = "A pulsing carpet of raw, wet flesh. It twitches when stepped on."
	icon = 'icons/Xeno/weeds.dmi'
	icon_state = "base"
	color = "#b0304a"
	alpha = 210
	layer = BELOW_MOB_LAYER
	lifetime = REAPER_BLOOM_DURATION

/obj/effect/xenomorph/reaper_bloom/affect_ally(mob/living/ally)
	var/mob/living/carbon/xenomorph/sister = ally
	if(!isxeno(sister))
		return
	if(!sister.getBruteLoss() && !sister.getFireLoss())
		return
	sister.adjustBruteLoss(-REAPER_BLOOM_HEAL, FALSE, TRUE)
	sister.adjustFireLoss(-REAPER_BLOOM_HEAL, FALSE, TRUE)
	sister.updatehealth()
	new /obj/effect/temp_visual/healing(loc)

/obj/effect/xenomorph/reaper_bloom/affect_enemy(mob/living/enemy)
	enemy.apply_damage(REAPER_BLOOM_DAMAGE, TOX, null, BIO, FALSE, FALSE, TRUE, REAPER_BLOOM_PENETRATION, creator)
	enemy.adjust_slowdown(REAPER_BLOOM_SLOWDOWN)

// *** Red Gas *** //

/obj/effect/xenomorph/reaper_gas
	parent_type = /obj/effect/xenomorph/reaper_tile
	name = "red gas"
	desc = "A low, reeking red haze. It smells like a slaughterhouse."
	// The same billowing 96x96 cloud as xeno smoke: each tile's puff overlaps its neighbours, so the
	// line reads as one rolling cloud instead of separate squares.
	icon = 'icons/effects/96x96.dmi'
	icon_state = "smoke"
	pixel_x = -32
	pixel_y = -32
	color = "#c4161c"
	alpha = REAPER_GAS_ALPHA
	plane = ABOVE_GAME_PLANE
	layer = FLY_LAYER
	lifetime = REAPER_GAS_DURATION

/obj/effect/xenomorph/reaper_gas/Initialize(mapload, mob/living/carbon/xenomorph/reaper)
	. = ..()
	setDir(pick(GLOB.cardinals))
	// Billow in, then thin out over the last second before it's gone.
	alpha = 0
	animate(src, alpha = REAPER_GAS_ALPHA, time = 0.6 SECONDS, easing = CIRCULAR_EASING|EASE_OUT)
	addtimer(CALLBACK(src, PROC_REF(fade_out)), max(0, lifetime - 1.2 SECONDS))

/obj/effect/xenomorph/reaper_gas/proc/fade_out()
	animate(src, alpha = 0, time = 1.2 SECONDS, easing = CIRCULAR_EASING|EASE_IN)

/obj/effect/xenomorph/reaper_gas/affect_enemy(mob/living/enemy)
	// Synthetics and robots don't breathe it.
	if(ishuman(enemy) && (issynth(enemy) || isrobot(enemy)))
		return
	enemy.apply_damage(REAPER_GAS_DAMAGE, TOX, null, BIO, FALSE, FALSE, TRUE, REAPER_GAS_PENETRATION, creator)

// ***************************************
// *********** Carrion Mantle
// ***************************************

/datum/status_effect/reaper_carrion_mantle
	id = "reaper_carrion_mantle"
	duration = REAPER_MANTLE_DURATION
	tick_interval = 1 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null
	/// What's left of the shield.
	var/shield = 0
	/// Whether the armor bonus is on, so it's only taken off once.
	var/armored = FALSE

/datum/status_effect/reaper_carrion_mantle/on_apply()
	if(!isxeno(owner))
		return FALSE
	shield = REAPER_MANTLE_SHIELD
	owner.soft_armor = owner.soft_armor.modifyAllRatings(REAPER_MANTLE_ARMOR)
	armored = TRUE
	owner.add_movespeed_modifier(MOVESPEED_ID_REAPER_MANTLE, TRUE, 0, NONE, TRUE, REAPER_MANTLE_SLOWDOWN)
	RegisterSignals(owner, list(COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE), PROC_REF(absorb_damage))
	RegisterSignals(owner, list(COMSIG_LIVING_STATUS_KNOCKDOWN, COMSIG_LIVING_STATUS_PARALYZE), PROC_REF(block_knockdown))
	update_visual()
	to_chat(owner, span_xenonotice("A mantle of flesh wraps around us."))
	return TRUE

/datum/status_effect/reaper_carrion_mantle/refresh()
	. = ..()
	shield = REAPER_MANTLE_SHIELD
	update_visual()

/datum/status_effect/reaper_carrion_mantle/on_remove()
	UnregisterSignal(owner, list(COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE, COMSIG_LIVING_STATUS_KNOCKDOWN, COMSIG_LIVING_STATUS_PARALYZE))
	if(armored)
		owner.soft_armor = owner.soft_armor.modifyAllRatings(-REAPER_MANTLE_ARMOR)
		armored = FALSE
	owner.remove_movespeed_modifier(MOVESPEED_ID_REAPER_MANTLE)
	owner.remove_filter(id)
	to_chat(owner, span_xenonotice("The mantle of flesh sloughs off."))
	return ..()

/datum/status_effect/reaper_carrion_mantle/tick(delta_time)
	shield = max(0, shield - REAPER_MANTLE_SHIELD_DECAY)
	update_visual()

/// The shield soaks incoming damage first. Healing passes straight through.
/datum/status_effect/reaper_carrion_mantle/proc/absorb_damage(datum/source, amount, list/amount_mod, passive)
	SIGNAL_HANDLER
	if(amount <= 0 || shield <= 0)
		return
	var/absorbed = min(amount, shield)
	shield -= absorbed
	amount_mod += absorbed
	update_visual()

/datum/status_effect/reaper_carrion_mantle/proc/block_knockdown(datum/source, amount, ignore_canstun)
	SIGNAL_HANDLER
	return COMPONENT_NO_STUN

/datum/status_effect/reaper_carrion_mantle/proc/update_visual()
	if(shield <= 0)
		owner.remove_filter(id)
		return
	owner.add_filter(id, 2, outline_filter(1 + 2 * (shield / REAPER_MANTLE_SHIELD), "#a0203080"))
