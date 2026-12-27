//Refer to life.dm for caller

/mob/living/carbon/human/finish_aura_cycle()
	var/update_required = FALSE
	if(set_mobility_aura(received_auras[AURA_HUMAN_MOVE] || 0))
		update_required = TRUE
	if(set_protection_aura(received_auras[AURA_HUMAN_HOLD] || 0))
		update_required = TRUE
	if(set_marksman_aura_aura(received_auras[AURA_HUMAN_FOCUS] || 0))
		update_required = TRUE
	if(set_flag_aura(received_auras[AURA_HUMAN_FLAG] || 0))
		update_required = TRUE

	if(update_required)
		hud_set_order()

	//Natural recovery; enhanced by hold/protection aura.
	if(protection_aura)
		var/aura_recovery_multiplier = 0.5 + 0.5 * protection_aura //Protection aura adds +50% recovery rate per point of leadership; +100% for an SL +200% for a CO/XO
		adjust_dizziness(- 3 * aura_recovery_multiplier)
		adjust_jitter(- 3 * aura_recovery_multiplier)

	return ..()

///Updates the mobility aura if it is actually changing
/mob/living/carbon/human/proc/set_mobility_aura(new_aura)
	if(mobility_aura == new_aura)
		return
	. = TRUE
	mobility_aura = new_aura
	if(!mobility_aura)
		remove_movespeed_modifier(MOVESPEED_ID_MOBILITY_AURA)
		return
	update_movespeed()

///The Move order negates armor slowdown rather than granting a flat speed boost.
///Each point of aura strength negates a third of the slowdown from worn armor/equipment, fully negating it at strength 3,
///plus a small flat speed boost.
/mob/living/carbon/human/update_movespeed(resort = TRUE)
	if(mobility_aura)
		var/negated_slowdown = additive_flagged_slowdown(SLOWDOWN_ARMOR, TRUE) * min(1, mobility_aura / 3)
		// Small flat speed boost: 0.1 per level, capped at 0.3
		var/flat_speed_boost = 0.1 * mobility_aura
		add_movespeed_modifier(MOVESPEED_ID_MOBILITY_AURA, FALSE, 0, NONE, TRUE, -(negated_slowdown + flat_speed_boost))
	return ..()

///Updates the protection aura if it is actually changing
/mob/living/carbon/human/proc/set_protection_aura(new_aura)
	if(protection_aura == new_aura)
		return
	protection_aura = new_aura
	return TRUE

///Updates the marksman aura if it is actually changing
/mob/living/carbon/human/proc/set_marksman_aura_aura(new_aura)
	if(marksman_aura == new_aura)
		return
	. = TRUE
	marksman_aura = new_aura
	SEND_SIGNAL(src, COMSIG_HUMAN_MARKSMAN_AURA_CHANGED, marksman_aura)

///Updates the flag aura if it is actually changing
/mob/living/carbon/human/proc/set_flag_aura(new_aura)
	if(flag_aura == new_aura)
		return
	. = TRUE
	health_threshold_crit += flag_aura * 10
	flag_aura = new_aura
	health_threshold_crit -= flag_aura * 10
