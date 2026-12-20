// Restore the adult sex skill option to the generic skillbook. The base
// skillbook override still handles the normal skills, but its switch no longer
// knows about the adult skill. Call the base item interaction explicitly so this
// same-type override does not invoke the base skillbook handler twice.

/obj/item/generic_skillbook/attack_self(mob/user)
	. = call(src, /obj/item/proc/attack_self)(user)
	if(istype(user.mind.assigned_role, role))
		if(exclusive)
			if(user.mind.skillbookused)
				to_chat(user, span_warning("You've already used a skill book this operation."))
				return
		var/choice = tgui_input_list(user, description, title, skills)
		if(choice == null)
			to_chat(user, span_warning("You decide to use this later."))
			return
		else if(!(choice in skills))
			message_admins("MOB: "+user.name+", played by CKEY: "+user.client.ckey+" returned a result when using a skill book that their book shouldn't be capable of. Risk of input injection (potential hackerman).", null, TRUE)
			return
		switch(choice)
			if("unarmed")
				user.skills.unarmed += increase_amount
			if("melee_weapons")
				user.skills.melee_weapons += increase_amount
			if("combat")
				user.skills.combat += increase_amount
			if("pistols")
				user.skills.pistols += increase_amount
			if("shotguns")
				user.skills.shotguns += increase_amount
			if("rifles")
				user.skills.rifles += increase_amount
			if("smgs")
				user.skills.smgs += increase_amount
			if("heavy_weapons")
				user.skills.heavy_weapons += increase_amount
			if("smartgun")
				user.skills.smartgun += increase_amount
			if("engineer")
				user.skills.engineer += increase_amount
			if("construction")
				user.skills.construction += increase_amount
			if("leadership")
				user.skills.leadership += increase_amount
			if("medical")
				user.skills.medical += increase_amount
			if("surgery")
				user.skills.surgery += increase_amount
			if("pilot")
				user.skills.pilot += increase_amount
			if("police")
				user.skills.police += increase_amount
			if("powerloader")
				user.skills.powerloader += increase_amount
			if("large_vehicle")
				user.skills.large_vehicle += increase_amount
			if("mech")
				user.skills.mech += increase_amount
			if("stamina")
				user.skills.stamina += increase_amount
			if("sex")
				user.skills.sex += increase_amount
			if(null) /// Probably not needed but better safe than sorry.
				to_chat(user, span_warning("You decide to use this later."))
				return
		user.mind.skillbookused = TRUE
		if(del_done)
			qdel(src)
