/datum/keybinding/xeno/larval_growth_sting
	name = "larval_growth_sting"
	full_name = "Larval Growth Sting"
	description = "Inject an impregnated host with growth serum, causing the larva inside to grow quicker. Has harmful effects for non-infected hosts while stabilizing larva-infected hosts."
	keybind_signal = COMSIG_XENOABILITY_LARVAL_GROWTH_STING

/datum/keybinding/xeno/tail_stab
	name = "tail_stab"
	full_name = "Tail Stab"
	description = "Allows the xeno to launch a 2 range attack with some armor piercing and bonus damage on grab or to structures."
	keybind_signal = COMSIG_XENOABILITY_TAIL_STAB
	hotkey_keys = list("ShiftE")

/datum/keybinding/xeno/z_leap
	name = "z_leap"
	full_name = "Leap Up"
	description = "Leap to the level above, onto whatever is in front of us there."
	keybind_signal = COMSIG_XENOABILITY_Z_LEAP
	hotkey_keys = list("Unbound")

/datum/keybinding/xeno/psychic_radiance
	name = "psychic_radiance"
	full_name = "Psychic Radiance"
	description = ""
	keybind_signal = COMSIG_XENOABILITY_PSYCHIC_RADIANCE

/datum/keybinding/xeno/use_egg
	name = "use_egg"
	full_name = "Carrier: Use Egg"
	description = "Take an egg out of your storage, plant the one you hold, or store one from the ground."
	keybind_signal = COMSIG_XENOABILITY_USE_EGG
	hotkey_keys = list("Unbound")

/datum/keybinding/xeno/generate_eggs
	name = "generate_eggs"
	full_name = "Eggsac Carrier: Generate Eggs"
	description = "Start or stop turning plasma into eggs."
	keybind_signal = COMSIG_XENOABILITY_GENERATE_EGGS
	hotkey_keys = list("Unbound")

/datum/keybinding/xeno/dash_explosion
	name = "Dash Explosion"
	full_name = "Baneling: Dash Explode"
	description = "Aim in a direction, charge up and dash, knocking down any humans hit and detonate yourself. "
	keybind_signal = COMSIG_XENOABILITY_BANELING_DASH_EXPLOSION
	hotkey_keys = list("Q")

/datum/keybinding/xeno/spawn_pod
	name = "Spawn Pod"
	full_name = "Baneling: Spawn Pod"
	description = "Spawn a pod on your current position, when you die from any source you will respawn on this pod. Activate again to change its location. "
	keybind_signal = COMSIG_XENOABILITY_BANELING_SPAWN_POD
	hotkey_keys = list("F")

/datum/keybinding/xeno/baneling_explode
	name = "Explode"
	full_name = "Baneling: Explode"
	description = "Detonate yourself, spreading your currently selected reagent. Size depends on current stored plasma, more plasma is more reagent."
	keybind_signal = COMSIG_XENOABILITY_BANELING_EXPLODE
	hotkey_keys = list("E")

/datum/keybinding/xeno/select_reagent/baneling
	name = "Select Reagent"
	full_name = "Baneling: Select Reagent"
	description = "Choose a reagent that will be spread upon death. Costs plasma to change."
	keybind_signal = COMSIG_XENOABILITY_BANELING_CHOOSE_REAGENT
	hotkey_keys = list("C")

/datum/keybinding/xeno/long_range_sight
	name = "long_range_sight"
	full_name = "Boiler: Long Range Sight"
	description = "Toggles the zoom in."
	keybind_signal = COMSIG_XENOABILITY_LONG_RANGE_SIGHT
	hotkey_keys = list("E")

/datum/keybinding/xeno/create_edible_jelly
	name = "create_edible_jelly"
	full_name = "Create Edible Jelly"
	description = ""
	keybind_signal = COMSIG_XENOABILITY_CREATE_EDIBLE_JELLY

/datum/keybinding/xeno/displacement
	name = "displacement"
	full_name = "Hunter: Displacement"
	description = "Change form to/from incorporeal."
	keybind_signal = COMSIG_XENOMORPH_HUNTER_DISPLACEMENT
	hotkey_keys = list("F")

/datum/keybinding/xeno/hunter_lunge
	name = "hunter_lunge"
	full_name = "Hunter: Lunge"
	description = ""
	keybind_signal = COMSIG_XENOABILITY_HUNTER_LUNGE
	hotkey_keys = list("E")

/datum/keybinding/xeno/blink
	name = "wraith_blink"
	full_name = "Wraith: Blink"
	description = "Teleport to a space a short distance away within line of sight. Can teleport mobs you're dragging with you at the cost of higher cooldown."
	keybind_signal = COMSIG_XENOABILITY_BLINK
	hotkey_keys = list("Q")

/datum/keybinding/xeno/banish
	name = "banish"
	full_name = "Wraith: Banish"
	description = "Banish a creature or object a short distance away within line of sight to null space. Can target oneself and allies. Can be manually cancelled with Recall."
	keybind_signal = COMSIG_XENOABILITY_BANISH
	hotkey_keys = list("F")

/datum/keybinding/xeno/recall
	name = "recall"
	full_name = "Wraith: Recall"
	description = "Recall a target from netherspace, ending Banish's effect."
	keybind_signal = COMSIG_XENOABILITY_RECALL
	hotkey_keys = list("G")

/datum/keybinding/xeno/toggle_bump_attack_allies
	name = "Toggle Bump Attack Allies"
	full_name = "Toggle Bump Attack Allies"
	description = "Enable or disable the toggle: Toggle Bump Attack Allies."
	keybind_signal = COMSIG_XENOABILITY_TOGGLE_BUMP_ATTACK_ALLIES

/datum/keybinding/xeno/toggle_bump_attack_allies/down(client/user)
	. = ..()
	if(.)
		return
	var/mob/living/carbon/xenomorph/xeno_user = user.mob
	if(isxeno(xeno_user))
		xeno_user.toggle_bump_attack_allies()
		return TRUE

/datum/keybinding/xeno/toggle_destroy_own_structures
	name = "Toggle Destroy Own Structures"
	full_name = "Toggle Destroy Own Structures"
	description = "Enable or disable the toggle: Toggle Destroy Own Structures."
	keybind_signal = COMSIG_XENOABILITY_TOGGLE_DESTROY_OWN_STRUCTURES

/datum/keybinding/xeno/toggle_destroy_own_structures/down(client/user)
	. = ..()
	if(.)
		return
	var/mob/living/carbon/xenomorph/xeno_user = user.mob
	if(isxeno(xeno_user))
		xeno_user.toggle_destroy_own_structures()
		return TRUE

/datum/keybinding/xeno/toggle_destroy_weeds
	name = "Toggle Destroy Weeds"
	full_name = "Toggle Destroy Weeds"
	description = "Enable or disable the toggle: Toggle Destroy Weeds."
	keybind_signal = COMSIG_XENOABILITY_TOGGLE_DESTROY_WEEDS

/datum/keybinding/xeno/toggle_destroy_weeds/down(client/user)
	. = ..()
	if(.)
		return
	var/mob/living/carbon/xenomorph/xeno_user = user.mob
	if(isxeno(xeno_user))
		xeno_user.toggle_destroy_weeds()
		return TRUE

/datum/keybinding/xeno/toggle_rouny_zoom
	name = "toggle_rouny_zoom"
	full_name = "Runner: Toggle Zoom"
	description = ""
	keybind_signal = COMSIG_XENOABILITY_TOGGLE_ROUNY_ZOOM
	hotkey_keys = list("C")

/datum/keybinding/xeno/tearing_tail
	name = "Tearing Tail"
	full_name = "Panther: Tearing Tail"
	description = "Hit all adjacent units around you, poisoning them toxin for their mind."
	keybind_signal = COMSIG_XENOABILITY_TEARING_TAIL
	hotkey_keys = list("R")

/datum/keybinding/xeno/panther_pounce
	name = "panther_pounce"
	full_name = "Panther: Pounce"
	description = ""
	keybind_signal = COMSIG_XENOABILITY_PANTHER_POUNCE
	hotkey_keys = list("E")

/datum/keybinding/xeno/adrenaline_jump
	name = "Adrenaline Jump"
	full_name = "Panther: Adrenaline Jump"
	description = "Jump from some distance to target, knocking them down."
	keybind_signal = COMSIG_XENOABILITY_ADRENALINE_JUMP
	hotkey_keys = list("F")

/datum/keybinding/xeno/adrenaline_rush
	name = "Adrenaline rush"
	full_name = "Panther: Adrenaline Rush"
	description = "Move faster."
	keybind_signal = COMSIG_XENOABILITY_ADRENALINE_RUSH
	hotkey_keys = list("V")

/datum/keybinding/xeno/panther_select_reagent
	name = "Select Reagent"
	full_name = "Panther: Select Reagent"
	description = "Cycles through reagents to choose one for Defiler abilities."
	keybind_signal = COMSIG_XENOABILITY_PANTHER_SELECT_REAGENT
	hotkey_keys = list("V")

/datum/keybinding/xeno/phantom
	name = "phantom"
	full_name = "Chimera: Phantom"
	description = "Create a physical clone and hide in shadows."
	keybind_signal = COMSIG_XENOABILITY_CHIMERA_PHANTOM
	hotkey_keys = list("R")

/datum/keybinding/xeno/abduction
	name = "abduction"
	full_name = "Chimera: Abduction"
	description = "Abduct the prey."
	keybind_signal = COMSIG_XENOABILITY_CHIMERA_ABDUCTION
	hotkey_keys = list("Q")

/datum/keybinding/xeno/chimera_blink
	name = "chimera_blink"
	full_name = "Chimera: Blink"
	description = "Teleport to a space a short distance away within line of sight. Can teleport mobs you're dragging with you at the cost of higher cooldown."
	keybind_signal = COMSIG_XENOABILITY_CHIMERA_BLINK
	hotkey_keys = list("E")

/datum/keybinding/xeno/warp_blast
	name = "warp_blast"
	full_name = "Chimera: Warp Blast"
	description = "Create a pure force explosion that damages and knockbacks targets around."
	keybind_signal = COMSIG_XENOABILITY_CHIMERA_WARP_BLAST
	hotkey_keys = list("F")

/datum/keybinding/xeno/bodyswap
	name = "bodyswap"
	full_name = "Chimera: Bodyswap"
	description = "Swap places with another alien."
	keybind_signal = COMSIG_XENOABILITY_CHIMERA_BODYSWAP
	hotkey_keys = list("X")

/datum/keybinding/xeno/crippling_strike
	name = "crippling_strike"
	full_name = "Chimera: Crippling Strike"
	description = "Toggle on to enable crippling attacks"
	keybind_signal = COMSIG_XENOABILITY_CHIMERA_CRIPPLING_STRIKE
