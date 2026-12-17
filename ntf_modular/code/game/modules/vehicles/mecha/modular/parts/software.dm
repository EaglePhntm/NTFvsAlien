/// Exosuit control module. Goes in the sensors (or the chassis: see chassis/var/software) and holds
/// up to two software boards.
/obj/item/mech_software_module
	name = "exosuit control module"
	desc = "A clump of circuitry and software chip docks, used to program exosuits."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "control"
	w_class = WEIGHT_CLASS_SMALL
	/// Software classes from all installed boards.
	var/list/installed_software = list()
	var/max_boards = 2

/obj/item/mech_software_module/examine(mob/user)
	. = ..()
	var/count = length(get_boards())
	. += span_notice("It has [max_boards - count] empty slot\s out of [max_boards].")
	for(var/program in installed_software)
		. += span_notice("Loaded: [program].")

/obj/item/mech_software_module/proc/get_boards()
	. = list()
	for(var/obj/item/mech_software_board/board in contents)
		. += board

/// Loads a board. Returns TRUE on success.
/obj/item/mech_software_module/proc/install_board(obj/item/mech_software_board/board, mob/user)
	if(length(get_boards() - board) >= max_boards)
		if(user)
			to_chat(user, span_warning("[src] can only hold [max_boards] software boards."))
		return FALSE
	if(user)
		if(!user.transferItemToLoc(board, src))
			return FALSE
		to_chat(user, span_notice("You load [board] into [src]'s memory."))
	else
		board.forceMove(src)
	update_software()
	return TRUE

/obj/item/mech_software_module/proc/update_software()
	installed_software = list()
	for(var/obj/item/mech_software_board/board as anything in get_boards())
		installed_software |= board.contains_software
	var/obj/item/mech_part/holder = loc
	if(istype(holder))
		holder.owner?.refresh_parts()

/obj/item/mech_software_module/attackby(obj/item/tool, mob/user, params)
	if(istype(tool, /obj/item/mech_software_board))
		install_board(tool, user)
		return TRUE
	return ..()

/obj/item/mech_software_module/screwdriver_act(mob/living/user, obj/item/tool)
	. = TRUE
	var/list/boards = get_boards()
	if(!length(boards))
		to_chat(user, span_warning("There are no boards in [src]."))
		return
	var/obj/item/mech_software_board/board = length(boards) == 1 ? boards[1] : modular_mech_pick(user, src, boards)
	if(!board || !(board in contents) || !user.modular_mech_can_reach(src))
		return
	tool.play_tool_sound(src)
	board.forceMove(drop_location())
	user.put_in_hands(board)
	to_chat(user, span_notice("You remove [board] from [src]."))
	update_software()

/// Exosuit software board. Unlocks a class of exosuit equipment.
/obj/item/mech_software_board
	name = "exosuit software template"
	desc = "A software board for exosuit control modules."
	icon = 'icons/obj/items/circuitboards.dmi'
	icon_state = "std_mod"
	w_class = WEIGHT_CLASS_SMALL
	/// Software classes this board provides.
	var/list/contains_software = list()

/obj/item/mech_software_board/utility
	name = "exosuit software (utility systems)"
	icon_state = "mcontroller"
	contains_software = list(MECH_SOFTWARE_UTILITY)

/obj/item/mech_software_board/engineering
	name = "exosuit software (engineering systems)"
	contains_software = list(MECH_SOFTWARE_ENGINEERING)

/obj/item/mech_software_board/medical
	name = "exosuit software (medical systems)"
	icon_state = "mcontroller"
	contains_software = list(MECH_SOFTWARE_MEDICAL)

/obj/item/mech_software_board/weapons
	name = "exosuit software (basic weapon systems)"
	icon_state = "mainboard"
	contains_software = list(MECH_SOFTWARE_WEAPONS)
