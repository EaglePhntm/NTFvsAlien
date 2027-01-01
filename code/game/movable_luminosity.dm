///Keeps track of the sources of dynamic luminosity and updates our visibility with the highest.
/atom/movable/proc/update_dynamic_luminosity()
	var/highest = 0
	for(var/i in affected_movable_lights)
		if(affected_movable_lights[i] <= highest)
			continue
		highest = affected_movable_lights[i]
	if(highest == affecting_dynamic_lumi)
		return
	luminosity -= affecting_dynamic_lumi
	affecting_dynamic_lumi = highest
	luminosity += affecting_dynamic_lumi


///Helper to change several lighting overlay settings.
/atom/movable/proc/set_light_range_power_color(range, power, color)
	set_light_range(range)
	set_light_power(power)
	set_light_color(color)

///Whether lights worn or held by `inside`, a mob in our contents, shine out of us.
/atom/movable/proc/shows_light_of(mob/inside)
	return FALSE

///Makes the component that shines the first time we're lit.
/atom/movable/set_light_on(new_value)
	if(new_value && !light_on && light_system == MOVABLE_LIGHT && !GetComponent(/datum/component/overlay_lighting))
		AddComponent(/datum/component/overlay_lighting)
	return ..()
