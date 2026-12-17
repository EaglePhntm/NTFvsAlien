// Xenos leave a body when they die instead of bursting into gibs, so it can be dragged, recycled or
// raised by a Reaper. Gibbing on purpose (Recycle, a Queen eating a xeno, minions dying with their
// master, admin gibs) still works.

// *** The death roll *** //
// A xeno killed with a lot of overkill used to gib: 5% plus half the overkill, 25% for larvae, always
// for Boilers.
/mob/living/carbon/xenomorph
	gib_chance = 0

/mob/living/carbon/xenomorph/larva
	gib_chance = 0

/mob/living/carbon/xenomorph/boiler
	gib_chance = 0

/// Boilers still burst into a cloud of acid gas when they die, but leave the body behind.
/mob/living/carbon/xenomorph/boiler/on_death()
	visible_message(span_danger("[src] swells grotesquely and bursts in a cloud of corrosive gas!"))
	var/datum/effect_system/smoke_spread/xeno/smoke = new /datum/effect_system/smoke_spread/xeno/acid/opaque(src)
	smoke.set_up(2, get_turf(src))
	smoke.start()
	return ..()

// *** Devastating explosions *** //
/// A devastating explosion used to gib any xeno with less than 5 bomb armor, alive or dead. Now it
/// takes the full devastating blast instead, which usually still kills.
/mob/living/carbon/xenomorph/ex_act(severity)
	if(severity != EXPLODE_DEVASTATE || (status_flags & (INCORPOREAL|GODMODE)))
		return ..()
	var/bomb_armor_ratio = modify_by_armor(1, BOMB)
	if(bomb_armor_ratio <= XENO_EXPLOSION_GIB_THRESHOLD)
		return ..()
	var/ex_damage = rand(290, 310)
	adjust_stagger(4 * bomb_armor_ratio - 1)
	adjust_sunder(30 * bomb_armor_ratio)
	adjust_slowdown(5 * bomb_armor_ratio)
	apply_damages(ex_damage * 0.5, ex_damage * 0.5, blocked = BOMB, updating_health = TRUE)
