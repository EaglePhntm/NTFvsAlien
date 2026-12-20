// Adult-only map content. The base maps are kept free of module-only objects and
// adult map vars; the original content is restored here while the map is loading,
// before map atoms are initialized.

/datum/parsed_map/load(x_offset = 0, y_offset = 0, z_offset = 0, crop_map = FALSE, no_changeturf = FALSE, x_lower = -INFINITY, x_upper = INFINITY, y_lower = -INFINITY, y_upper = INFINITY, z_lower = -INFINITY, z_upper = INFINITY, place_on_top = FALSE, new_z = FALSE)
	. = ..()
	if(.)
		nsfw_inject_map_content(src, x_offset, y_offset, z_offset)
	return .

/proc/nsfw_map_path_key(path)
	var/clean = replacetext(path, "\\", "/")
	if(copytext(clean, 1, 3) == "./")
		clean = copytext(clean, 3)
	return clean

/proc/nsfw_copy_map_value(value)
	if(islist(value))
		var/list/copied = list()
		for(var/key in value)
			copied[nsfw_copy_map_value(key)] = nsfw_copy_map_value(value[key])
		return copied
	return value

/proc/nsfw_find_map_target(turf/T, typepath, list/selectors)
	var/list/candidates = list()
	for(var/atom/A in T)
		if(A.type == typepath)
			candidates += A
	if(!length(candidates))
		return null
	if(length(candidates) == 1)
		return candidates[1]
	var/list/filtered = list()
	for(var/atom/A in candidates)
		var/matches = TRUE
		for(var/varname in selectors)
			if(A.vars[varname] != selectors[varname])
				matches = FALSE
				break
		if(matches)
			filtered += A
	if(length(filtered))
		return filtered[1]
	return null

/proc/nsfw_apply_map_records(list/records, list/bounds, x_offset, y_offset, z_offset)
	for(var/record in records)
		var/list/coords = record[1]
		var/list/additions = record[2]
		var/list/patches = record[3]
		for(var/coord in coords)
			var/world_x = x_offset + coord[1] - 1
			var/world_y = y_offset + coord[2] - 1
			var/world_z = z_offset + coord[3] - 1
			if(world_x < bounds[MAP_MINX] || world_x > bounds[MAP_MAXX] || world_y < bounds[MAP_MINY] || world_y > bounds[MAP_MAXY] || world_z < bounds[MAP_MINZ] || world_z > bounds[MAP_MAXZ])
				continue
			var/turf/T = locate(world_x, world_y, world_z)
			if(!T)
				continue

			for(var/patch in patches)
				var/typepath = patch[1]
				var/list/selectors = patch[2]
				var/list/vars = patch[3]
				var/atom/target = nsfw_find_map_target(T, typepath, selectors)
				if(!target)
					continue
				for(var/varname in vars)
					target.vars[varname] = nsfw_copy_map_value(vars[varname])

			for(var/addition in additions)
				var/typepath = addition[1]
				var/list/vars = addition[2]
				var/atom/A = new typepath(T)
				if(!A)
					continue
				for(var/varname in vars)
					A.vars[varname] = nsfw_copy_map_value(vars[varname])

/proc/nsfw_inject_map_content(datum/parsed_map/map, x_offset, y_offset, z_offset)
	if(!map || !map.original_path || !GLOB.nsfw_map_content)
		return
	var/list/records = GLOB.nsfw_map_content[nsfw_map_path_key(map.original_path)]
	if(!length(records) || !map.bounds)
		return

	var/was_loading = SSatoms.initialized_changed > 0
	if(!was_loading)
		SSatoms.map_loader_begin()
	nsfw_apply_map_records(records, map.bounds, x_offset, y_offset, z_offset)
	if(!was_loading)
		SSatoms.map_loader_stop()

// Admin_Level is compiled into the world rather than loaded through parsed_map.
// Restore its adult decals once the base map has finished atom initialization.
GLOBAL_VAR_INIT(nsfw_admin_level_injected, FALSE)

/proc/nsfw_inject_compiled_admin_level()
	if(GLOB.nsfw_admin_level_injected || !GLOB.nsfw_map_content)
		return
	var/list/records = GLOB.nsfw_map_content["_maps/map_files/generic/Admin_Level.dmm"]
	if(!length(records))
		return
	GLOB.nsfw_admin_level_injected = TRUE
	nsfw_apply_map_records(records, list(1, 1, 1, world.maxx, world.maxy, world.maxz), 1, 1, 1)
