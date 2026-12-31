// Work in the mine, besides digging.

#define MAX_LOST_CARGO 4
#define SEWER_PAY 60
#define CEILING_PAY 70
#define PLANKS_PER_PROP 4

/// Adds a repair and some lost cargo to the mine, if there's room for more. It's down to chance unless forced.
/datum/controller/subsystem/colony_jobs/proc/make_mine_work(force = FALSE)
	if(!mine_z)
		return
	if((force || prob(35)) && length(mine_faults) < MAX_MINE_FAULTS)
		if(prob(50))
			var/turf/sewer = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_wall_fault)), sewer_turfs)
			if(sewer)
				var/obj/structure/maintenance_fault/fault = make_wall_fault(sewer)
				var/datum/colony_job/listing = SScolony_jobs.open_jobs[fault]
				fault.pay = SEWER_PAY
				listing.pay = SEWER_PAY
		else
			var/turf/tunnel = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_mine_job)), tunnel_turfs)
			if(tunnel)
				new /obj/structure/maintenance_fault/weak_ceiling(tunnel)
	if((force || prob(20)) && length(lost_cargo) < MAX_LOST_CARGO)
		var/turf/tunnel = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_mine_job)), tunnel_turfs)
		if(tunnel)
			new /obj/structure/closet/crate/lost_cargo(tunnel)

/proc/can_have_mine_job(turf/candidate)
	return !(locate(/obj/structure) in candidate) && !(locate(/mob/living) in candidate)

/// A ceiling about to come down. Prop it up with planks before it falls on somebody.
/obj/structure/maintenance_fault/weak_ceiling
	name = "weak ceiling"
	desc = "The rock overhead is cracked. It needs propping up with wooden planks. Don't run under it."
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "weak_ceiling"
	layer = LOW_OBJ_LAYER
	fix_material = /obj/item/stack/sheet/wood
	material_needed = PLANKS_PER_PROP
	material_name = "wooden planks"
	pay = CEILING_PAY
	repair_name = "propping up a tunnel"

/obj/structure/maintenance_fault/weak_ceiling/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_entered))
	AddElement(/datum/element/connect_loc, connections)

/obj/structure/maintenance_fault/weak_ceiling/examine(mob/user)
	. = ..()
	. += span_notice("It would take [material_needed] planks.")

/obj/structure/maintenance_fault/weak_ceiling/proc/on_entered(datum/source, mob/living/carbon/human/arrived)
	SIGNAL_HANDLER
	if(!istype(arrived) || arrived.m_intent == MOVE_INTENT_WALK || arrived.buckled || prob(50))
		return
	INVOKE_ASYNC(src, PROC_REF(drop_rocks), arrived)

/obj/structure/maintenance_fault/weak_ceiling/proc/drop_rocks(mob/living/carbon/human/victim)
	playsound(src, pick('sound/effects/rocksfalling1.ogg', 'sound/effects/rocksfalling2.ogg'), 40, TRUE)
	victim.visible_message(span_danger("Rocks fall on [victim]!"), span_userdanger("Rocks fall on you!"))
	victim.apply_damage(15, BRUTE, BODY_ZONE_HEAD, MELEE)
	victim.Knockdown(2 SECONDS)

/obj/structure/maintenance_fault/weak_ceiling/on_fixed()
	new /obj/structure/mine_prop(loc)

/obj/structure/mine_prop
	name = "pit prop"
	desc = "Rough timber holding the ceiling up."
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "prop"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_MOB_LAYER
	max_integrity = 100

/// Cargo that went missing down here. It has to be dragged up a shaft and onto an export pad.
/obj/structure/closet/crate/lost_cargo
	name = "lost cargo crate"
	desc = "A sealed crate, covered in dust. It would still sell on an export pad."
	icon_state = "closed_supply"
	icon_opened = "open_supply"
	icon_closed = "closed_supply"
	/// What it sells for, before the requisitions multiplier.
	var/value

/obj/structure/closet/crate/lost_cargo/Initialize(mapload)
	. = ..()
	value = rand(40, 90)
	SScolony_jobs.lost_cargo += src
	post_colony_job(src, "Lost cargo", JOB_SALVAGE, "Drag the crate up a shaft and sell it on an export pad for a share of the price.")

/obj/structure/closet/crate/lost_cargo/Destroy()
	SScolony_jobs.lost_cargo -= src
	return ..()

/obj/structure/closet/crate/lost_cargo/can_open(mob/living/user)
	if(user)
		balloon_alert(user, "sealed shut")
	return FALSE

/obj/structure/closet/crate/lost_cargo/get_export_value()
	return list(value, 0)

#undef MAX_LOST_CARGO
#undef SEWER_PAY
#undef CEILING_PAY
#undef PLANKS_PER_PROP
