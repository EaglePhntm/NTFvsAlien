// Adult aphrotoxin grenade.

/obj/item/explosive/grenade/smokebomb/aphrotoxin
	name = "\improper NT-2 Aphrotoxin gas grenade"
	desc = "A gas grenade containing a strong aphrodisiac synthesized from xenomorphs, causes intense lust, weakness on legs and stumbling around."
	icon = 'ntf_modular/icons/obj/items/grenade.dmi'
	icon_state = "grenade_aphro"
	worn_icon_state = "grenade_aphro"
	hud_state = "grenade_aphro"
	det_time = 4 SECONDS
	dangerous = TRUE
	smoketype = /datum/effect_system/smoke_spread/xeno/aphrotoxin
	smokeradius = 6
