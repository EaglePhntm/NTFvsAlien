/datum/emergency_call/clf
	name = "CLF Cell"
	base_probability = 15
	alignement_factor = 0

/datum/emergency_call/clf/print_backstory(mob/living/carbon/human/H)
	to_chat(H, "<B>You grew up on [pick("a mining outpost", "a farm in the jungle", "a freight station", "an icy colony")], in a family that never had enough.</B>")
	to_chat(H, "<B>You joined the Colonial Liberation Force after [pick("the company abandoned your home to die", "the SOM burned your colony to the ground", "the cultists took your loved ones", "the militia beat your brother half to death", "they closed the mine with people still in it to kill the aliens")].</B>")
	to_chat(H, "<B>You heard a distress signal, take back what was yours and make them pay.</B>")

/datum/emergency_call/clf/create_member(datum/mind/M)
	. = ..()
	if(!.)
		return

	var/mob/original = M.current
	var/mob/living/carbon/human/H = .
	M.transfer_to(H, TRUE)
	H.fully_replace_character_name(M.name, H.real_name)
	if(original)
		qdel(original)
	print_backstory(H)

	var/job_type = /datum/job/clf/standard
	if(!leader)
		leader = H
		job_type = /datum/job/clf/leader
	else if(medics < max_medics)
		medics++
		job_type = /datum/job/clf/medic
	var/datum/job/job = SSjob.GetJobType(job_type)
	H.apply_assigned_role_to_spawn(job)
	to_chat(H, span_notice("You are the [job.title]. Your private radio channel is [RADIO_TOKEN_CLF]."))
