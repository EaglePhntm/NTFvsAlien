// Adult xeno ability/gas integration restored from the original base implementation.

/obj/structure/xeno/trap/update_icon_state()
	. = ..()
	if(trap_type == TRAP_SMOKE_APHRO)
		icon_state = "trapaphrogas"

/obj/structure/xeno/trap/examine(mob/user)
	. = ..()
	if(!isxeno(user) || trap_type != TRAP_SMOKE_APHRO)
		return
	var/list/examine_lines = .
	// The base examine switch treats the adult trap type as unknown and appends
	// "It's empty." Replace that fallback with the actual adult gas description.
	if(length(examine_lines) && examine_lines[length(examine_lines)] == "It's empty.")
		examine_lines.len--
	. += "There's pressurized aphrotoxin inside."

/obj/structure/xeno/trap/trigger_trap(datum/source, atom/movable/AM, oldloc, oldlocs)
	SIGNAL_HANDLER
	if(!trap_type)
		return
	if(!shares_fake_z(src, AM)) // fake z levels
		return
	if(issamexenohive(AM))
		return
	playsound(src, SFX_ALIEN_RESIN_BREAK, 25, FALSE, MEDIUM_SOUND_RANGE)
	if(iscarbon(AM))
		var/mob/living/carbon/crosser = AM
		crosser.visible_message(span_warning("[crosser] trips on [src]!"), span_danger("You trip on [src]!"))
		crosser.ParalyzeNoChain(4 SECONDS / max(1, length(huggers))) // Don't want to divide by 0.
	switch(trap_type)
		if(TRAP_HUGGER)
			if(!AM)
				drop_huggers()
				return
			if(!iscarbon(AM))
				return
			var/mob/living/carbon/crosser = AM
			var/could_be_hugged = FALSE
			for(var/obj/item/clothing/mask/facehugger/hugger AS in huggers) // In case of: 4 larval huggers vs. (unfacehuggable) robot.
				if(crosser.can_be_facehugged(hugger))
					could_be_hugged = TRUE
					break
			if(!could_be_hugged)
				return
			drop_huggers()
		if(TRAP_SMOKE_NEURO, TRAP_SMOKE_APHRO, TRAP_SMOKE_ACID)
			smoke.start()
		if(TRAP_ACID_WEAK)
			for(var/turf/acided AS in RANGE_TURFS(1, src))
				xenomorph_spray(acided, 7 SECONDS, XENO_DEFAULT_ACID_PUDDLE_DAMAGE)
		if(TRAP_ACID_NORMAL)
			for(var/turf/acided AS in RANGE_TURFS(1, src))
				xenomorph_spray(acided, 10 SECONDS, XENO_DEFAULT_ACID_PUDDLE_DAMAGE)
		if(TRAP_ACID_STRONG)
			for(var/turf/acided AS in RANGE_TURFS(1, src))
				xenomorph_spray(acided, 12 SECONDS, XENO_DEFAULT_ACID_PUDDLE_DAMAGE)
	xeno_message("A [trap_type] trap at [AREACOORD_NO_Z(src)] has been triggered!", "xenoannounce", 5, hivenumber,  FALSE, get_turf(src), 'sound/voice/alien/talk2.ogg', FALSE, null, /atom/movable/screen/arrow/attack_order_arrow, COLOR_ORANGE, TRUE)
	set_trap_type(null)

/// Move all huggers out of the trap.

