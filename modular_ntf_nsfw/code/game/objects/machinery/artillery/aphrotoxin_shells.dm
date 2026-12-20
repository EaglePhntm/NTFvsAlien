// Adult aphrotoxin artillery shells.

/obj/item/mortal_shell/smoke/aphrotox
	name = "\improper 80mm aphrotoxin gas mortar shell"
	desc = "An 80mm mortar shell, loaded with horny gas smoke dispersal agents. No effect on xenomorphs. Way slimmer than your typical 80mm."
	icon = 'ntf_modular/icons/obj/ammo/artillery.dmi'
	icon_state = "mortar_ammo_aphro"
	ammo_type = /datum/ammo/mortar/smoke/aphrotox

/obj/item/mortal_shell/rocket/mlrs/aphro
	name = "\improper 60mm Neurotoxin rocket"
	desc = "A 60mm rocket loaded with aphrotoxin gas."
	icon_state = "mlrs_gas"
	ammo_type = /datum/ammo/mortar/rocket/smoke/mlrs/aphro

/datum/ammo/mortar/smoke/aphrotox
	smoketype = /datum/effect_system/smoke_spread/xeno/aphrotoxin

/datum/ammo/mortar/rocket/smoke/mlrs/aphro
	smoketype = /datum/effect_system/smoke_spread/xeno/aphrotoxin

/obj/item/storage/box/mlrs_rockets/aphro
	name = "\improper TA-40L Aphrotoxin rocket crate"

/obj/item/storage/box/mlrs_rockets/aphro/PopulateContents()
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)
	new /obj/item/mortal_shell/rocket/mlrs/aphro(src)