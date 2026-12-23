// Mapper-facing spawners for content whose adult version lives in a module.
// Map files reference one of these subtypes; the subtype resolves its target at
// runtime with text2path(), preferring the adult target when it is compiled.
//
// Base spawner subtypes only hold a safe fallback path. The adult module adds
// type-path overrides for its own targets in map_spawner_targets.dm.

/obj/effect/map_spawner
	name = "map content spawner"
	desc = "This should be replaced by a game object during world initialization."
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x2"
	invisibility = INVISIBILITY_ABSTRACT
	resistance_flags = UNACIDABLE
	/// Type path of the safe fallback object.
	var/safe_type_path
	/// Type path of the adult object. Supplied by the adult module when compiled.
	var/nsfw_type_path
	/// Optional per-map overrides applied to the spawned object.
	var/spawn_anchored = null
	var/spawn_pixel_x = null
	var/spawn_pixel_y = null
	var/spawn_layer = null
	var/spawn_dir = null
	var/spawn_name
	var/spawn_desc

/obj/effect/map_spawner/Initialize(mapload)
	. = ..()

	var/spawned_path
	if(nsfw_type_path)
		var/nsfw_path = text2path(nsfw_type_path)
		if(ispath(nsfw_path, /atom))
			spawned_path = nsfw_path
	if(!spawned_path && safe_type_path)
		var/safe_path = text2path(safe_type_path)
		if(ispath(safe_path, /atom))
			spawned_path = safe_path
	if(!spawned_path)
		return INITIALIZE_HINT_QDEL

	var/atom/movable/spawned = new spawned_path(loc)
	if(!spawned)
		return INITIALIZE_HINT_QDEL

	if(!isnull(spawn_anchored))
		spawned.anchored = spawn_anchored
	if(!isnull(spawn_pixel_x))
		spawned.pixel_x = spawn_pixel_x
	if(!isnull(spawn_pixel_y))
		spawned.pixel_y = spawn_pixel_y
	if(!isnull(spawn_layer))
		spawned.layer = spawn_layer
	if(!isnull(spawn_dir))
		spawned.dir = spawn_dir
	if(spawn_name)
		spawned.name = spawn_name
	if(spawn_desc)
		spawned.desc = spawn_desc

	return INITIALIZE_HINT_QDEL

// ----------
// Fluid decals
// ----------

/obj/effect/map_spawner/human_fluid
	name = "human fluid > cum"
	safe_type_path = "/obj/effect/decal/cleanable/blood/splatter/human_fluid"

/obj/effect/map_spawner/human_fluid_alt
	name = "human fluid > pussyjuice"
	safe_type_path = "/obj/effect/decal/cleanable/blood/splatter/human_fluid_alt"

/obj/effect/map_spawner/synthetic_fluid
	name = "synthetic fluid > synthetic cum"
	safe_type_path = "/obj/effect/decal/cleanable/blood/splatter/synthetic_fluid"

/obj/effect/map_spawner/xeno_fluid
	name = "xeno fluid > xeno cum"
	safe_type_path = "/obj/effect/decal/cleanable/blood/splatter/xeno_fluid"

// ----------
// Hypersleep stasis frames
// ----------

/obj/effect/map_spawner/hypersleep
	name = "Hypersleep stasis frame (safe) > Hypersleep stasis frame (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep"

/obj/effect/map_spawner/hypersleep/dark
	name = "Hypersleep stasis frame - dark (safe) > Hypersleep stasis frame - dark (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/dark"

/obj/effect/map_spawner/hypersleep/pilot
	name = "Hypersleep stasis frame - pilot (safe) > Hypersleep stasis frame - pilot (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/pilot"

/obj/effect/map_spawner/hypersleep/captain
	name = "Hypersleep stasis frame - captain (safe) > Hypersleep stasis frame - captain (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/captain"

/obj/effect/map_spawner/hypersleep/sec
	name = "Hypersleep stasis frame - security (safe) > Hypersleep stasis frame - security (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/sec"

/obj/effect/map_spawner/hypersleep/med
	name = "Hypersleep stasis frame - medical (safe) > Hypersleep stasis frame - medical (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/med"

/obj/effect/map_spawner/hypersleep/explo
	name = "Hypersleep stasis frame - exploration (safe) > Hypersleep stasis frame - exploration (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/explo"

/obj/effect/map_spawner/hypersleep/engi
	name = "Hypersleep stasis frame - engineering (safe) > Hypersleep stasis frame - engineering (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/engi"

/obj/effect/map_spawner/hypersleep/indust
	name = "Hypersleep stasis frame - industrial (safe) > Hypersleep stasis frame - industrial (NSFW)"
	safe_type_path = "/obj/structure/bed/chair/hypersleep/indust"

// ----------
// Facehuggers
// ----------

/obj/effect/map_spawner/hugger_medical
	name = "medi-hugger > latching medi-hugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/medical_safe"

/obj/effect/map_spawner/hugger_friendly
	name = "Jamal > latching friendly hugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/friendly_safe"

/obj/effect/map_spawner/hugger_latching
	name = "facehugger > evolved larval facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger"

/obj/effect/map_spawner/hugger_clawer
	name = "clawed hugger > evolved clawed facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/slash"

/obj/effect/map_spawner/hugger_chemical
	name = "chemical hugger > evolved chemical facehugger base"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/chem_injector/safe"

/obj/effect/map_spawner/hugger_evolved_aphrotoxin
	name = "chemical hugger > evolved aphrotoxin facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/chem_injector/safe"

/obj/effect/map_spawner/hugger_aphrotoxin
	name = "chemical hugger > aphrotoxin hugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/chem_injector/safe"

/obj/effect/map_spawner/hugger_ozelomelyn
	name = "ozelomelyn hugger > evolved ozelomelyn facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/chem_injector/ozelomelyn"

/obj/effect/map_spawner/hugger_neurotoxin
	name = "neurotoxin hugger > evolved neurotoxin facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/chem_injector/neuro"

/obj/effect/map_spawner/hugger_acid
	name = "acid hugger > evolved acid facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/acid"

/obj/effect/map_spawner/hugger_resin
	name = "resin hugger > evolved resin facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/resin"

/obj/effect/map_spawner/hugger_tricordrazine
	name = "tricordrazine hugger > evolved tricordrazine facehugger"
	safe_type_path = "/obj/item/clothing/mask/facehugger/combat/chem_injector/tricordrazine"

// ----------
// Clothing
// ----------

/obj/effect/map_spawner/maid
	name = "maid costume > sexy maid costume"
	safe_type_path = "/obj/item/clothing/under/dress/maid_costume"

/obj/effect/map_spawner/panties
	name = "white panties > white panties (adult)"
	safe_type_path = "/obj/item/clothing/under/plain_panties"

/obj/effect/map_spawner/bra
	name = "bra > bra - kinky"
	safe_type_path = "/obj/item/clothing/underwear/bra/bra_safe"

/obj/effect/map_spawner/lingerie
	name = "lingerie > panties - lingerie"
	safe_type_path = "/obj/item/clothing/underwear/undies/female_safe"

/obj/effect/map_spawner/jockstrap
	name = "jockstrap > jockstrap (adult)"
	safe_type_path = "/obj/item/clothing/underwear/undies/male_safe"

// ----------
// Beds, frames, and poles
// ----------

/obj/effect/map_spawner/padded_bed
	name = "padded bed > bdsm bed"
	safe_type_path = "/obj/structure/bed/padded_bed"

/obj/effect/map_spawner/padded_bed_kit
	name = "padded bed kit > bdsm bed kit"
	safe_type_path = "/obj/item/padded_bed_kit"

/obj/effect/map_spawner/padded_bed_construction
	name = "padded bed construction kit > bdsm bed construction kit"
	safe_type_path = "/obj/item/construction_kit_safe/padded_bed"

/obj/effect/map_spawner/x_frame
	name = "x frame > x stand"
	safe_type_path = "/obj/structure/bed/chair/x_frame"

/obj/effect/map_spawner/x_frame_construction
	name = "x frame construction kit > x stand construction kit"
	safe_type_path = "/obj/item/construction_kit_safe/x_frame"

/obj/effect/map_spawner/standing_pole
	name = "standing pole > stripper pole"
	safe_type_path = "/obj/structure/standing_pole"

// ----------
// Resin nest
// ----------

/obj/effect/map_spawner/tentacle_nest
	name = "tentacle nest > tentacle breeding nest"
	safe_type_path = "/obj/structure/bed/nest/tentacle_nest"

// ----------
// Chemical items
// ----------

/obj/effect/map_spawner/gas_grenade
	name = "gas grenade > aphrotoxin gas grenade"
	safe_type_path = "/obj/item/explosive/grenade/smokebomb/safe_gas"

/obj/effect/map_spawner/gas_grenade_box
	name = "gas grenade box > aphrotoxin gas grenade box"
	safe_type_path = "/obj/item/storage/box/visual/grenade/safe_gas"

/obj/effect/map_spawner/pill_bottle
	name = "pill bottle > aphrotoxin pill bottle"
	safe_type_path = "/obj/item/storage/pill_bottle/safe_meds"

// ----------
// Map-variable patch targets
// ----------

/obj/effect/map_spawner/bica
	name = "raspberry flavored cigarette (safe) > raspberry flavored cigarette (aphrotoxin)"
	safe_type_path = "/obj/item/clothing/mask/cigarette/bica/flavored"

/obj/effect/map_spawner/flower_bowl
	name = "flower bowl (safe) > flower bowl (aphrotoxin)"
	safe_type_path = "/obj/item/trash/snack_bowl/flower"

/obj/effect/map_spawner/sinful_poppy
	name = "sinful poppy (safe) > sinful poppy (aphrotoxin)"
	safe_type_path = "/obj/item/reagent_containers/food/snacks/grown/poppy/sinful"

/obj/effect/map_spawner/wine_vintage
	name = "Evolutionist's special vintage (safe) > Evolutionist's special vintage (aphrotoxin)"
	safe_type_path = "/obj/item/reagent_containers/cup/glass/bottle/wine/vintage"

/obj/effect/map_spawner/weapons_rack
	name = "automated Ehrman Military weapons rack (safe) > automated Ehrman Military weapons rack (aphrotoxin stock)"
	safe_type_path = "/obj/machinery/vending/weapon/crash/ehrmans_rack"

/obj/effect/map_spawner/drip_human_fluid
	name = "drips of human fluid > drips of cum"
	safe_type_path = "/obj/effect/decal/cleanable/blood/drip/human_fluid"

// ----------
// Xeno structures and test props
// ----------

/obj/effect/map_spawner/acidwell
	name = "acid well > aphro well"
	safe_type_path = "/obj/structure/xeno/acidwell"

/obj/effect/map_spawner/nsfw_test_crate
	name = "crate > NSFW test crate"
	safe_type_path = "/obj/structure/closet/crate"
