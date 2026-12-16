//There has to be a better way to define this shit. ~ Z
//can't equip anything
/mob/living/carbon/xenomorph/attack_ui(slot_id)
	return

/mob/living/carbon/xenomorph/attack_animal(mob/living/M as mob)
	if(isanimal(M))
		var/mob/living/simple_animal/S = M
		if(!S.melee_damage)
			M.do_attack_animation(src)
			S.emote("me", EMOTE_TYPE_VISIBLE, "[S.friendly] [src]")
		else
			M.do_attack_animation(src, ATTACK_EFFECT_PUNCH)
			visible_message(span_danger("[S] [S.attacktext] [src]!"), null, null, 5)
			var/damage = S.melee_damage
			apply_damage(damage, BRUTE, blocked = MELEE, attacker = M)
			UPDATEHEALTH(src)
			log_combat(S, src, "attacked")


/mob/living/carbon/xenomorph/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return

	if(!ishuman(user))
		return

	if(status_flags & INCORPOREAL) //Incorporeal xenos cannot attack
		return

	var/mob/living/carbon/human/H = user

	H.changeNext_move(7)
	switch(H.a_intent)

		if(INTENT_HELP)
			if(handcuffed && !H.do_actions)
				H.visible_message(span_warning("\The [H] starts working on the shackles binding \the [src]."), \
					span_warning("You start working on the shackles binding \the [src]."), null, 5)
				if(do_mob(H, src, 15 SECONDS, BUSY_ICON_HOSTILE, BUSY_ICON_HOSTILE, extra_checks = CALLBACK(src, TYPE_PROC_REF(/datum, Adjacent), H)))
					if(handcuffed)
						H.visible_message(span_warning("\The [H] carefully removes the shackles from \the [src]."), \
							span_warning("You carefully remove the shackles from \the [src]."), null, 5)
						src.update_handcuffed()
						src.update_handcuffed_overlay()
						new /obj/item/restraints/handcuffs/shackles(src.loc)
				return
			if(stat == DEAD)
				H.visible_message(span_warning("\The [H] pokes \the [src], but nothing happens."), \
					span_warning("You poke \the [src], but nothing happens."), null, 5)
			else
				H.visible_message(span_notice("\The [H] pets \the [src]."), \
					span_notice("You pet \the [src]."), null, 5)

		if(INTENT_GRAB)
			if(H == src || anchored)
				return 0

			H.start_pulling(src)

		if(INTENT_DISARM, INTENT_HARM)
			var/datum/unarmed_attack/attack = H.species.unarmed
			if(!attack.is_usable(H))
				attack = H.species.secondary_unarmed
			if(!attack.is_usable(H))
				return FALSE

			if(!H.melee_damage)
				H.do_attack_animation(src)
				playsound(loc, attack.miss_sound, 25, TRUE, MEDIUM_SOUND_RANGE)
				visible_message(span_danger("[H] tried to [pick(attack.attack_verb)] [src]!"), null, null, 5)
				return FALSE

			H.do_attack_animation(src, ATTACK_EFFECT_YELLOWPUNCH)
			playsound(loc, attack.attack_sound, 25, TRUE, MEDIUM_SOUND_RANGE)
			visible_message(span_danger("[H] [pick(attack.attack_verb)] [src]!"), null, null, 5)
			apply_damage(melee_damage + attack.damage, BRUTE, blocked = MELEE, updating_health = TRUE, attacker = user)


//Hot hot Aliens on Aliens action.
//Actually just used for eating people.
/mob/living/carbon/xenomorph/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(status_flags & INCORPOREAL || xeno_attacker.status_flags & INCORPOREAL) //Incorporeal xenos cannot attack or be attacked
		return

	if(src == xeno_attacker)
		return TRUE

	if(xeno_attacker.handcuffed)
		return

	switch(xeno_attacker.a_intent)
		if(INTENT_HELP)
			if(is_on_fire())
				adjust_burning(-1)
				playsound(loc, 'sound/weapons/thudswoosh.ogg', 25, 1, 7)
				xeno_attacker.visible_message(span_danger("[xeno_attacker] tries to put out the fire on [src]!"), \
					span_warning("We try to put out the fire on [src]!"), null, 5)
				if(!is_on_fire())
					xeno_attacker.visible_message(span_danger("[xeno_attacker] has successfully extinguished the fire on [src]!"), \
						span_notice("We extinguished the fire on [src]."), null, 5)
					extinguish_mob()
				return TRUE
			if(handcuffed && !xeno_attacker.do_actions)
				xeno_attacker.visible_message(span_warning("\The [xeno_attacker] starts working on the shackles binding \the [src]."), \
					span_warning("You start working on the shackles binding \the [src]."), null, 5)
				if(do_mob(xeno_attacker, src, 15 SECONDS, BUSY_ICON_HOSTILE, BUSY_ICON_HOSTILE, extra_checks = CALLBACK(src, TYPE_PROC_REF(/datum, Adjacent), xeno_attacker)))
					if(handcuffed)
						xeno_attacker.visible_message(span_warning("\The [xeno_attacker] carefully removes the shackles from \the [src]."), \
							span_warning("You carefully remove the shackles from \the [src]."), null, 5)
						src.update_handcuffed()
						src.update_handcuffed_overlay()
						new /obj/item/restraints/handcuffs/shackles(src.loc)
			xeno_attacker.visible_message(span_notice("\The [xeno_attacker] caresses \the [src] with[ p_their()] scythe-like arm."), \
			span_notice("We caress \the [src] with our scythe-like arm."), null, 5)
			return TRUE
		if(INTENT_GRAB)
			return attack_alien_grab(xeno_attacker)
		if(INTENT_HARM, INTENT_DISARM)
			return attack_alien_harm(xeno_attacker)

///Drops an AOE of acid projectiles around the xeno
/mob/living/carbon/xenomorph/proc/acid_burst(quantity = 12, datum/ammo/xeno/ammo_type = ammo)
	var/list/bullets = list()
	for(var/i=1 to quantity)
		var/atom/movable/projectile/proj = new (src)
		proj.generate_bullet(ammo_type)
		bullets += proj
	INVOKE_ASYNC(src, GLOBAL_PROC_REF(bullet_burst), src, bullets, src, pick('sound/voice/alien/spitacid.ogg', 'sound/voice/alien/spitacid2.ogg'), 4, 2)
