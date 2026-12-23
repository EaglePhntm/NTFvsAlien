# NTF adult content module

This directory is the opt-in home for the adult/NSFW content that used to be
mixed into the NTF codebase. The default build reads only its master switch in
`config.dm` and does not compile any module code; the base TGUI does not load
anything from this directory.

The module exists so that the normal, non-adult game can be built, merged with
upstream TGMC, and reviewed without the adult systems in the tree's compile
path.

The scope boundary is deliberate: only fully pornographic or fetishistic NTF
additions belong here. Ordinary profanity, generic xenomorph reproductive
language, and merely suggestive upstream TGMC item flavour stay in the base.
The upstream rabbit-ears description for example was intentionally restored to
the base.

For the contributor workflow covering new items, map spawners, vending stock,
and loot integration, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Enabling and disabling

The master switch is in [`config.dm`](config.dm):

```dm
// #define NTF_NSFW
```

1. Uncomment `#define NTF_NSFW` to enable the module, or comment it out to
   disable it. The committed default is **disabled**.
2. If the module's TGUI sources changed, rebuild the module TGUI bundle (see
   below). A prebuilt bundle is kept under `modular_ntf_nsfw/tgui/public/` so
   normal use does not require a node build.
3. Recompile `tgmc.dme`.

The module is wired through `ntf_modular/zz_nsfw_bridge.dm`, kept as the last
include in `ntf_modular/include.dm`. The bridge sets a marker and includes
`modular_ntf_nsfw/config.dm` plus the real include list,
`ntf_modular/zz_nsfw_module_includes.dm`. That list compiles the module only
through the bridge and only when `NTF_NSFW` is defined. It lives outside the
module root and is wired from `ntf_modular/include.dm`, so include tooling cannot
slip it ahead of the base definitions; the old `modular_ntf_nsfw/include.dm` path
is now a harmless compatibility shim. This keeps `tgmc.dme` free of
module-specific includes and guarantees the module is compiled after every base
definition. Do not add `modular_ntf_nsfw` files or the bridge wiring as
top-level includes in `tgmc.dme`. When the define is off, the game runtime does
not define or call any module type.

## Building

The base TGUI and the module TGUI are separate builds.

Base TGUI (ordinary non-adult interfaces):

```powershell
cd tgui
node .yarn/releases/yarn-4.9.1.cjs tgui:build
```

Module TGUI (adds the adult interfaces, the adult chat filter, and the adult
job-name overlay):

```powershell
node modular_ntf_nsfw/tgui/build.cjs
```

The module build copies `modular_ntf_nsfw/tgui/interfaces/*.tsx`,
the adult `PlayerPreferences` overlays under
`modular_ntf_nsfw/tgui/overrides/PlayerPreferences/`, and
`modular_ntf_nsfw/tgui/panel/chat/constants.ts` into the normal TGUI source
folders for the duration of the build, builds into
`modular_ntf_nsfw/tgui/public/`, and then restores the base files. The resulting
bundles are served through module-side `/datum/asset/simple/tgui` and
`/datum/asset/simple/tgui_panel` overrides, so the base asset cache can never
serve the adult bundle.

The module build relies on the generic `TGUI_OUTPUT_DIR` and `TGUI_CACHE_DIR`
environment support in `tgui/rspack.config.cjs`. It uses a separate Rspack cache
directory and removes it before each build so an old base bundle cannot leak
into the module bundle.

`ntf_modular/zz_nsfw_module_includes.dm` is kept in a stable order:

1. `code/_DEFINES/sexcon.dm`
2. `code/_DEFINES/nsfw_defines.dm`
3. `code/_DEFINES/nsfw_types.dm`
4. `code/_DEFINES/sexcon_defines.dm`
5. every other module `.dm` file

If files are added or removed, update that include list in the same order. The
module type extensions depend on the first four define files being processed
before the rest of the module. Preserve the `#ifdef NTF_NSFW`,
`#ifdef NTF_NSFW_BRIDGE_INCLUDED`, and `#ifndef NTF_NSFW_INCLUDED` wrappers if
this list is regenerated. `modular_ntf_nsfw/include.dm` is only a compatibility
shim; do not put module includes back in it.

DM compile check:

```powershell
& 'C:\Program Files\BYOND\bin\dm.exe' tgmc.dme
```

The normal `BUILD.cmd` path also works; it uses the base TGUI build and the base
DM include. The module TGUI build must still be run separately when module TGUI
sources change (or the prebuilt bundle in the module is already up to date).

## Map content spawners

StrongDMM and other SpacemanDMM-based mapping tools skip the module because the
bridge removes it when `SPACEMAN_DMM` is defined. Raw NSFW-only types therefore
do not appear in the mapping list; use the base spawner entry for the pair.

Base maps use mapper-facing spawners for content whose adult version lives in
this module:

- Place an `/obj/effect/map_spawner/<pair>` subtype (for example
  `standing pole > stripper pole`). Never place the adult target type itself.
- A base spawner stores the safe fallback type path; the module's
  `map_spawner_targets.dm` stores the adult target path. On initialization the
  spawner resolves the adult path first with `text2path()`, falls back to the
  safe path when the module is not compiled, spawns the selected target, and
  deletes itself.
- The safe fallback shows the safe name and description. The adult target keeps
  its original adult in-game name, description and behaviour; only the spawner
  entry is shared between the two variants. Safe fallback types live in
  `code/game/objects/effects/map_spawner_safe_content.dm` and
  `map_spawner_safe_patches.dm`, with non-adult icon states copied to base
  asset files.
- The maps already use spawners for the former adult-only map objects, the
  items whose reagent/description values were patched, the vending-stock
  variants, and the leftover adult-named decals. The old
  `nsfw_map_content_data.dm` and `nsfw_map_injection.dm` files were removed.
- All NSFW-only facehugger variants have `hugger_*` spawner pairs. The base
  facehugger and combat hugger types remain safe in both builds; only the
  explicit latching hugger hierarchy carries the adult attachment and
  impregnation behavior.

To add a new pair, add the safe base type, define a spawner subtype with a
readable mapper name and `safe_type_path`, define the adult target and its
`nsfw_type_path` override in the module, then place the spawner in the map.
Keep the safe fallback name and description neutral; leave the adult target's
original name, description and behaviour intact.

## What lives in the module

- The adult-only jobs (`Squad Slut`, `SOM Squad Slut`, `Cult Offering`/CLF
  breeder, and `Stripper Colonist`), their outfits, spawn landmarks, per-mode
  availability, faction job-title lists, and the adult job-name JobPreferences
  overlay.
- The sex skill data and job-spawn skill restoration, including the Show Skills
  list, the sex skill on copied skills, and the adult campaign perk
  (`Morale Upkeep Training`).
- Adult skill integration beyond job spawning: sex-skill preservation in the base
  `modifyRating`, `modifyAllRatings`, and `setRating` helpers (with an optional
  trailing `sex` argument for module callers), the generic skillbook sex entry,
  and the neural station's extraction/imprint/console skill lists and milker
  restraints.
- Adult flavour text restored from the original base definitions: liaison and
  synthetic job descriptions, CLF/messiah/liaison spawn messages, colony
  survival announcements, the Morale Officer line, the hive-target stim text,
  and the Resurgentis/combat-robot species lore.
- Adult character data, genitals, the NPC genital randomiser, human adult body
  overlays, the NSFW profile-picture data and input field, the adult
  character-creator rows and naked/aroused preview modes, the Sex Preferences
  tab, and the xeno genital overlay and gender selection.
- The adult reagent examine text and xeno-reagent HUD icons, aphrotoxin smoke
  inhalation/contact effects, and the aphrotoxin entry in the chemical booster.
- The adult mountable medical-dispenser behavior (sex-boost healing, thrust
  animation, arousal feedback, and the original adult description and sounds).
- Adult xeno aphrotoxin integration, including the boiler glob lists and
  abilities, defiler reagents/particles/smoke, spitter gas selection, baneling
  smoke selection, trap gas handling, panther/xenohybrid reagent selection,
  acid wells and their shrike image list, and the adult ammo/spit type lists.
- Latching and advanced facehugger behaviour, adult facehugger attachment and
  impregnation logic on the explicit latching hugger hierarchy, the adult
  aphrotoxin facehugger caste/xeno/AI, the latching xeno facehugger defaults,
  carrier/maw/AI spawner selection entries, and the related xeno actions and
  global type lists.
- The former ERP "Pranksters" emergency-response event, its jobs, outfits, gear,
  radio key, skills, and supplies.
- Adult clothing, fetish/BDSM clothing, underwear items, hypnogoggles, the
  Aphrodite armor, adult furniture (including the quik-clap security bedroll),
  decals, posters, adult research samples, and the adult variants of the NTF/KN
  stealth suits.
- Restored adult item acquisition and compatibility hooks: the original
  product lists on the affected vending machines, adult engineer/synthetic
  loadout registry entries, the adult metal construction recipes, the security
  belt whitelist, security/military-police locker contents, artillery shell
  ammo lists and supply crates, modular-armor and grenade-launcher
  compatibility lists, the xeno research experiment target list, and
  destructive-analyzer research values. The global registries are populated at
  runtime before map atoms initialize so vendor inventories see them.
- The latching lay-egg action branch, including the advanced-hugger toggle and
  the latching hugger choice, is restored in the module. The latching-hugger
  mutation's adult trait handling and description are restored as well, along
  with the defiler reagent-selector's adult reagent description.
- The adult targets for the base map-content spawners: adult-only map object
  types (stasis chairs, latching facehuggers, adult clothing, kink/BDSM
  furniture, decals, and items), the adult reagent/description variants of
  patched map objects, and the adult vending-stock variant of the Ehrman
  weapons rack. Map files reference only base-safe spawner types; the module
  supplies the adult target path strings and target definitions.
- Adult round-end statistics and the mode-specific xeno larva-pregnancy limit are
  restored through module game-mode overrides.
- Aphrotoxin chemistry, smoke, ammo types, grenades, artillery shells, storage
  items, and adult xeno gas glob definitions.
- Adult emotes, species sound lists, adult speech/love spans, and the ERP chat
  filter.
- The adult TGUI interfaces (`MobInteraction`, `GenitalMenu`, `SexPrefs`), the
  PlayerPreferences overlays (adult job names, character-creator rows, preview
  modes, the Sex Preferences tab, and the NSFW profile picture field), and the
  module panel constant overlay for the adult chat filter.
- Dedicated adult icon and audio assets moved out of the base asset folders.

The base keeps the ordinary mechanics that those systems use: the shared radio
and faction framework, the shared clothing/underwear slot system, the generic
facehugger and xeno gameplay code, and the upstream TGMC content. The module
restores adult behaviour with same-type var blocks, same-type proc overrides,
`..()` calls, direct parent-type proc calls where a full replacement is needed,
and module-side runtime list initialization. Apart from the compile-time bridge
`ntf_modular/zz_nsfw_bridge.dm`, which wires in the module (the module include is
only active through that bridge), base code does not call module procs.

Neutral radio/faction names (`Pranksters`) and the shared "erp" job-icon key
remain in the base so the optional ERP event can use the ordinary radio and
minimap systems. They are not adult-only mechanics. The two adult job spawn
markers (`squadslut` and `clf/breeder`) remain in base maps as neutral,
job-less map placeholders so the base maps stay valid; the module attaches the
adult jobs to them. The base server name in `config/config.txt` is operator
configuration, not game code; change it as well if the server itself should not
advertise adult content.

## Content boundary and known gaps

This pass moves the adult mechanics and content into the module and restores
the adult character-setup UI. It does not attempt to split every shared sprite
sheet. The remaining differences are:

- Some dedicated adult icon and audio files were moved into this directory. Some
  adult sprite states still live in shared DMI files (for example, shared
  underwear, body, xeno, and HUD sheets) because those files are also used by
  ordinary base content. There are no base code references to the removed adult
  types, but unused states may still exist in shared sheets.
- Ordinary and fashion underwear that is not explicitly fetish content stays in
  the base wardrobe. The explicitly fetish/BDSM items were moved. Upstream TGMC
  joke items (for example the `sexy-clown`/`sexy-mime` outfits and the "Pussy
  Wagon" janicart), the rabbit-ears description, and ordinary swearing were left
  alone because they are upstream content or general profanity, not NTF
  adult-only mechanics. Merely suggestive item descriptions such as the garrison
  cap, loadout holopad, mankini, and facehugger, plus the profane VSD
  combat-escort skill comment, were restored to the base after the initial pass.
- The global `getSkills()`/`getSkillsType()` caches in the base still key only on
  the base skill values. The module preserves and can edit the sex skill through
  job assignment, skill copying, the type-level rating helpers, the skillbook,
  the Show Skills list, and the neural station, but direct calls to those global
  constructors (and cached skill tags) do not include the adult sex skill.

The core adult gameplay content is present in the module, and the base compiles
and runs with the module disabled. The remaining differences above are shared
asset or base-cache details, not hidden adult definitions in the base.

## Upstream notes

- Keep `NTF_NSFW` commented out in the default branch.
- The base-side changes are removals of adult-only definitions and explicit
  flavour, cleaned base maps with no module-only objects or adult map vars,
  the mapper-facing spawner/safe-fallback map content layer described above,
  neutral `Pranksters` radio/faction naming, neutral job-spawn placeholders,
  the generic TGUI output/cache environment support, and a generic
  paygrade-label extension list (`GLOB.paygrade_overrides`) consumed by
  `get_paygrades()`. The module fills that list; the base does not call into a
  module proc.
- Maps use mapper-facing `/obj/effect/map_spawner/<pair>` subtypes, never adult
  target type paths. Each base spawner stores its safe fallback path; the
  module's `map_spawner_targets.dm` adds the adult target path. `Initialize()`
  resolves the selected path with `text2path()`, spawns the target, and deletes
  itself, preferring the adult target when the module is compiled. To add a new
  pair, define a safe base type, a spawner subtype with its safe path, an adult
  target and path override in the module, and then place the spawner instead of
  the target. Don't reintroduce module-only types or adult map variables into
  base maps.
- The old map-content restoration table and `/datum/parsed_map/load` override
  have been removed; the safe half of the spawner pairs (`map_spawner*.dm` and
  the extracted safe icon states) is part of the base. If the module folder is
  excluded, maps still resolve to those safe fallbacks.
- The module folder can be excluded from an upstream TGMC branch. If it is
  excluded, also remove `ntf_modular/zz_nsfw_bridge.dm`,
  `ntf_modular/zz_nsfw_module_includes.dm`, and the bridge's include entry at the
  end of `ntf_modular/include.dm`, then drop the module build script and module
  README section. `tgmc.dme` has no module-specific includes. The remaining base
  diff is then the non-adult cleanup.
- The base TGUI PlayerPreferences UI no longer contains adult genital rows or
  adult-only tabs. The module bundle overlays the affected PlayerPreferences
  files and includes the adult standalone interfaces, the adult
  character-creator data and preview modes, the Sex Preferences tab, the NSFW
  profile picture field, and the chat filter overlay.
- The base and module compile with `NTF_NSFW` off and on respectively. The
  module's `config.dm`, DM sources, TGUI bundle, and the NTF bridge plus its
  include list are the only things needed for the adult variant.

## Quick verification checklist

From the repository root:

```powershell
# Base: default, NTF_NSFW commented out
& 'C:\Program Files\BYOND\bin\dm.exe' tgmc.dme

# Module: uncomment #define NTF_NSFW in config.dm, then
& 'C:\Program Files\BYOND\bin\dm.exe' tgmc.dme

# Base TGUI
cd tgui
node .yarn/releases/yarn-4.9.1.cjs tgui:build

# Module TGUI
cd ..
node modular_ntf_nsfw/tgui/build.cjs
```

Expected result: both DM builds finish with zero errors, and both TGUI builds
produce their bundles without leaving the copied adult TSX files in the base
source tree. `tgmc.dme` should contain no `modular_ntf_nsfw` include entries; the
module is pulled in through `ntf_modular/zz_nsfw_bridge.dm`. The base build
currently reports the three compile-option warnings; the module build adds its
existing unused-variable warning in `aphro_data.dm`. Any
`override_before_def` or `var_before_def` warnings mean the module has been
placed before the base definitions during compilation.
