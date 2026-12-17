/*
 * Fix: a mech with an armor module (armor booster, greyscale booster, ...) leaked itself and the
 * module when it was deleted.
 *
 * /obj/Destroy() sets the mech's soft_armor to null, and only after that does
 * /atom/movable/Destroy() delete the mech's contents. The armor module's Destroy() then detaches it
 * from the mech, and /obj/item/mecha_parts/mecha_equipment/armor/detach() runtimes on
 * `chassis.soft_armor.modifyRating()` ("Cannot execute null.modifyRating()") before the base detach()
 * can clear the slot. The module's `chassis` and the mech's `equip_by_category` keep pointing at each
 * other, so neither can be garbage collected and both are hard deleted (a full reference scan, which
 * stalls the server). Seen with the Seraph and the Dark Gygax.
 *
 * If the mech has no armor datum left, this lends it a blank one for the duration of the detach so
 * the module comes off cleanly, then puts the null back.
 */
/obj/item/mecha_parts/mecha_equipment/armor/detach(atom/moveto)
	var/obj/vehicle/sealed/mecha/mech = chassis
	if(!mech || mech.soft_armor)
		return ..()
	mech.soft_armor = getArmor()
	. = ..()
	mech.soft_armor = null

#if defined(UNIT_TESTS)
/// Deleting a mech with armor modules detaches them cleanly, so neither keeps the other alive.
/datum/unit_test/mecha_armor_delete_leak

/datum/unit_test/mecha_armor_delete_leak/Run()
	var/obj/vehicle/sealed/mecha/combat/gygax/dark/mech = new(run_loc_floor_bottom_left)
	var/list/modules = LAZYCOPY(mech.equip_by_category[MECHA_ARMOR])
	if(!(length(modules)))
		return Fail("The Dark Gygax spawned without armor modules")
	qdel(mech)
	for(var/obj/item/mecha_parts/mecha_equipment/armor/module AS in modules)
		if(!(QDELETED(module)))
			return Fail("[module.type] wasn't deleted with its mech")
		if(!isnull(module.chassis))
			return Fail("[module.type] still points at its deleted mech")
	if(!(!length(mech.equip_by_category[MECHA_ARMOR])))
		return Fail("The deleted mech still lists its armor modules")
#endif
