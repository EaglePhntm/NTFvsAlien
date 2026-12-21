# NSFW module contribution guide

This guide is for adding adult items without breaking the normal build. General
repository code, build, and mapping rules are in the root
[CONTRIBUTING.md](../CONTRIBUTING.md).

## Rules that matter

- The base build must compile, load maps, and run with `NTF_NSFW` disabled. Base
  code, base maps, base vending lists, and base loot lists must never reference
  an NSFW-only type path.
- Keep adult content in the module with its original NSFW name, description,
  and behavior. Safe fallback types live in the base build and use safe names
  and descriptions.
- Map files reference `/obj/effect/map_spawner/<pair>` types, never adult target
  types. StrongDMM and other SpacemanDMM-based mapping tools skip the NSFW
  module when `SPACEMAN_DMM` is defined, so raw NSFW types do not appear in the
  mapping list.
- A new `.dm` file in the module must be added to the module include list in
  [zz_nsfw_module_includes.dm](../ntf_modular/zz_nsfw_module_includes.dm). DM
  does not discover files automatically.
- A map spawner only handles fixed map placement. Vending stock, random loot,
  loot boxes, and supply packs are separate acquisition systems.

## Adding a custom NSFW item

### 1. Define the adult item

Add the type in the NSFW module:

```dm
/obj/item/pink_thing
	name = "pink thing"
	desc = "An adult item description."
```

Adult-only icons and assets can live in module files. Do not reference a new
adult type from base code or a base map.

### 2. Choose how it is obtained

You can use one or more of these routes. A map placement needs a safe/adult
pair; a vendor or loot-only item usually does not.

| Route | What you need |
|---|---|
| Fixed map placement | Safe fallback, base map spawner, module target override, and the spawner placed in the map |
| Vending machine | The adult item added to the machine's module `products` list |
| Loot | The adult item added to the relevant module loot list or supply pack |

If an item is only sold by a vendor or only appears in loot, do not make a map
spawner for it. A safe item in a vendor or loot list is also not required; add
one only if you want that safe version available in safe builds. Pick only the
routes you need; the sections below are not all mandatory.

### 3. Map placement (if needed)

For a map-placed item, make these edits:

1. Add a safe fallback in the base build. Use an existing base type when it
   fits, or add a safe type to
   [map_spawner_safe_content.dm](../code/game/objects/effects/map_spawner_safe_content.dm).
2. Add a base spawner subtype in
   [map_spawner.dm](../code/game/objects/effects/map_spawner.dm).
3. Add the matching adult target in
   [map_spawner_targets.dm](code/game/objects/effects/map_spawner_targets.dm).
4. Place the **spawner** in the map, usually in StrongDMM. The raw NSFW target
   will not be selectable there; only the base spawner is.

The pair looks like this (the `pink_thing` names are examples):

```dm
// In the base build: a safe fallback and spawner.
/obj/item/pink_thing_safe
	name = "pink thing"
	desc = "A non-adult pink item."

/obj/effect/map_spawner/pink_thing
	name = "pink thing > pink thing (adult)"
	safe_type_path = "/obj/item/pink_thing_safe"

// In the NSFW module: the adult target for that spawner.
/obj/effect/map_spawner/pink_thing
	nsfw_type_path = "/obj/item/pink_thing"
```

The target paths are strings resolved with `text2path()`. A typo is not a
compile error; the spawner quietly uses the safe fallback instead. Verify that
the adult target appears with `NTF_NSFW` enabled.

Also note:

- The safe fallback must work without the module: it cannot use module-only
  icons, reagents, or type paths.
- The spawner subtype must exist in the base build; do not define it only in the
  module.
- Existing pairs such as `hugger_medical`, `padded_bed`, and `standing_pole` are
  good templates.
- If the adult item lives in a new module `.dm` file, add that file to the
  module include list.

### 4. Vending machines (if needed)

A vending machine's stock is not a map spawner. Add the adult item directly to
the relevant machine's product list in
[adult_vending_products.dm](code/game/objects/machinery/vending/adult_vending_products.dm):

```dm
// Inside that machine's existing products list.
/obj/item/pink_thing = 3,
```

The value is the starting stock count; the module stock lists also use `-1` for
unlimited stock. Add a matching `prices` entry if the vendor charges for items.

Vending subtypes that define their own `products` list do not inherit the
parent's edited stock. Update each machine subtype the item should appear in.

For a single map's vending machine with different stock, define a module-only
vending subtype and make a safe/adult map-spawner pair for the machine. The
Ehrman rack in
[map_patch_targets.dm](code/game/objects/effects/map_patch_targets.dm) is the
existing example. Do not put a map-spawner type in a vending product list; the
list must contain the real item type.

### 5. Loot (if needed)

There is no generic NSFW loot registration hook. Add the adult item to the
specific system that should drop it:

- **Random spawners:** add the item to a module override or module-only subtype's
  `loot` list ([random.dm](../code/game/objects/effects/spawners/random/random.dm)),
  or to `option_list` for a `random_set`
  ([random_set.dm](../code/game/objects/effects/spawners/random/random_set.dm)).
  For a map-specific loot spot, pair a safe base spawner with a module-only
  spawner using a map spawner.
- **Loot boxes:** add the item to one of the tier lists in
  [loot_box.dm](../code/game/objects/items/loot_box.dm) in a module subtype or
  override.
- **Supply packs:** add a supply pack datum with the item in `contains`, as in
  [aphrotoxin_packs.dm](code/modules/reqs/supplypacks/aphrotoxin_packs.dm). This
  is the simplest acquisition route.
- **Other systems:** campaign loot tables and any other special systems use
  their own lists; add the item where that system expects loot.

Do not put an NSFW-only type in a base loot list. A map spawner is only needed
when the loot object itself is placed on a map and should differ between builds.

## Facehuggers

Do not add adult behavior to the ordinary base
`/obj/item/clothing/mask/facehugger` hierarchy. That makes plain object-tree
entries behave differently from their names and makes map mistakes easy. Adult
behavior belongs on the explicit
`/obj/item/clothing/mask/facehugger/latching` hierarchy; base facehugger and
combat hugger types stay safe. Give new NSFW-only huggers their own spawner
pairs.

## Testing

Before opening a pull request:

- Compile with `NTF_NSFW` disabled and enabled.
- Check the adult target exists and keeps its adult name and description, and
  the safe fallback exists with a safe name and description.
- Load a map with the module enabled and confirm the adult target appears; a
  safe object appearing means the target path is missing or misspelled.
- Load with the module disabled and confirm the safe fallback appears.
- Confirm base maps contain the spawner type and no NSFW-only item type.
- If you changed vending or loot, test the actual machine or container with the
  module enabled.
- Optionally add the item to the admin test crate in
  [nsfw_test_crate.dm](code/game/objects/structures/nsfw_test_crate.dm) for
  quick in-game testing.

## Common mistakes

- Defining a map spawner only in the module instead of the base build.
- Forgetting to add a new module `.dm` file to the include list.
- Forgetting the `nsfw_type_path` override or misspelling it, causing a silent
  fallback to the safe item.
- Putting an NSFW-only type in a base map, base vending list, or base loot list.
- Making a safe fallback depend on module assets or reagents.
- Adding a spawner type to a vending or loot list instead of the actual item.
- Assuming a vending subtype inherits its parent's edited stock.
