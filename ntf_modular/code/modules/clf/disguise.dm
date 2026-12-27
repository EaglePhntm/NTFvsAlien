// Somebody who wears a disguisable ID counts as a member of another faction, for people, guns and machines alike.
// The rules of a round go by the faction they really work for.

/// The faction this mob really works for, whatever its ID says.
/mob/proc/get_true_faction()
	return faction

/mob/living/carbon/human/get_true_faction()
	var/obj/item/card/id/disguisable/disguise = wear_id
	if(istype(disguise) && disguise.stored_faction)
		return disguise.stored_faction
	return faction

/// Ends the disguise until they put the ID on again. For when they really change sides.
/mob/living/carbon/human/proc/drop_disguise()
	faction = get_true_faction()
	var/obj/item/card/id/disguisable/disguise = wear_id
	if(istype(disguise))
		disguise.stored_faction = null

/// The faction whose money they spend. At their own faction's supply console the disguise doesn't matter.
/mob/proc/get_buying_faction()
	var/true_faction = get_true_faction()
	if(true_faction == faction)
		return faction
	for(var/obj/machinery/computer/supplycomp/console in range(1, src))
		if(console.faction == true_faction)
			return true_faction
	return faction

/// Holds as much as a backpack.
/obj/item/storage/backpack/satchel/clf
	desc = "A worn satchel. The lining has been cut out to make room for more."
	storage_type = /datum/storage/backpack/no_delay
