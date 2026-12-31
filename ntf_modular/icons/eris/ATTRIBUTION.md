# Sprites and sounds from CEV-Eris and Sojourn

Everything in this folder and in `ntf_modular/sound/eris/` comes from these two projects, both under the GNU AGPL v3.

- CEV-Eris: https://github.com/discordia-space/CEV-Eris
- Sojourn: https://github.com/sojourn-13/sojourn-station

| File | From |
| --- | --- |
| `roaches.dmi` | Sojourn `icons/mob/mobs-roach.dmi`, unchanged |
| `spiders.dmi` | Sojourn `icons/mob/mobs-spider.dmi`, only the states we use |
| `bosses.dmi` | Sojourn `icons/mob/64x64.dmi`, only the states we use |
| `termites.dmi`, `termites_big.dmi` | Sojourn `icons/mob/40x40.dmi` and `mobs-termite.dmi`, by Polyushko |
| `golems.dmi`, `burrows.dmi`, `crafts.dmi` | CEV-Eris `icons/mob/golems.dmi`, `icons/obj/burrows.dmi`, `icons/obj/crafts.dmi`, unchanged |
| `effects.dmi` | CEV-Eris `icons/effects/effects.dmi` and `icons/obj/hivemind.dmi`, only the states we use |
| `scrap/` | CEV-Eris `icons/obj/structures/scrap/`, unchanged |
| `gear.dmi`, `worn_head.dmi`, `worn_suit.dmi` | CEV-Eris `icons/obj/tools.dmi`, `icons/obj/weapons.dmi` and `icons/inventory/`, only the states we use |
| `guns/` | CEV-Eris `icons/obj/guns/projectile/` and `icons/mob/items/`, sorted into the layout our guns use. The Luty's loaded state is its sprite with its own magazine overlay on top |
| `ntf_modular/sound/eris/` | CEV-Eris `sound/`, unchanged |

No pixels were redrawn. The only changes are which file a state sits in and what it's called.
