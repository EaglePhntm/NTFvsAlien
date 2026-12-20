// Adult xeno spit ammunition.

/datum/ammo/xeno/toxin/aphrotoxin
	name = "aphrotoxin spit"
	icon_state = "aphrotoxin"
	spit_cost = 65
	added_spit_delay = 0.1 SECONDS
	damage_type = STAMINA
	accurate_range = 5
	max_range = 10
	accuracy_variation = 3
	bullet_color = COLOR_TOXIN_APHROTOXIN
	damage = 25
	stagger_duration = 0.5 SECONDS
	slowdown_stacks = 0.5
	smoke_strength = 0.4
	smoke_range = 0
	reagent_transfer_amount = 3
	smoke_type = /datum/effect_system/smoke_spread/xeno/aphrotoxin
	reagent_type = /datum/reagent/toxin/xeno_aphrotoxin

/datum/ammo/xeno/toxin/aphrotoxin/upgrade1
	smoke_strength = 0.5
	reagent_transfer_amount = 4

/datum/ammo/xeno/toxin/aphrotoxin/upgrade2
	smoke_strength = 0.55
	reagent_transfer_amount = 5

/datum/ammo/xeno/toxin/aphrotoxin/upgrade3
	smoke_strength = 0.6
	reagent_transfer_amount = 6.5

/datum/ammo/xeno/toxin/aphrotoxin/heavy //Praetorian
	name = "aphrotoxin splash"
	spit_cost = 120
	added_spit_delay = 0 SECONDS
	damage = 35
	smoke_strength = 1
	reagent_transfer_amount = 8

/datum/ammo/xeno/toxin/aphrotoxin/auto
	damage = 12
	damage_falloff = 0.2
	spit_cost = 25
	added_spit_delay = 0 SECONDS
	smoke_strength = 0.25
	reagent_transfer_amount = 1.5

