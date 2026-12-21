// Adult bedroll grenade formerly embedded in the base outfit file.
/obj/item/explosive/grenade/bednade
	name = "Quik-Clap Grenade"
	icon_state = "grenade_sticky_pmc"
	color = COLOR_RED
	desc = "Unfolds into a quik-clap bedroll, to be used by security forces for emergency field administration of cock upon lawbreakers. The very dense grenade itself is good as a nonlethal throwable that stuns and tires enemies, if it manages to capture someone, it will automatically present the lawbreaker on the bed but... It does not really bind them."
	hit_sound = null
	det_time = 3 SECONDS

/obj/item/explosive/grenade/bednade/throw_impact(atom/hit_atom, speed, bounce)
	. = ..()
	if(isliving(hit_atom))
		var/mob/living/target = hit_atom
		target.ImmobilizeNoChain(1.5 SECONDS)
		target.adjustStaminaLoss(60)
		playsound(target.loc, SFX_PUNCH, 25, TRUE)
		Move(target.loc) //go beneath people

/obj/item/explosive/grenade/bednade/prime()
	if(ishuman(loc))
		var/mob/living/carbon/human/holder = loc
		var/in_hand = FALSE
		if(holder.l_hand == src)
			in_hand = TRUE
		else if(holder.r_hand == src)
			in_hand = TRUE
		if(in_hand)
			holder.dropItemToGround(src, TRUE)
			loc = holder.loc
	var/obj/structure/bed/bedroll/sec/quik_clap/deployed_bed = new /obj/structure/bed/bedroll/sec/quik_clap(loc)
	for(var/mob/living/victim in loc)
		if(!ishuman(victim))
			continue
		victim.ParalyzeNoChain(4 SECONDS)
		victim.adjustStaminaLoss(300) //ur caught, fucked up
		deployed_bed.user_buckle_mob(victim, victim, TRUE, TRUE)
	update_icon()
	qdel(src)
	sleep(2)
	playsound(deployed_bed.loc, 'sound/machines/ping.ogg', 25, 1)