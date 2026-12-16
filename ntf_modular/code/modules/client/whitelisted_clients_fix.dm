// Keeps GLOB.whitelisted_clients accurate. It's the server's player count: TGS's player count for the Discord bot,
// the world "status" and "ping" topics, and gameplay population scaling all use its length.
// It could only grow:
// - A client added twice (e.g. "Add Amia Bypass" on someone already whitelisted) was only removed once on logout.
// - A player who disconnected while /client/New was still running (it waits on database queries) was removed by
//   Destroy before New had added them, so New then added them after they'd gone, leaving a dead entry.
// So the count reported more players than there were, and climbed during the round.

/// Removes dead and duplicate entries from GLOB.whitelisted_clients, keeping each live client's reason.
/proc/prune_whitelisted_clients()
	var/list/cleaned = list()
	for(var/client/C in GLOB.whitelisted_clients)
		if(QDELETED(C) || !(C in GLOB.clients) || (C in cleaned))
			continue
		cleaned[C] = GLOB.whitelisted_clients[C]
	if(length(cleaned) == length(GLOB.whitelisted_clients))
		return
	// Change the list in place: other code may be holding a reference to it.
	GLOB.whitelisted_clients.Cut()
	for(var/client/C as anything in cleaned)
		GLOB.whitelisted_clients[C] = cleaned[C]

/client/New(TopicData)
	. = ..()
	// Done connecting, or disconnected partway (then src is null): drop anything stale either way.
	prune_whitelisted_clients()

/client/Destroy()
	. = ..()
	GLOB.whitelisted_clients -= src // Again, in case they were in it twice.
	prune_whitelisted_clients()
