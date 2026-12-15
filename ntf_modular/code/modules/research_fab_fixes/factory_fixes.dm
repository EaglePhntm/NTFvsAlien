/*
 * Factory fixes.
 *
 * - An unboxer turns off when it's unbolted. It used to keep producing while being dragged around.
 * - A factory machine that's still holding a part doesn't take a second one. If a part arrived in
 *   the same tick the machine's cooldown ended, the part it was holding was lost inside it.
 */

/obj/machinery/unboxer/wrench_act(mob/living/user, obj/item/I)
	. = ..()
	if(!anchored && on)
		change_state()

/obj/machinery/factory/Bumped(atom/movable/bumper)
	if(held_item && isfactorypart(bumper))
		return
	return ..()
