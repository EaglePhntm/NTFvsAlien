// NTF EDIT: these three open TGUI windows now, see ntf_modular/code/modules/admin/windows.
// "Player Panel Extended" is gone: the one Player Panel has everything both of them had.
ADMIN_VERB(player_panel, R_ADMIN, "Player Panel", "Everyone who connected this round, and what you can do to them", ADMIN_CATEGORY_MAIN)
	user.holder.get_admin_window(/datum/admin_window/player_overview).show()
	log_admin("[key_name(user)] opened the player panel.")

ADMIN_VERB_ONLY_CONTEXT_MENU(show_player_panel, R_ADMIN, "Show Player Panel", mob/M in world)
	if(!istype(M))
		return
	user.holder.open_mob_window(/datum/admin_window/player/panel, M)
	log_admin("[key_name(user)] opened the player panel of [key_name(M)].")
