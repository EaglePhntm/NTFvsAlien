// Restore the adult latching-hugger mutation description and trait handling.
/datum/mutation_upgrade/veil/oviposition
	desc = "Egg Lay now creates eggs with your selected type of hugger inside and unlocks new alternative, latching huggers by right clicking the lay egg button. The plasma cost is set to 40% of its their original value and its cooldown is set to 50% of its original value. You lose the ability, Spawn Huggers."

/datum/mutation_upgrade/veil/oviposition/on_mutation_enabled()
	. = ..()
	ADD_TRAIT(xenomorph_owner, TRAIT_LATCHING_HUGGERS_ONLY, "[type]")

/datum/mutation_upgrade/veil/oviposition/on_mutation_disabled()
	. = ..()
	REMOVE_TRAIT(xenomorph_owner, TRAIT_LATCHING_HUGGERS_ONLY, "[type]")

// Restore the adult aphrotoxin description for the defiler reagent selector.
/datum/action/ability/xeno_action/select_reagent
	desc = "Selects which reagent to use for reagent slash and noxious gas. Neuro causes increasing pain and stamina damage. Hemodile slows targets down, multiplied by each other xeno-based toxin. Transvitox converts burns to toxin, and causes additional toxin damage when they take brute damage, both effects multiplied by other xeno-based toxins. Ozelomelyn purges all medicines from their system rapidly and causes minor toxin damage. Aphrotoxin boosts larva growth in hosts and makes them stumble around."
