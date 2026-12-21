/*
 * Fluid research reactions made one sample however much fluid went in, but used all of the fluid.
 * Now they make one sample for every full batch they use (up to a cap per reaction), the same way
 * every other reaction scales with the amount mixed.
 */

/// Most samples one reaction can make at once.
#define MAX_FLUID_RESEARCH_SAMPLES 50

/datum/chemical_reaction/proc/spawn_research_samples(datum/reagents/holder, created_volume, sample_type)
	var/turf/location = get_turf(holder.get_holder())
	if(!location)
		return
	for(var/i in 1 to clamp(round(created_volume), 1, MAX_FLUID_RESEARCH_SAMPLES))
		new sample_type(location)

/datum/chemical_reaction/milkresearch/on_reaction(datum/reagents/holder, created_volume)
	spawn_research_samples(holder, created_volume, /obj/item/research_resource/humancum)

/datum/chemical_reaction/girlresearch/on_reaction(datum/reagents/holder, created_volume)
	spawn_research_samples(holder, created_volume, /obj/item/research_resource/humancum)

/datum/chemical_reaction/boyresearch/on_reaction(datum/reagents/holder, created_volume)
	spawn_research_samples(holder, created_volume, /obj/item/research_resource/humancum)

/datum/chemical_reaction/xoyresearch/on_reaction(datum/reagents/holder, created_volume)
	spawn_research_samples(holder, created_volume, /obj/item/research_resource/xenocum)

/datum/chemical_reaction/xirlresearch/on_reaction(datum/reagents/holder, created_volume)
	spawn_research_samples(holder, created_volume, /obj/item/research_resource/xenocum)

#undef MAX_FLUID_RESEARCH_SAMPLES
