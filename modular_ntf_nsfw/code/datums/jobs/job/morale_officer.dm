// Adult flavour for the otherwise neutral base Morale Officer role.
/datum/job/moraleofficer/get_spawn_message_information(mob/M)
	. = ..()
	. += {"\nIn practice, you are the ship's free-use whore, hired by the corporation to keep employees in check. Do your job and try not to 'stain' the ship too much. You can alternatively give psychological consulting in other ways aswell, you are somewhat qualified for post apoc standards."}