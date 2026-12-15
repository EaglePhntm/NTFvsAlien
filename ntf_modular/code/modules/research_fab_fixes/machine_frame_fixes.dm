/*
 * Machine frames refuse circuit boards that can't build a machine.
 *
 * The leftover R&D boards (protolathe, R&D server) have no build path, and others (circuit
 * imprinter, exosuit fabricator, destructive analyzer) build decorative props. Finishing a frame
 * with one threw a runtime error. With the prop boards the frame also survived the error, so the
 * same frame could spawn props over and over.
 */

// Same values as CONSTRUCTION_STATE_* in constructable_frame.dm, which undefines them.
#define FRAME_STATE_WIRED 1
#define FRAME_STATE_BOARD_IN 2

/obj/machinery/constructable_frame/attackby(obj/item/P, mob/user, params)
	if(state == FRAME_STATE_WIRED && istype(P, /obj/item/circuitboard/machine))
		var/obj/item/circuitboard/machine/board = P
		if(!ispath(board.build_path, /obj/machinery))
			to_chat(user, span_warning("[board] is an old design that nothing here can be built from."))
			return TRUE
	if(state == FRAME_STATE_BOARD_IN && isscrewdriver(P) && mcircuit && !ispath(mcircuit.build_path, /obj/machinery))
		to_chat(user, span_warning("[mcircuit] is an old design that nothing here can be built from. Pry it out with a crowbar."))
		return TRUE
	return ..()

#undef FRAME_STATE_WIRED
#undef FRAME_STATE_BOARD_IN
