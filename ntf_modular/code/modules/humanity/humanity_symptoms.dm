/// Rolls for a visible symptom. Called once per processing tick.
/datum/humanity/proc/handle_symptoms()
	if(QDELETED(owner) || owner.stat != CONSCIOUS)
		return
	switch(state)
		if(HUMANITY_STATE_FRAYED)
			if(prob(HUMANITY_SYMPTOM_CHANCE_FRAYED))
				show_symptom()
		if(HUMANITY_STATE_COLD, HUMANITY_STATE_PSYCHO)
			if(prob(HUMANITY_SYMPTOM_CHANCE_COLD))
				show_symptom()

/// One small involuntary tell that something is wrong.
/datum/humanity/proc/show_symptom()
	switch(rand(1, 3))
		if(1)
			owner.visible_message(span_warning("[owner]'s hand twitches."), span_warning("Your hand twitches without asking you."))
		if(2)
			owner.visible_message(span_warning("[owner] stares at nothing in particular."), span_warning("You lose a moment to nothing at all."))
		else
			var/list/nearby = list()
			for(var/obj/item/thing in view(3, owner))
				nearby += thing
			if(!length(nearby))
				owner.visible_message(span_warning("[owner] turns something over in their hands that isn't there."), span_warning("Your hands work at nothing."))
				return
			var/obj/item/subject = pick(nearby)
			owner.visible_message(span_warning("[owner] examines [subject] far longer than it deserves."), span_warning("You find yourself studying [subject]."))
