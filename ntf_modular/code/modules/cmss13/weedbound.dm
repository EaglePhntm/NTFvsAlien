/**
 * Weedbound walls and doors: what construct nodes grow into. They collapse when the weeds under them go.
 * Ported from CM-SS13, code/modules/mob/living/carbon/xenomorph/strains/castes/hivelord/designer.dm (AGPL v3).
 */
/turf/closed/wall/resin/weedbound
	name = "weedbound resin wall"
	desc = "An oddly solidified resin wall with a layered pattern that reminds you of flower buds."
	icon = 'ntf_modular/icons/cmss13/joined_weedboundresin.dmi'
	icon_state = "weedboundresin-0"
	base_icon_state = "weedboundresin"
	walltype = "weedboundresin"
	/// What is left behind when it collapses
	var/nutriplasm_type = /obj/alien/resin/sticky/weak_nutriplasm

/turf/closed/wall/resin/weedbound/Initialize(mapload, _hivenumber)
	. = ..()
	RegisterSignal(src, COMSIG_TURF_WEED_REMOVED, PROC_REF(on_weed_expire))

// Whatever replaces this turf would keep listening otherwise
/turf/closed/wall/resin/weedbound/Destroy(force)
	UnregisterSignal(src, COMSIG_TURF_WEED_REMOVED)
	return ..()

/turf/closed/wall/resin/weedbound/thicken()
	return FALSE

/turf/closed/wall/resin/weedbound/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("We sense that it will collapse if the weeds it is merged with disappear.")
	else
		. += span_notice("On closer examination, it appears to have merged with the resin below to hold itself together.")

/turf/closed/wall/resin/weedbound/proc/on_weed_expire()
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(check_weed_replacement)), 1)

/// Weeds may just have been swapped for another kind, so look before collapsing
/turf/closed/wall/resin/weedbound/proc/check_weed_replacement()
	var/obj/alien/weeds/new_weed = locate() in src
	if(new_weed?.hivenumber == hivenumber)
		return
	visible_message(span_alert("[src] collapses into a puddle of sticky slime."))
	playsound(src, SFX_ALIEN_RESIN_BREAK, 25)
	var/puddle_type = nutriplasm_type // This turf stops being us once it's scraped away.
	new puddle_type(ScrapeAway() || src)

/turf/closed/wall/resin/weedbound/thick
	name = "thick weedbound resin wall"
	desc = "An oddly solidified thick resin wall with a layered pattern that reminds you of flower buds."
	icon = 'ntf_modular/icons/cmss13/joined_thickweedboundresin.dmi'
	icon_state = "thickweedboundresin-0"
	base_icon_state = "thickweedboundresin"
	walltype = "thickweedboundresin"
	max_integrity = 300
	nutriplasm_type = /obj/alien/resin/sticky/strong_nutriplasm

/obj/structure/mineral_door/resin/weedbound
	name = "weedbound resin door"
	desc = "A weird resin door that solidified strangely, forming a petal-like pattern."
	icon = 'ntf_modular/icons/cmss13/joined_door_weedbound.dmi'
	var/nutriplasm_type = /obj/alien/resin/sticky/weak_nutriplasm

/obj/structure/mineral_door/resin/weedbound/Initialize(mapload, _hivenumber)
	. = ..()
	RegisterSignal(loc, COMSIG_TURF_WEED_REMOVED, PROC_REF(on_weed_expire))

/obj/structure/mineral_door/resin/weedbound/proc/on_weed_expire()
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(check_weed_replacement)), 1)

/obj/structure/mineral_door/resin/weedbound/proc/check_weed_replacement()
	var/obj/alien/weeds/new_weed = locate() in loc
	if(new_weed?.hivenumber == hivenumber)
		return
	visible_message(span_alert("[src] collapses into a puddle of sticky slime."))
	playsound(src, SFX_ALIEN_RESIN_BREAK, 25)
	new nutriplasm_type(loc)
	qdel(src)

/obj/structure/mineral_door/resin/weedbound/thick
	name = "thick weedbound resin door"
	desc = "A weird thick resin door that solidified strangely, forming a petal-like pattern."
	icon = 'ntf_modular/icons/cmss13/joined_door_weedbound_thick.dmi'
	max_integrity = 160
	nutriplasm_type = /obj/alien/resin/sticky/strong_nutriplasm

/obj/alien/resin/sticky/weak_nutriplasm
	name = "thin sticky nutriplasm"
	desc = "A thin layer of disgusting sticky slime."
	icon = 'ntf_modular/icons/cmss13/effects.dmi'
	icon_state = "weak_nutriplasm"
	slow_amt = 5
	refundable = FALSE

/obj/alien/resin/sticky/strong_nutriplasm
	name = "sticky nutriplasm"
	desc = "A thick layer of disgusting sticky slime."
	icon = 'ntf_modular/icons/cmss13/effects.dmi'
	icon_state = "strong_nutriplasm"
	slow_amt = 10
	refundable = FALSE
