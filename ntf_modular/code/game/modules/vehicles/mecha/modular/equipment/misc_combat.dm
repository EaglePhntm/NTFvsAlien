
// Gravity gun shouldn't actually exist in game
/obj/item/mecha_parts/mecha_equipment/gravity_catapult
	name = "exosuit gravitational catapult"
	desc = "A hand-mounted gravitational catapult. Locks onto a single object and flings it, or shoves everything around a spot away at once."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_wholegen"
	mech_overlay_state = "mech_clamp"
	range = MECHA_MELEE | MECHA_RANGED
	equip_cooldown = 3 SECONDS
	energy_drain = 150
	required_software = MECH_SOFTWARE_UTILITY
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	/// MECH_CATAPULT_SINGLE or MECH_CATAPULT_AREA.
	var/mode = MECH_CATAPULT_SINGLE
	/// What it's locked onto, in single-target mode.
	var/atom/movable/locked

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/detach(atom/moveto)
	set_locked(null)
	return ..()

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/Destroy()
	set_locked(null)
	return ..()

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/proc/set_locked(atom/movable/new_locked)
	if(locked)
		UnregisterSignal(locked, COMSIG_QDELETING)
	locked = new_locked
	if(locked)
		RegisterSignal(locked, COMSIG_QDELETING, PROC_REF(on_locked_deleted))
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.update_hud()

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/proc/on_locked_deleted(datum/source)
	SIGNAL_HANDLER
	set_locked(null)

/// TRUE if the catapult can move `thing`: loose, on the floor, and not the exosuit itself or anyone in it.
/obj/item/mecha_parts/mecha_equipment/gravity_catapult/proc/can_throw(atom/movable/thing)
	if(!istype(thing) || thing.anchored || thing == chassis || !isturf(thing.loc) || thing.move_resist >= INFINITY)
		return FALSE
	if(iseffect(thing) || istype(thing, /atom/movable/projectile))
		return FALSE
	return TRUE

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	switch(mode)
		if(MECH_CATAPULT_SINGLE)
			if(!locked)
				var/atom/movable/thing = target
				if(!can_throw(thing))
					to_chat(source, "[icon2html(chassis, source)][span_warning("Unable to lock onto [target].")]")
					return FALSE
				set_locked(thing)
				to_chat(source, "[icon2html(chassis, source)][span_notice("Locked onto [thing].")]")
				playsound(chassis, 'sound/effects/empulse.ogg', 30, TRUE)
				return TRUE
			if(target == locked || !(locked in view(7, chassis)) || !can_throw(locked))
				to_chat(source, "[icon2html(chassis, source)][span_notice("Lock on [locked] released.")]")
				set_locked(null)
				return TRUE
			var/atom/movable/thrown = locked
			set_locked(null)
			chassis.visible_message(span_danger("[chassis] flings [thrown] with its gravitational catapult!"))
			playsound(chassis, 'sound/weapons/emitter2.ogg', 50, TRUE)
			thrown.throw_at(target, 14, 1.5, source)
			log_combat(source, thrown, "threw", src, "at [AREACOORD(target)]")
			return ..()
		if(MECH_CATAPULT_AREA)
			var/turf/centre = get_turf(target)
			if(!centre)
				return FALSE
			chassis.visible_message(span_danger("[chassis] sends out a gravitational shockwave!"))
			playsound(centre, 'sound/effects/bamf.ogg', 50, TRUE)
			for(var/atom/movable/thing in range(3, centre))
				if(!can_throw(thing))
					continue
				var/push_dir = get_dir(centre, thing) || pick(GLOB.alldirs)
				var/push_range = 5 - get_dist(thing, centre)
				// Walk the landing spot out a tile at a time, stopping short of walls, space and the
				// edge of the map (NTF won't throw at those).
				var/turf/landing = get_turf(thing)
				for(var/i in 1 to push_range)
					var/turf/next = get_step(landing, push_dir)
					if(!next || next.density || isspaceturf(next))
						break
					landing = next
				if(landing != thing.loc)
					thing.throw_at(landing, push_range, 2, source)
			log_combat(source, centre, "used an area throw on", src)
			// Throwing everything costs a bit more.
			chassis.use_power(energy_drain)
			return ..()

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/get_hud_control_label()
	return "mode"

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/hud_toggle(mob/user)
	mode = mode == MECH_CATAPULT_SINGLE ? MECH_CATAPULT_AREA : MECH_CATAPULT_SINGLE
	set_locked(null)
	if(user)
		chassis?.balloon_alert(user, "[mode == MECH_CATAPULT_SINGLE ? "single" : "area"] mode")

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/get_hud_state_text()
	if(mode == MECH_CATAPULT_AREA)
		return "AREA"
	return locked ? "LOCKED" : "SINGLE"

/obj/item/mecha_parts/mecha_equipment/gravity_catapult/get_hud_status_value()
	return null

/**
 * # Mech machete
 *
 * A slab of sharpened steel for a hand. Click someone or something next to the exosuit to hack at
 * it; a blow knocks anyone smaller than the exosuit back a step. Its hardpoint button winds up a
 * spinning sweep that hits everyone around the exosuit.
 */
/obj/item/mecha_parts/mecha_equipment/mech_machete
	name = "exosuit machete"
	desc = "That thing was too big to be called a machete. Too big, too thick, too heavy, and too rough, it was more like a large hunk of iron."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_blade"
	mech_overlay_state = "mech_blade"
	range = MECHA_MELEE
	equip_cooldown = 1 SECONDS
	energy_drain = 10
	harmful = TRUE
	required_software = MECH_SOFTWARE_UTILITY
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	/// Damage of each blow.
	var/blade_force = 50
	/// Armour penetration of each blow on people.
	var/blade_penetration = 35
	/// Winding up a sweep.
	var/sweeping = FALSE

/obj/item/mecha_parts/mecha_equipment/mech_machete/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mech_machete/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target) || !chassis.Adjacent(target) || target == chassis)
		return FALSE
	hack(target, source)
	return ..()

/// One blow at `target`, with the exosuit's weight behind it.
/obj/item/mecha_parts/mecha_equipment/mech_machete/proc/hack(atom/target, mob/user)
	playsound(chassis, 'sound/mecha/mechmove03.ogg', 35, TRUE)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!istype(mech))
		return
	// A sharp, heavy blow: through armour, and it bowls over anyone short of a big xeno.
	mech.land_blow(target, user, blade_force, blade_penetration, TRUE, MOB_SIZE_XENO, 'sound/weapons/bladeslice.ogg', "hacks at")

/obj/item/mecha_parts/mecha_equipment/mech_machete/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_machete/get_hud_control_label()
	return "sweep"

/// The sweep: winds up, then hits everyone around the exosuit as it spins.
/obj/item/mecha_parts/mecha_equipment/mech_machete/hud_toggle(mob/user)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!istype(mech) || sweeping || !user)
		return
	if(TIMER_COOLDOWN_RUNNING(mech, COOLDOWN_MECHA_EQUIPMENT(cooldown_key)) || !mech.has_charge(energy_drain * 3))
		return
	sweeping = TRUE
	mech.visible_message(span_danger("[mech] swings [src] back, winding up a sweeping blow!"), blind_message = span_hear("You hear the loud hissing of hydraulics!"))
	playsound(mech, 'sound/mecha/mechmove03.ogg', 35, TRUE)
	var/ready = do_after(user, 1.2 SECONDS, NONE, mech, BUSY_ICON_DANGER)
	sweeping = FALSE
	if(!ready || QDELETED(mech) || chassis != mech || !(user in mech.occupants) || mech.power != MECH_POWER_ON || mech.flipped)
		return
	mech.use_power(energy_drain * 3)
	TIMER_COOLDOWN_START(mech, COOLDOWN_MECHA_EQUIPMENT(cooldown_key), 3 SECONDS)
	for(var/mob/living/victim in orange(1, mech))
		if(victim.stat == DEAD)
			continue
		hack(victim, user)
	mech.SpinAnimation(3, 1)
	playsound(mech, 'sound/mecha/mechturn.ogg', 40, TRUE)

/obj/item/mecha_parts/mecha_equipment/mech_machete/get_hud_status_value()
	return null

/obj/item/mecha_parts/mecha_equipment/stun_baton
	name = "\improper \"Compliance\" exosuit stun baton"
	desc = "An exosuit-mounted stun baton. Double the zap for three times the size."
	icon = 'ntf_modular/icons/mecha/modular/eris_equipment.dmi'
	icon_state = "mech_baton_off"
	mech_overlay_icon = 'ntf_modular/icons/mecha/modular/eris_weapon_overlays.dmi'
	mech_overlay_state = "mech_baton_off"
	equipment_slot = MECHA_WEAPON
	required_software = MECH_SOFTWARE_WEAPONS
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	range = MECHA_MELEE
	harmful = TRUE
	equip_cooldown = 2.5 SECONDS
	energy_drain = POWER_USAGE_HIGH
	takes_paint = FALSE
	/// Switched on.
	var/baton_active = FALSE
	/// Stamina damage per zap: twice a security baton's.
	var/zap_stamina_damage = 80
	/// How long a zap knocks someone down.
	var/knockdown_time = 6 SECONDS
	/// The same for a xenomorph that's out of plasma. They only stay down for a fifth of it: 3 seconds.
	var/xeno_knockdown_time = 15 SECONDS
	/// Share of a xenomorph's plasma a zap drains. It's only knocked down once it hasn't got that much left.
	var/xeno_plasma_drain = 0.35
	/// Slowdown per zap on a xenomorph. Doesn't add up.
	var/xeno_slowdown = 1

/obj/item/mecha_parts/mecha_equipment/stun_baton/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE // Needs a modular exosuit's hand hardpoints.

/obj/item/mecha_parts/mecha_equipment/stun_baton/detach(atom/moveto)
	set_active(FALSE)
	return ..()

/// Switches the baton. Switching on needs power. Returns TRUE if it changed.
/obj/item/mecha_parts/mecha_equipment/stun_baton/proc/set_active(new_active, mob/user)
	if(baton_active == new_active)
		return FALSE
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(new_active && (!istype(mech) || mech.power != MECH_POWER_ON || !mech.get_charge()))
		if(user && mech)
			mech.balloon_alert(user, "no power!")
		return FALSE
	baton_active = new_active
	icon_state = baton_active ? "mech_baton" : "mech_baton_off"
	mech_overlay_state = icon_state
	if(mech)
		playsound(mech, baton_active ? 'sound/weapons/wristblades_on.ogg' : 'sound/machines/click.ogg', 40, TRUE)
		if(user)
			mech.balloon_alert(user, "baton [baton_active ? "on" : "off"]")
		mech.update_appearance()
		mech.update_hud()
	return TRUE

// Right-click its hardpoint button to switch it by hand. A left click arms or safes the hand like
// any weapon, which also switches the baton on or off (see on_hand_armed()).
/obj/item/mecha_parts/mecha_equipment/stun_baton/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/stun_baton/hud_toggle(mob/user)
	set_active(!baton_active, user)

/obj/item/mecha_parts/mecha_equipment/stun_baton/on_hand_armed(armed, mob/user)
	set_active(armed, user)

/obj/item/mecha_parts/mecha_equipment/stun_baton/get_hud_state_text()
	return baton_active ? "ON" : "OFF"

/obj/item/mecha_parts/mecha_equipment/stun_baton/get_hud_status_value()
	return null

/obj/item/mecha_parts/mecha_equipment/stun_baton/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!baton_active)
		chassis.balloon_alert(source, "baton is off!")
		return FALSE
	// Clicking the floor under someone still gets them.
	if(isturf(target))
		target = locate(/mob/living) in target
	if(!isliving(target) || !chassis.Adjacent(target))
		return FALSE
	var/mob/living/victim = target
	. = ..()
	chassis.do_attack_animation(victim)
	zap(victim, source)

/// Zaps `victim`: like a security baton's stun, twice as hard.
/obj/item/mecha_parts/mecha_equipment/stun_baton/proc/zap(mob/living/victim, mob/living/user)
	playsound(chassis, 'sound/weapons/egloves.ogg', 60, TRUE)
	chassis.visible_message(span_danger("[chassis] jams [src] into [victim]!"), blind_message = span_hear("You hear a loud electrical crack."))
	if(isxeno(victim))
		zap_xeno(victim)
	else if(!HAS_TRAIT(victim, TRAIT_BATONIMMUNE))
		victim.apply_effects(stutter = 10, eye_blur = 5, stamloss = zap_stamina_damage)
		victim.ParalyzeNoChain(knockdown_time)
		victim.Confused(10 SECONDS)
	if(user)
		log_combat(user, victim, "stunned", src, "(exosuit [chassis])")

/// Batons don't stun xenomorphs, but this one is strong enough to slow them and burn off their plasma. One
/// that can't cover the drain goes down. Castes whose plasma can't be drained are only slowed.
/obj/item/mecha_parts/mecha_equipment/stun_baton/proc/zap_xeno(mob/living/carbon/xenomorph/victim)
	victim.slowdown(xeno_slowdown)
	var/drain = xeno_plasma_drain * victim.xeno_caste.plasma_max * victim.xeno_caste.plasma_regen_limit
	if(!drain || (victim.xeno_caste.caste_flags & CASTE_PLASMADRAIN_IMMUNE))
		return
	var/drained_dry = victim.plasma_stored <= 0 || victim.plasma_stored < drain
	victim.use_plasma(drain)
	if(!drained_dry)
		to_chat(victim, span_xenowarning("The shock burns away some of our plasma!"))
		return
	to_chat(victim, span_xenodanger("We have no plasma left to resist the shock!"))
	victim.ParalyzeNoChain(xeno_knockdown_time)

#define MECH_CROSSBOW_MAX_BOLTS 7
#define MECH_CROSSBOW_PER_BOLT 5
/// Bolt stats for sheets that aren't in the material list.
#define MECH_CROSSBOW_SOFT_DAMAGE 8

/// Sheet or rod type -> list(bolt name, units per bolt, damage, armour penetration).
/// Subtypes count as their parent unless listed themselves.
GLOBAL_LIST_INIT(modular_mech_bolt_materials, list(
	/obj/item/stack/rods = list("metal rod", 2, 30, 10),
	/obj/item/stack/sheet/metal = list("metal", MECH_CROSSBOW_PER_BOLT, 30, 10),
	/obj/item/stack/sheet/mineral/iron = list("iron", MECH_CROSSBOW_PER_BOLT, 30, 10),
	/obj/item/stack/sheet/plasteel = list("plasteel", MECH_CROSSBOW_PER_BOLT, 40, 45),
	/obj/item/stack/sheet/glass = list("glass", MECH_CROSSBOW_PER_BOLT, 20, 0),
	/obj/item/stack/sheet/glass/reinforced = list("reinforced glass", MECH_CROSSBOW_PER_BOLT, 25, 10),
	/obj/item/stack/sheet/wood = list("wooden", MECH_CROSSBOW_PER_BOLT, 15, 0),
	/obj/item/stack/sheet/mineral/sandstone = list("sandstone", MECH_CROSSBOW_PER_BOLT, 18, 0),
	/obj/item/stack/sheet/mineral/plastic = list("plastic", MECH_CROSSBOW_PER_BOLT, 12, 0),
	/obj/item/stack/sheet/mineral/silver = list("silver", MECH_CROSSBOW_PER_BOLT, 30, 5),
	/obj/item/stack/sheet/mineral/gold = list("gold", MECH_CROSSBOW_PER_BOLT, 32, 0),
	/obj/item/stack/sheet/mineral/uranium = list("uranium", MECH_CROSSBOW_PER_BOLT, 45, 25),
	/obj/item/stack/sheet/mineral/platinum = list("platinum", MECH_CROSSBOW_PER_BOLT, 38, 15),
	/obj/item/stack/sheet/mineral/osmium = list("osmium", MECH_CROSSBOW_PER_BOLT, 45, 35),
	/obj/item/stack/sheet/mineral/diamond = list("diamond", MECH_CROSSBOW_PER_BOLT, 35, 60),
	/obj/item/stack/sheet/mineral/phoron = list("phoron", MECH_CROSSBOW_PER_BOLT, 20, 0),
))

/**
 * What `stack` makes as bolts: list(name, units per bolt, damage, armour penetration), or null if
 * it can't be made into bolts. Any sheet (or rods) will do.
 */
/proc/get_modular_mech_bolt_material(obj/item/stack/stack)
	if(!istype(stack, /obj/item/stack/rods) && !istype(stack, /obj/item/stack/sheet))
		return null
	var/best_type
	for(var/material_type in GLOB.modular_mech_bolt_materials)
		if(istype(stack, material_type) && (!best_type || ispath(material_type, best_type)))
			best_type = material_type
	if(best_type)
		return GLOB.modular_mech_bolt_materials[best_type]
	return list(stack.singular_name || stack.name, MECH_CROSSBOW_PER_BOLT, MECH_CROSSBOW_SOFT_DAMAGE, 0)

/// A crossbow bolt. The crossbow sets its damage and armour penetration from the bolt it fires.
/datum/ammo/bullet/exosuit_bolt
	name = "exosuit bolt"
	icon_state = "cbbolt"
	hud_state = "shell_heavy"
	hud_state_empty = "shell_empty"
	damage = 30
	penetration = 10
	shell_speed = 2
	max_range = 20
	accuracy = 10
	sundering = 1
	shrapnel_chance = 0

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow
	name = "exosuit crossbow"
	desc = "A heavy, hand-mounted crossbow that fires bolts made from whatever it's fed. Stronger, harder materials hit harder and punch through more armour. Load it with sheets or rods."
	icon = 'ntf_modular/icons/mecha/modular/eris_equipment.dmi'
	icon_state = "mech_crossbow"
	mech_overlay_icon = 'ntf_modular/icons/mecha/modular/eris_weapon_overlays.dmi'
	mech_overlay_state = "mech_crossbow"
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	takes_paint = FALSE
	fire_sound = 'sound/weapons/stringsmash.ogg'
	ammotype = /datum/ammo/bullet/exosuit_bolt
	projectile_delay = 1 SECONDS
	energy_drain = POWER_USAGE_MED
	projectiles = 0
	projectiles_cache = 0
	projectiles_cache_max = 0
	disabledreload = TRUE
	smoke_effect = FALSE
	/// Loaded bolts, last loaded first out. Each is list(name, damage, armour penetration).
	var/list/bolts = list()

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/examine(mob/user)
	. = ..()
	. += span_notice("Loaded: [length(bolts)]/[MECH_CROSSBOW_MAX_BOLTS] bolts[length(bolts) ? " ([get_bolt_summary()])" : ""].")
	. += span_notice("It takes [MECH_CROSSBOW_PER_BOLT] sheets of almost anything (or 2 rods) per bolt.")

/// "3 plasteel, 2 metal" for the loaded bolts.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/proc/get_bolt_summary()
	var/list/counts = list()
	for(var/list/bolt as anything in bolts)
		counts[bolt[1]]++
	var/list/parts = list()
	for(var/bolt_name in counts)
		parts += "[counts[bolt_name]] [bolt_name]"
	return english_list(parts)

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/attackby(obj/item/weapon, mob/user, params)
	if(istype(weapon, /obj/item/stack) && load_bolts(weapon, user))
		return TRUE
	return ..()

/**
 * Makes as many bolts from `stack` as fit and the stack allows. Returns TRUE if `stack` is bolt
 * material at all (handled, even if nothing was loaded).
 */
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/proc/load_bolts(obj/item/stack/stack, mob/user)
	var/list/material = get_modular_mech_bolt_material(stack)
	if(!material)
		return FALSE
	var/room = MECH_CROSSBOW_MAX_BOLTS - length(bolts)
	if(room <= 0)
		to_chat(user, span_warning("[src] is full."))
		return TRUE
	var/per_bolt = material[2]
	var/made = min(room, round(stack.get_amount() / per_bolt))
	if(!made)
		to_chat(user, span_warning("You need at least [per_bolt] [stack.singular_name || stack.name]s to make a bolt."))
		return TRUE
	if(!stack.use(made * per_bolt))
		return TRUE
	for(var/i in 1 to made)
		bolts += list(list(material[1], material[3], material[4]))
	update_bolt_count()
	playsound(src, 'sound/weapons/guns/interact/martini_cocked.ogg', 40, TRUE)
	to_chat(user, span_notice("You load [made] [material[1]] bolt\s into [src]. ([length(bolts)]/[MECH_CROSSBOW_MAX_BOLTS])"))
	return TRUE

/// Keeps the loaded-round count (and the pilots' ammo HUD) in step with the bolts.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/proc/update_bolt_count()
	projectiles = length(bolts)
	if(!chassis)
		return
	for(var/mob/occupant as anything in chassis.occupants)
		occupant.hud_used?.update_ammo_hud(src, hud_icons, projectiles)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.update_hud()

// The bolt's own stats go on the projectile.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/apply_weapon_modifiers(atom/movable/projectile/projectile_to_fire, mob/firer)
	. = ..()
	var/list/bolt = get_next_bolt()
	if(!bolt)
		return
	projectile_to_fire.name = "[bolt[1]] bolt"
	projectile_to_fire.damage = bolt[2]
	projectile_to_fire.penetration = bolt[3]

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/fire()
	projectiles = length(bolts)
	. = ..()
	if(. & AUTOFIRE_SUCCESS)
		bolts.len--
		update_bolt_count()

/// TRUE if there's room for another bolt.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/proc/has_room()
	return length(bolts) < MECH_CROSSBOW_MAX_BOLTS

/// The bolt about to be fired.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/proc/get_next_bolt()
	return length(bolts) ? bolts[length(bolts)] : null

// No ammo boxes: it's loaded by hand with material.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/rearm()
	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/needs_rearm()
	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/can_hud_toggle()
	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/get_hud_status_value()
	return length(bolts) / MECH_CROSSBOW_MAX_BOLTS

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/get_hud_state_text()
	return "[length(bolts)]/[MECH_CROSSBOW_MAX_BOLTS]"

/// Comes loaded with a full rack of metal bolts. Premades carry these.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/loaded

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/loaded/Initialize(mapload)
	. = ..()
	var/list/material = GLOB.modular_mech_bolt_materials[/obj/item/stack/sheet/metal]
	for(var/i in 1 to MECH_CROSSBOW_MAX_BOLTS)
		bolts += list(list(material[1], material[3], material[4]))
	projectiles = length(bolts)

#undef MECH_CROSSBOW_MAX_BOLTS
#undef MECH_CROSSBOW_PER_BOLT
#undef MECH_CROSSBOW_SOFT_DAMAGE
