//Cult of Evolution
/datum/emergency_call/cult
	name = "Cult Cell"
	base_probability = 20
	alignement_factor = 0
	///number of available special weapon dudes
	var/max_specialists = 1


/datum/emergency_call/cult/print_backstory(mob/living/carbon/human/H)
	to_chat(H, "<B>You grew up [pick("on the NTC prison station","in the LV-624 jungle","on a desert planet","on an icy colony")] to a[pick(50;" poor", 15;" well-off", 35;"n average")] family.</B>")
	to_chat(H, "<B>You joined the Cult because [pick(20;"you harbor a strong hatred for the oppressive corpo dystopia.",5;"you are good at killing, and in times like these this is the place to be", 10;"your militia was absorbed into the Cult")] and you are considered a terrorist by the NTC.</B>")
	to_chat(H, "<B>Assault the NTC, and sabotage as much as you can. Ensure any survivors escape in your custody.</b>")


/datum/emergency_call/cult/create_member(datum/mind/M)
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

	if(!leader)
		leader = H
		var/datum/job/J = SSjob.GetJobType(/datum/job/cult/leader)
		H.apply_assigned_role_to_spawn(J)
		to_chat(H, span_notice("You are a sect leader of the local cell of the Cult of Evolution."))
		return
	if(medics < max_medics)
		var/datum/job/J = SSjob.GetJobType(/datum/job/cult/medic)
		H.apply_assigned_role_to_spawn(J)
		to_chat(H, span_notice("You are a mender of the local cell of the Cult of Evolution."))
		medics++
		return
	if(max_specialists > 0)
		var/datum/job/J = SSjob.GetJobType(/datum/job/cult/specialist)
		H.apply_assigned_role_to_spawn(J)
		to_chat(H, span_notice("You are a champion of the local cell of the Cult of Evolution. Use your special weaponry to lead your cell to victory!"))
		max_specialists --
		return

	var/datum/job/J = SSjob.GetJobType(/datum/job/cult/standard)
	H.apply_assigned_role_to_spawn(J)
	to_chat(H, span_notice("You are a member of the local cell of the Cult of Evolution."))
