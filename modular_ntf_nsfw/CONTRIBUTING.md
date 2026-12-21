# NSFW module contribution guide

This guide covers adding adult content to the NSFW module without breaking the
normal (non-NSFW) build. General repository code, build, and mapping rules are
in the root [CONTRIBUTING.md](../CONTRIBUTING.md).

## Core rules

- The base build must compile, load maps, and run without this directory. Base
  code and base map files must never reference an NSFW-only type path.
- Adult content belongs in the module. Preserve it there; do not delete it.
- Adult targets keep their original NSFW names, descriptions, and behavior.
  Safe fallbacks keep safe names and descriptions. Do not sanitize the adult
  side to make it match the safe side.
- Map files contain mapper-facing spawner types, not adult target types. The
  spawner resolves the adult target with `text2path()` when the module is
  compiled and falls back to the safe target otherwise.
- A map spawner only covers fixed map placement. Vending stock, random loot
  tables, loot boxes, and supply packs are separate acquisition systems and
  need their own entries.
- If you create a new `.dm` file in the module, add it to the module include
  list in [zz_nsfw_module_includes.dm](../ntf_modular/zz_nsfw_module_includes.dm)
  inside the module guards. DM does not discover files automatically.

## Map-placed items

A map-placed NSFW item has five parts:

1. The adult item type in the NSFW module.
2. A safe fallback type in the base build.
3. A base `/obj/effect/map_spawner/<pair>` subtype.
4. The module's `nsfw_type_path` override for that spawner.
5. The spawner placed in the map.

If the adult item type is in a new `.dm` file, also add the file include. If
the safe type is new, add it to a base file such as
[map_spawner_safe_content.dm](../code/game/objects/effects/map_spawner_safe_content.dm);
use the existing safe-content file when possible to avoid adding a base DME
include.

### 1. Adult item type

Define the adult item in the module. Keep its adult name and description. If
its icons or other assets are adult-only, they may live in module asset files.

```dm
/obj/item/pink_thing
	name = "pink thing"
	desc = "An adult item description."
```

Do not add NSFW-only type paths to base code, base maps, or the base DME.

### 2. Safe fallback

Choose an existing base type if it is the appropriate non-adult counterpart, or
define a safe base type. The fallback must not depend on module assets, module
reagents, or any other NSFW-only type, because it has to compile and work with
`NTF_NSFW` disabled.

```dm
/obj/item/pink_thing_safe
	name = "pink thing"
	desc = "A non-adult pink item."
```

If the item only makes sense as adult content, you still need to decide what the
safe build should show for mapped placements. A plain safe counterpart is the
usual answer. Do not leave the safe path missing unless disappearing from the
safe build is intentional.

### 3. Base map spawner

Add the spawner subtype to
[map_spawner.dm](../code/game/objects/effects/map_spawner.dm). Give it a clear
mapper-facing label and a safe fallback path.

```dm
/obj/effect/map_spawner/pink_thing
	name = "pink thing > pink thing"
	safe_type_path = "/obj/item/pink_thing_safe"
```

The spawner type must exist in the base build. Do not define the spawner only in
the NSFW module: base maps would not compile or load without it.

Existing pairs are the best templates. Some useful references:

- `/obj/effect/map_spawner/hugger_medical` for a medically themed pair.
- `/obj/effect/map_spawner/hugger_friendly` for a friendly pair.
- The `hugger_*` pairs for the other latching facehugger variants.
- `/obj/effect/map_spawner/padded_bed` or `/obj/effect/map_spawner/standing_pole`
  for simple furniture pairs.

### 4. Module target override

Add the matching adult target path in
[map_spawner_targets.dm](code/game/objects/effects/map_spawner_targets.dm):

```dm
/obj/effect/map_spawner/pink_thing
	nsfw_type_path = "/obj/item/pink_thing"
```

The target path is a string resolved at runtime. A typo is not a compile error;
the spawner silently uses the safe fallback instead. Verify that the adult item
actually appears when testing with `NTF_NSFW` compiled.

### 5. Place the spawner in the map

Use the spawner subtype in the map, never the adult type. A mapper can find all
spawner entries by filtering for `/obj/effect/map_spawner` in StrongDMM.

The spawner's own `name` is only a mapper hint. The spawned object uses the real
target object's name and description. The parenthetical suffix StrongDMM shows,
such as `(hugger_medical)`, is the spawner type name, not the spawned object's
name.

## Facehugger-specific rule

Do not add adult behavior to the ordinary base `/obj/item/clothing/mask/facehugger`
hierarchy just to make an existing hugger NSFW. That makes plain entries in the
object tree behave differently from their names and makes map mistakes easy. The
adult facehugger behavior belongs on the explicit
`/obj/item/clothing/mask/facehugger/latching` hierarchy; base facehugger and
combat hugger types stay safe. New NSFW-only hugger variants should follow the
same pattern and get their own spawner pairs.

## Vending machines

A vending machine's stock is not a map-spawner target. Adding a product means
editing the machine's `products` list.

### Existing machine types

The module currently restores adult stock by overriding machine product lists in
[adult_vending_products.dm](code/game/objects/machinery/vending/adult_vending_products.dm).
Add the adult item path to the appropriate category list with its stock amount:

```dm
// inside that machine's existing products category list
/obj/item/pink_thing = 3,
```

- A positive value is a finite stock count. The existing module lists also use
  `-1` for unlimited stock.
- Add a matching `prices` entry if that vendor charges for products, and a
  `max_capacities` entry if it uses one.
- These are module-only overrides. The safe build keeps its original base stock,
  so the adult item does not need a safe entry in a vendor unless a safe version
  should also be sold in safe builds.
- Vending subtypes that override `products` do not inherit their parent's
  edited stock. Update each relevant subtype, such as the weapon vendor
  variants, if the item should appear in all of them.

### One specific map's vending machine

For a map-specific stock variant, define a module-only vending machine subtype
with the adult stock and give it a safe/adult map-spawner pair. The safe
fallback is the normal base machine; the adult target is the module subtype.
The Ehrman rack in
[map_patch_targets.dm](code/game/objects/effects/map_patch_targets.dm) shows the
current example: it copies the base category lists, inserts the adult product,
and is selected through `/obj/effect/map_spawner/weapons_rack`.

Do not put a map spawner type in a vending product list. The product list must
contain the actual adult item type.

## Loot drops

There is currently no generic NSFW loot registration hook. Each loot system has
to be wired separately.

### Random item spawners

The random spawner system uses `loot` lists, and `random_set` uses
`option_list`. See [random.dm](../code/game/objects/effects/spawners/random/random.dm)
and [random_set.dm](../code/game/objects/effects/spawners/random/random_set.dm).

- To add the adult item to an existing base random spawner for module builds,
  override that spawner's loot list in the module or add the item to the list in
  a module-only subtype.
- For a map-specific loot spot that should have safe loot without the module and
  adult loot with it, use a safe base random spawner as the safe fallback and a
  module-only random spawner subtype with the pink item as the adult target. Add
  a map-spawner pair for those two loot spawners.
- Do not put the adult item type in a base random spawner's loot list.

### Loot boxes

Blackmarket and supply-drop loot boxes use the tier lists in
[loot_box.dm](../code/game/objects/items/loot_box.dm): `legendary_list`,
`rare_list`, `uncommon_list`, and `common_list`. Add the adult item to the
relevant tier list in a module-only loot box subtype or module override. A
map-specific loot box can use a safe/adult map-spawner pair in the same way as
other map content.

### Supply packs

This is the easiest acquisition route. Add a supply pack datum in one of the
module's pack files, such as
[aphrotoxin_packs.dm](code/modules/reqs/supplypacks/aphrotoxin_packs.dm), with
the adult item in `contains`. Supply packs are module-only data and do not need
a map spawner or a safe fallback unless you also want a safe supply pack in the
base build.

### Other loot systems

Campaign mission loot tables and other special systems have their own lists and
initializers. There is no shared hook that will pick up a new NSFW item
automatically; integrate it in the system where it should drop.

## Acquisition summary

| Goal | What to add | Map spawner? |
|---|---|---|
| Fixed NSFW item on a map | Adult type, safe type, base spawner, module target override, spawner placement | Yes |
| Adult item in all vendors of a type | Adult type in the machine's module `products` list | No |
| Adult stock only on one map's machine | Module vending subtype and safe/adult machine spawner pair | Yes, for the machine |
| Adult item in a global random loot table | Adult type in the module loot-list override or module subtype | No |
| Adult loot only at one map spot | Safe base loot spawner and module loot spawner, paired with a map spawner | Yes, for the loot spawner |
| Adult item as a supply pack | Adult type plus a module supply pack datum | No |
| Admin-only test item | Add the adult type to the test crate list | No |

The "safe counterpart in the vendor" entry is not required for an NSFW item.
Add a safe item to base vendor stock only if you also want that safe version
sold in safe builds.

## Testing checklist

Before opening a pull request:

- Compile with `NTF_NSFW` disabled and enabled.
- Confirm the safe fallback exists and has a safe name and description.
- Confirm the adult target exists and still has its adult name and description.
- Load a test map with the module enabled and verify the adult target appears,
  not the safe fallback. A safe object appearing indicates a missing or misspelled
  `nsfw_type_path`.
- Load with the module disabled and verify the safe fallback appears where the
  spawner was placed.
- Verify base maps contain the spawner type and no NSFW-only item type.
- If you changed vending or loot, test the actual machine or loot container with
  the module enabled. Remember that vending subtypes may have their own stock
  lists.
- Optionally add the item to the admin test crate's item list in
  [nsfw_test_crate.dm](code/game/objects/structures/nsfw_test_crate.dm) for quick
  in-game testing.

## Common mistakes

- Defining the spawner only in the module instead of the base build.
- Forgetting to add a new module `.dm` file to the module include list.
- Forgetting the `nsfw_type_path` override, or misspelling it; the spawner then
  quietly uses the safe fallback.
- Referencing a module-only type from base code or a base map.
- Making a safe fallback depend on module assets or module reagents.
- Adding the spawner path to a vending or loot list instead of the real adult
  item path.
- Assuming a vending subtype inherits its parent's edited stock list; it does
  not when it overrides `products`.
- Adding adult items to base random loot lists instead of module-side overrides
  or module-only subtypes.
- Adding an adult behavior override to an ordinary base type that mappers can
  place directly; use an explicit NSFW type and a spawner pair instead.
