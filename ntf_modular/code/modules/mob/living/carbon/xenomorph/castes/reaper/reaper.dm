/mob/living/carbon/xenomorph/reaper
	caste_base_type = /datum/xeno_caste/reaper
	name = "Reaper"
	desc = "A gaunt, long-limbed xenomorph. Its claws are crusted with something that used to be people."
	icon = 'ntf_modular/icons/Xeno/castes/reaper.dmi' //Reaper sprite from CMSS13 PR #6610 by TheKillfish (CC BY-SA 3.0)
	icon_state = "Reaper Walking"
	bubble_icon = "alienroyal"
	health = 400
	maxHealth = 400
	plasma_stored = 200
	pixel_x = -16
	mob_size = MOB_SIZE_BIG
	drag_delay = 6
	tier = XENO_TIER_TWO
	upgrade = XENO_UPGRADE_NORMAL
	/// Flesh resin: the Reaper's own resource, separate from plasma.
	var/flesh = 0
	/// Leftover fraction of passive gain between life ticks.
	var/flesh_partial = 0

/mob/living/carbon/xenomorph/reaper/Initialize(mapload, do_not_set_as_ruler, _hivenumber)
	. = ..()
	RegisterSignal(src, COMSIG_XENOMORPH_POSTATTACK_LIVING, PROC_REF(on_slash))
	update_flesh_display()

/mob/living/carbon/xenomorph/reaper/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD)
		return
	passive_flesh_gain(seconds_per_tick)

/// Passive gain only fills the bar up to the caste's passive cap; the rest has to be fought for.
/mob/living/carbon/xenomorph/reaper/proc/passive_flesh_gain(seconds)
	var/datum/xeno_caste/reaper/caste = xeno_caste
	var/cap = min(REAPER_FLESH_MAX, istype(caste) ? caste.flesh_passive_cap : REAPER_FLESH_PASSIVE_CAP)
	if(flesh >= cap)
		flesh_partial = 0
		return
	flesh_partial += REAPER_FLESH_PASSIVE_GAIN * seconds
	var/whole = round(flesh_partial)
	if(whole <= 0)
		return
	flesh_partial -= whole
	set_flesh(min(cap, flesh + whole))

/// A slash that lands on a living, non-xeno target feeds the Reaper.
/mob/living/carbon/xenomorph/reaper/proc/on_slash(datum/source, mob/living/target, damage, damage_mod)
	SIGNAL_HANDLER
	if(!reaper_can_feed_on(target))
		return
	add_flesh(REAPER_FLESH_MELEE_GAIN)

/// Whether hitting `target` earns flesh: living things that aren't xenos, and never machines.
/mob/living/carbon/xenomorph/reaper/proc/reaper_can_feed_on(mob/living/target)
	if(!isliving(target) || isxeno(target) || target.stat == DEAD)
		return FALSE
	if(issynth(target) || isrobot(target))
		return FALSE
	return TRUE

/mob/living/carbon/xenomorph/reaper/proc/set_flesh(amount)
	var/new_flesh = clamp(round(amount), 0, REAPER_FLESH_MAX)
	if(new_flesh == flesh)
		return
	flesh = new_flesh
	update_flesh_display()

/mob/living/carbon/xenomorph/reaper/proc/add_flesh(amount)
	set_flesh(flesh + amount)

/mob/living/carbon/xenomorph/reaper/proc/has_flesh(amount, silent = FALSE)
	if(flesh >= amount)
		return TRUE
	if(!silent)
		balloon_alert(src, "need [amount - flesh] more flesh!")
	return FALSE

/// Spends `amount` flesh. Returns FALSE (and spends nothing) if there isn't enough.
/mob/living/carbon/xenomorph/reaper/proc/use_flesh(amount, silent = FALSE)
	if(!has_flesh(amount, silent))
		return FALSE
	set_flesh(flesh - amount)
	return TRUE

/// Shows the flesh count on each Reaper ability button, red where there isn't enough for it.
/mob/living/carbon/xenomorph/reaper/proc/update_flesh_display()
	for(var/datum/action/ability/activable/xeno/reaper/ability in actions)
		ability.update_flesh_counter(flesh)

/mob/living/carbon/xenomorph/reaper/get_status_tab_items()
	. = ..()
	var/datum/xeno_caste/reaper/caste = xeno_caste
	. += "Flesh: [flesh]/[REAPER_FLESH_MAX] (passive gain up to [istype(caste) ? caste.flesh_passive_cap : REAPER_FLESH_PASSIVE_CAP])"
	var/cooldown_left = reaper_revive_cooldown_left(hivenumber)
	if(cooldown_left > 0)
		. += "Hive reanimation cooldown: [DisplayTimeText(cooldown_left)]"

/mob/living/carbon/xenomorph/reaper/primordial
	upgrade = XENO_UPGRADE_PRIMO
	upgrade_stored = TIER_TWO_THRESHOLD

// ***************************************
// *********** Evolving into a Reaper
// ***************************************

/// The Reaper evolves from any tier one xeno, like every other NTF tier two. NTF's tier two list lives in
/// a file this patch doesn't touch, so the Reaper is added wherever that list is offered.
/mob/living/carbon/xenomorph/get_evolution_options()
	. = ..()
	if(!islist(.) || HAS_TRAIT(src, TRAIT_STRAIN_SWAP))
		return
	if(!(GLOB.xeno_types_tier_two[1] in .) || (/datum/xeno_caste/reaper in .))
		return
	. = . + /datum/xeno_caste/reaper

/mob/living/carbon/xenomorph/reaper/ai

/mob/living/carbon/xenomorph/reaper/ai/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ai_controller, /datum/ai_behavior/xeno)
