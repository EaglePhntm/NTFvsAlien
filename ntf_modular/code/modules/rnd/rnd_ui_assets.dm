/**
 * Pictures of what each design builds, for the lathe lists (shown like Eris's R&D console).
 * Sprite names are the designs' hashed `icon_key`s; every design is in the sheet, rolled or not,
 * so the sheet says nothing about this round's hidden techs.
 */
/datum/asset/spritesheet/rnd_designs
	name = "rnddesigns"

/datum/asset/spritesheet/rnd_designs/create_spritesheets()
	var/datum/rnd_registry/registry = get_rnd_registry()
	for(var/id in registry.designs)
		var/datum/rnd_design/design = registry.designs[id]
		var/obj/built = design.build_path
		if(!design.icon_key || !ispath(built, /obj))
			continue
		var/icon_file = initial(built.icon_preview) || initial(built.icon)
		var/icon_state = initial(built.icon_state_preview) || initial(built.icon_state)
		if(!icon_file || !icon_exists(icon_file, icon_state))
			continue
		Insert(design.icon_key, icon(icon_file, icon_state, SOUTH))

/// All pictures at 32x32, so the UI needs one size class.
/datum/asset/spritesheet/rnd_designs/ModifyInserted(icon/pre_asset)
	if(pre_asset.Width() != 32 || pre_asset.Height() != 32)
		pre_asset.Scale(32, 32)
	return pre_asset

/obj/machinery/computer/rnd_console/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/spritesheet/rnd_designs))

/obj/machinery/rnd/production/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/spritesheet/rnd_designs))
