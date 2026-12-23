// Serve the opt-in TGUI bundle that contains the adult interfaces. The base
// asset datum is left untouched; when this module is compiled it overrides the
// asset registration for the same asset name.
/datum/asset/simple/tgui/register()
	assets = list(
		"tgui.bundle.js" = file("modular_ntf_nsfw/tgui/public/tgui.bundle.js"),
		"tgui.bundle.css" = file("modular_ntf_nsfw/tgui/public/tgui.bundle.css"),
	)
	keep_local_name = TRUE
	return ..()

/datum/asset/simple/tgui_panel/register()
	assets = list(
		"tgui-panel.bundle.js" = file("modular_ntf_nsfw/tgui/public/tgui-panel.bundle.js"),
		"tgui-panel.bundle.css" = file("modular_ntf_nsfw/tgui/public/tgui-panel.bundle.css"),
	)
	keep_local_name = TRUE
	return ..()
