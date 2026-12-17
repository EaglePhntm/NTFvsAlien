/*
 * Fix: 40-odd "couldn't find shuttle with id: " warnings at startup, and a wasted shuttle search on
 * every docking check.
 *
 * /obj/docking_port/mobile/proc/canDock() checks whether another shuttle has reserved the dock
 * (`S.reservedId`). It runs that check whenever the reservation isn't this shuttle's own, including
 * when nobody has reserved the dock at all. It then calls SSshuttle.getShuttle(null), which loops over
 * every shuttle and logs a WARNING because no shuttle has a null id.
 *
 * An unreserved dock gives the same result either way (the dock is free), so this skips the lookup by
 * treating the dock as reserved by this shuttle for the duration of the check. Nothing else changes:
 * the reservation is put back to null afterwards, as the original would have left it.
 */
/obj/docking_port/mobile/canDock(obj/docking_port/stationary/S)
	if(!istype(S) || S.reservedId || !id)
		return ..()
	S.reservedId = id
	. = ..()
	if(!QDELETED(S) && S.reservedId == id)
		S.reservedId = null
