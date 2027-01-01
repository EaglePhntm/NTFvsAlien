// Lets xenos get rid of their own tunnels, like they can with their other structures.

/// Is this one of our own, allowed to break the hive's structures?
/obj/structure/xeno/tunnel/proc/can_tear_down(mob/user)
	if(!isxeno(user) || isxenolarva(user) || istype(user, /mob/living/carbon/xenomorph/facehugger) || !issamexenohive(user))
		return FALSE
	var/mob/living/carbon/xenomorph/xeno = user
	return !!(xeno.xeno_flags & XENO_DESTROY_OWN_STRUCTURES)

/// Takes as long as any other structure of the hive.
/obj/structure/xeno/tunnel/proc/tear_down(mob/living/carbon/xenomorph/xeno)
	if(xeno.do_actions)
		return
	xeno.visible_message(span_xenonotice("\The [xeno] starts tearing down \the [src]!"), \
	span_xenonotice("We start to tear down \the [src]."))
	if(!do_after(xeno, 10 SECONDS, NONE, src, BUSY_ICON_GENERIC) || QDELETED(src))
		return
	xeno.do_attack_animation(src, ATTACK_EFFECT_CLAW)
	xeno.visible_message(span_xenonotice("\The [xeno] tears down \the [src]!"), \
	span_xenonotice("We tear down \the [src]."))
	playsound(src, SFX_ALIEN_RESIN_BREAK, 25, FALSE, MEDIUM_SOUND_RANGE)
	log_game("[key_name(xeno)] tore down their own hive's tunnel at [AREACOORD(src)].")
	take_damage(max_integrity)
