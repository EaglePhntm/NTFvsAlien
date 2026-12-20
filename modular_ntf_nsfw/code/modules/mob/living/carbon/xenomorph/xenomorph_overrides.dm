// Adult xeno ability/gas integration restored from the original base implementation.

/mob/living/carbon/xenomorph/update_ammo_glow()
	var/current_ammo = corrosive_ammo + neurotoxin_ammo + aphro_ammo
	var/ammo_glow = BOILER_LUMINOSITY_AMMO * current_ammo
	var/glow = CEILING(BOILER_LUMINOSITY_BASE + ammo_glow, 1)
	var/color = BOILER_LUMINOSITY_BASE_COLOR
	if(current_ammo)
		var/ammo_color = BlendRGB(BOILER_LUMINOSITY_AMMO_CORROSIVE_COLOR, BOILER_LUMINOSITY_AMMO_NEUROTOXIN_COLOR, neurotoxin_ammo / current_ammo)
		color = BlendRGB(color, ammo_color, (ammo_glow * 2) / glow)
	if(!glob_luminosity_slowing && current_ammo > glob_luminosity_threshold)
		set_light_on(TRUE)
		set_light_range_power_color(glow, 4, color) //
		return
	remove_movespeed_modifier(MOVESPEED_ID_BOILER_GLOB_GLOW)
	var/excess_globs = current_ammo - glob_luminosity_threshold
	if(glob_luminosity_slowing && excess_globs > 0)
		add_movespeed_modifier(MOVESPEED_ID_BOILER_GLOB_GLOW, TRUE, 0, NONE, TRUE, excess_globs * glob_luminosity_slowing)
	// Light from being on fire is not from us, but from an overlay attached to us. Therefore, we don't need to worry about it.
	set_light_range_power_color(0, 0)
	set_light_on(FALSE)

/// Gives the xeno hive abilities from the hive's ability list

