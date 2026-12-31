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
| `sojourn_32x32.dmi` | Sojourn `ameridian.dmi`, `battle_roomba.dmi`, `build_a_drone.dmi`, `custom_bot.dmi`, `mobs-bear.dmi`, `mobs-daskvey.dmi`, `mobs-domestic.dmi`, `mobs-humanoid.dmi`, `mobs-monster.dmi`, `mobs-voxy.dmi`, `nanobot.dmi`, `psi_monsters.dmi` (`icons/mob/`, `icons/obj/` and `icons/obj/flora/`), only the states we use |
| `sojourn_64x64.dmi` | Sojourn `64x64.dmi`, `ameridian_titan.dmi`, `deathclaw.dmi`, `mobs-voxy64.dmi` (`icons/mob/`, `icons/obj/` and `icons/obj/flora/`), only the states we use |
| `sojourn_32x64.dmi` | Sojourn `32x64.dmi` (`icons/mob/`, `icons/obj/` and `icons/obj/flora/`), only the states we use |
| `sojourn_64x96.dmi` | Sojourn `pinetrees.dmi` (`icons/mob/`, `icons/obj/` and `icons/obj/flora/`), only the states we use |
| `sojourn_64x32.dmi` | Sojourn `spaceshark.dmi` (`icons/mob/`, `icons/obj/` and `icons/obj/flora/`), only the states we use |
| `guns/factory*.dmi` | CEV-Eris `icons/obj/guns/`, sorted into the layout our guns use. Magazines, charge lights and the parts of modular guns are stacked on the gun the way Eris draws them |
| `gear_more*.dmi` | CEV-Eris `icons/obj/weapons.dmi`, `kitchen.dmi`, `traps.dmi`, `grenade.dmi`, `cases.dmi`, `ammo.dmi`, `projectiles.dmi`, `buildingobject.dmi`, `stack/items.dmi`, `machines/excelsior/objects.dmi`, `icons/inventory/` and `icons/mob/items/`, only the states we use |
| `barriers.dmi` | CEV-Eris `icons/obj/structures/eris_barricades.dmi`, unchanged |
| `ntf_modular/sound/eris/` | CEV-Eris `sound/`, unchanged. `hell_screech.ogg` is from Sojourn `sound/hallucinations/` |

No pixels were redrawn. The only changes are which file a state sits in and what it's called.
