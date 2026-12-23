// Non-adult smoke types used by NTF content.

/obj/effect/particle_effect/smoke/debris
	alpha = 50
	smoke_traits = SMOKE_COUGH
	opacity = FALSE
	lifetime = 1

/datum/effect_system/smoke_spread/debris
	smoke_type = /obj/effect/particle_effect/smoke/debris

/datum/effect_system/smoke_spread/xeno/neuro/alt
	smoke_type = /obj/effect/particle_effect/smoke/xeno/neuro/alt

/obj/effect/particle_effect/smoke/xeno/neuro/alt
	strength = 0.2
