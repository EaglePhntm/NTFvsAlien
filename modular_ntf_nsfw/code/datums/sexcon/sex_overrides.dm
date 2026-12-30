/mob/living/simple_animal/k99/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_SEXCON_EXEMPT, "[type]") //dont the dog
