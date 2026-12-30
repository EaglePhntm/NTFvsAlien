/// ckey -> slot number as text -> saved record. Slots are text because a numeric key would be a list index.
GLOBAL_LIST_EMPTY(humanity_records)
/// Whether the records file has been read yet this round.
GLOBAL_VAR_INIT(humanity_records_loaded, FALSE)
/// world.time the records file was last written.
GLOBAL_VAR_INIT(humanity_records_written, 0)
/// "ckey-slot" -> the [/datum/humanity] currently saving to that character.
GLOBAL_LIST_EMPTY(humanity_active)
/// "ckey-slot" -> TRUE once that character has had this round's joining humanity.
GLOBAL_LIST_EMPTY(humanity_join_granted)
/// "ckey-slot" -> TRUE while that character is in cryo, so rejoining as them gives their cybernetics back.
GLOBAL_LIST_EMPTY(humanity_in_cryo)

/// Rolls the therapy dice, also used for the humanity everyone gains on joining.
/proc/roll_humanity_dice()
	. = 0
	for(var/i in 1 to HUMANITY_THERAPY_DICE)
		. += rand(1, HUMANITY_THERAPY_SIDES)

/// Reads the records file, once.
/proc/load_humanity_records()
	if(GLOB.humanity_records_loaded)
		return
	GLOB.humanity_records_loaded = TRUE
	var/record_file = file(HUMANITY_RECORD_FILE)
	if(!fexists(record_file))
		return
	var/list/decoded = json_decode(file2text(record_file))
	if(islist(decoded))
		GLOB.humanity_records = decoded

/// Writes every record out, at most once per HUMANITY_SAVE_INTERVAL unless forced.
/proc/save_humanity_records(force = FALSE)
	if(!force && world.time < GLOB.humanity_records_written + HUMANITY_SAVE_INTERVAL)
		return
	load_humanity_records() // Never write over a file we haven't read.
	GLOB.humanity_records_written = world.time
	var/record_file = file(HUMANITY_RECORD_FILE)
	fdel(record_file)
	WRITE_FILE(record_file, json_encode(GLOB.humanity_records))

/// The saved record of one character slot, or null.
/proc/get_humanity_record(record_ckey, slot)
	load_humanity_records()
	var/list/player_records = GLOB.humanity_records[record_ckey]
	if(!islist(player_records))
		return null
	return player_records["[slot]"]

/// Forgets a character slot, so a new character made in it starts fresh.
/proc/erase_humanity_record(record_ckey, slot)
	load_humanity_records()
	var/datum/humanity/active = GLOB.humanity_active["[record_ckey]-[slot]"]
	active?.stop_saving()
	var/list/player_records = GLOB.humanity_records[record_ckey]
	if(islist(player_records))
		player_records -= "[slot]"
	save_humanity_records(TRUE)

/**
 * Ties this body to a player's character slot: puts back its cybernetics and humanity, then
 * grants the humanity every character gets for joining, once a round.
 *
 * Someone who died and came back in a new body gets no cybernetics: the old body has them.
 */
/datum/humanity/proc/load_for(owner_ckey, slot)
	if(!owner_ckey || !slot || QDELETED(owner))
		return
	var/active_key = "[owner_ckey]-[slot]"
	var/datum/humanity/previous = GLOB.humanity_active[active_key]
	if(previous && previous != src) // Respawned: carry on from the old body, which stops saving.
		previous.store_record()
		previous.stop_saving()
	var/list/record = get_humanity_record(owner_ckey, slot)
	var/new_body = GLOB.humanity_join_granted[active_key] && !GLOB.humanity_in_cryo[active_key]
	GLOB.humanity_in_cryo -= active_key
	if(islist(record))
		for(var/cyber_path in (new_body ? list() : record["cybernetics"]))
			var/actual_path = text2path(cyber_path)
			if(!ispath(actual_path, /obj/item/implant/cybernetic))
				continue
			var/obj/item/implant/cybernetic/cyber = new actual_path(owner)
			if(!cyber.install_into(owner))
				qdel(cyber)
		last_therapy = record["last_therapy"] || 0
	recalculate_maximum(TRUE)
	if(islist(record))
		current = min(record["humanity"], maximum)
	saved_ckey = owner_ckey
	saved_slot = "[slot]"
	GLOB.humanity_active[active_key] = src
	if(!GLOB.humanity_join_granted[active_key])
		GLOB.humanity_join_granted[active_key] = TRUE
		adjust(roll_humanity_dice(), TRUE)
	update_state(TRUE)
	briefing_due = TRUE // The player isn't in the body yet, so process() tells them.
	store_record()

/// Copies this character's state into the records, ready for the next write.
/datum/humanity/proc/store_record()
	if(!saved_ckey || !owner)
		return
	load_humanity_records()
	var/list/installed = list()
	for(var/datum/limb/limb AS in owner.limbs)
		for(var/obj/item/implant/cybernetic/cyber in limb.implants)
			installed += "[cyber.type]"
	var/list/player_records = GLOB.humanity_records[saved_ckey]
	if(!islist(player_records))
		player_records = list()
		GLOB.humanity_records[saved_ckey] = player_records
	player_records[saved_slot] = list("humanity" = current, "cybernetics" = installed, "last_therapy" = last_therapy)
	dirty = FALSE

/// Cuts this body loose from its character slot.
/datum/humanity/proc/stop_saving()
	if(!saved_ckey)
		return
	GLOB.humanity_active -= "[saved_ckey]-[saved_slot]"
	saved_ckey = null
	saved_slot = null

/**
 * Files this character away as their body leaves the round. Their cybernetics go with them instead
 * of into cryo storage, where someone else could pick up a copy.
 */
/datum/humanity/proc/leave_round()
	if(!saved_ckey || QDELETED(owner))
		return
	store_record()
	if(owner.stat != DEAD)
		GLOB.humanity_in_cryo["[saved_ckey]-[saved_slot]"] = TRUE
	stop_saving()
	for(var/datum/limb/limb AS in owner.limbs)
		for(var/obj/item/implant/cybernetic/cyber in limb.implants.Copy())
			qdel(cyber)

/mob/living/carbon/human/despawn()
	humanity?.leave_round()
	return ..()

/// Moves our cybernetics into `old_body`. Recloning leaves that behind, so it keeps them.
/mob/living/carbon/human/proc/leave_cybernetics_in(mob/living/carbon/human/old_body)
	if(!ishuman(old_body))
		return
	for(var/datum/limb/limb AS in limbs)
		for(var/obj/item/implant/cybernetic/cyber in limb.implants.Copy())
			cyber.unembed_ourself()
			cyber.install_into(old_body, limb.name) // If it won't go in, it's left on the floor beside them.
	humanity?.store_record()

/**
 * Loads the character a player joined with. The body has no key yet, so the player is read
 * from the lobby mob. Bodies handed out any other way aren't one of the player's characters.
 */
/datum/job/after_spawn(mob/living/L, mob/M, latejoin = FALSE)
	. = ..()
	if(!ishuman(L) || !isnewplayer(M))
		return
	var/mob/living/carbon/human/spawned = L
	var/datum/preferences/prefs = GLOB.preferences_datums[M.ckey]
	spawned.humanity?.load_for(M.ckey, prefs?.default_slot)

/datum/preferences/delete_character(slot)
	. = ..()
	if(. && parent)
		erase_humanity_record(parent.ckey, default_slot) // The parent proc selects the deleted slot.

/datum/controller/subsystem/persistence/CollectData()
	. = ..()
	for(var/active_key in GLOB.humanity_active)
		var/datum/humanity/active = GLOB.humanity_active[active_key]
		active.store_record()
	save_humanity_records(TRUE)
