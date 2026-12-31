/datum/keybinding/human/unique_action_under
	hotkey_keys = list("ShiftSpace")
	name = "unique_action_under"
	full_name = "Perform underrail unique action"
	keybind_signal = COMSIG_KB_UNIQUEACTION_UNDER

/datum/preferences/load_preferences()
	. = ..()
	if(!.)
		return
	restore_underrail_keybind()

///The underrail unique action was missing from the game for a while, which wiped it from saved keybindings.
///Gives its default key back once per player, unless they already have it bound or use that key for something else.
/datum/preferences/proc/restore_underrail_keybind()
	var/savefile/save = new /savefile(path)
	if(!save)
		return
	save.cd = "/"
	var/already_restored
	READ_FILE(save["underrail_keybind_restored"], already_restored)
	if(already_restored)
		return
	WRITE_FILE(save["underrail_keybind_restored"], TRUE)
	for(var/key in key_bindings)
		if("unique_action_under" in key_bindings[key])
			return
	if(length(key_bindings["ShiftSpace"]))
		return
	key_bindings["ShiftSpace"] = list("unique_action_under")
	WRITE_FILE(save["key_bindings"], key_bindings)
