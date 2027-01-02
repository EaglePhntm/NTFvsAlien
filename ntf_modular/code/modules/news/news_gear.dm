/*
 * Live television. A broadcast camera films whatever is around it, and microphones pick up what is said near them.
 * Both reach every TV: pocket TVs, wall TVs and the old wooden ones. The sound has a frequency of its own that needs no telecomms.
 * The camera and microphone are based on tgstation's, whose icons are CC BY-SA 3.0 (https://github.com/tgstation/tgstation).
 */

/// The camera network of everything that's on TV.
#define NEWS_NETWORK "news"
/// How long there is between two "is now live" messages of the same camera.
#define LIVE_MESSAGE_COOLDOWN (30 SECONDS)

/// Sent when a channel starts or ends: (channel name, is live, whether to say so)
#define COMSIG_GLOB_NEWS_CHANNEL "!news_channel"

/// Cameras that are live: their names, for telling whether there's anything on.
GLOBAL_LIST_EMPTY(live_broadcasts)

/obj/item/radio/news
	name = "news radio"
	desc = "It's part of something else."
	frequency = FREQ_NEWS
	freerange = TRUE
	freqlock = TRUE

// These have no settings to change.
/obj/item/radio/news/interact(mob/user)
	return FALSE

/obj/item/radio/news/Topic(href, href_list)
	return TRUE

/obj/item/radio/news/speaker
	name = "TV speaker"

/obj/item/radio/news/microphone
	name = "microphone"
	broadcasting = TRUE
	should_be_broadcasting = TRUE
	listening = FALSE
	should_be_listening = FALSE

/obj/item/radio/news/microphone/Hear(message, atom/movable/speaker, message_language, raw_message, radio_freq, list/spans, message_mode)
	if(istype(speaker, /obj/item/hud_tablet/pocket_tv) || istype(speaker, /obj/machinery/computer/security)) // TVs announcing a broadcast.
		return FALSE
	. = ..()
	// Other radios only pick up someone who holds them if they speak into them on purpose. That's what holding a microphone is.
	if(. || radio_freq || !broadcasting || loc != speaker)
		return
	if(message_mode == MODE_WHISPER || message_mode == MODE_WHISPER_CRIT)
		raw_message = stars(raw_message)
	talk_into(speaker, raw_message, , spans, language = message_language)
	return TRUE

/// Goes straight to every TV, on any level.
/obj/item/radio/news/microphone/talk_into_impl(atom/movable/talking_movable, message, channel, list/spans, datum/language/language, list/message_mods)
	if(!on || !message || !talking_movable?.IsVocal())
		return
	// The camera and a microphone often hear the same thing.
	var/static/last_line
	var/static/last_line_time
	var/line = "[REF(talking_movable)][message]"
	if(line == last_line && world.time < last_line_time + 1 SECONDS)
		return
	last_line = line
	last_line_time = world.time
	var/atom/movable/virtualspeaker/voice = new(null, talking_movable, src)
	var/datum/signal/subspace/vocal/signal = new(src, frequency, voice, language, message, spans)
	signal.data["compression"] = 0
	signal.transmission_method = TRANSMISSION_RADIO
	signal.levels = list(RADIO_NO_Z_LEVEL_RESTRICTION)
	signal.broadcast()

/obj/item/radio/news/microphone/stick
	desc = "A microphone with a wireless link to every TV. Hold it near whoever is talking."
	icon = 'ntf_modular/icons/news.dmi'
	icon_state = "microphone"
	worn_icon_state = "microphone"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/news_inhand_left.dmi',
		slot_r_hand_str = 'ntf_modular/icons/news_inhand_right.dmi',
	)
	canhear_range = 2
	broadcasting = FALSE
	should_be_broadcasting = FALSE

/obj/item/radio/news/microphone/stick/examine(mob/user)
	. = ..()
	. += span_notice("It's switched [broadcasting ? "on" : "off"]. Use it in your hand to change that.")

/obj/item/radio/news/microphone/stick/attack_self(mob/user)
	set_broadcasting(!broadcasting)
	balloon_alert(user, "microphone [broadcasting ? "on" : "off"]")
	playsound(src, 'sound/machines/click.ogg', 15, TRUE)

/obj/item/broadcast_camera
	name = "broadcast camera"
	desc = "A large camera that sends its picture and sound to every TV."
	icon = 'ntf_modular/icons/news.dmi'
	icon_state = "broadcast_cam0"
	base_icon_state = "broadcast_cam"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/news_inhand_left.dmi',
		slot_r_hand_str = 'ntf_modular/icons/news_inhand_right.dmi',
	)
	force = 8
	throwforce = 12
	w_class = WEIGHT_CLASS_NORMAL
	light_system = MOVABLE_LIGHT
	light_color = COLOR_SOFT_RED
	light_range = 1
	light_power = 0.3
	light_on = FALSE
	/// Already made safe to print.
	var/channel_name = "9T News"
	/// What TVs call it while it's live. It has a number if another camera uses the same name.
	var/live_name
	var/microphone_on = TRUE
	/// These two only exist while it's live. The camera is inside whoever holds this, as cameras don't work inside items.
	var/obj/machinery/camera/news/lens
	var/obj/item/radio/news/microphone/microphone
	var/mob/living/carbon/operator
	COOLDOWN_DECLARE(live_message)

/obj/item/broadcast_camera/Destroy()
	stop_filming()
	return ..()

/obj/item/broadcast_camera/examine(mob/user)
	. = ..()
	. += span_notice("The channel is called <b>[channel_name]</b>. Its microphone is <b>[microphone_on ? "on" : "off"]</b>.")
	. += span_notice("Use it in your hand to [lens ? "stop filming" : "go live"]. Right-click it for a new channel name, Alt-click it for the microphone.")

/obj/item/broadcast_camera/update_icon_state()
	. = ..()
	icon_state = "[base_icon_state][lens ? 1 : 0]"

/obj/item/broadcast_camera/attack_self(mob/living/user)
	. = ..()
	if(lens)
		stop_filming()
	else
		start_filming(user)

/obj/item/broadcast_camera/proc/start_filming(mob/living/carbon/user)
	if(lens || !iscarbon(user) || loc != user)
		return FALSE
	operator = user
	lens = new(user)
	live_name = channel_name
	var/number = 1
	while(is_name_live(live_name))
		live_name = "[channel_name] [++number]"
	lens.c_tag = html_decode(live_name)
	microphone = new(src)
	microphone.set_broadcasting(microphone_on)
	GLOB.live_broadcasts[src] = live_name
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_operator_moved))
	on_operator_moved()
	set_light_on(TRUE)
	update_appearance(UPDATE_ICON)
	user.update_inv_l_hand()
	user.update_inv_r_hand()
	playsound(src, 'sound/machines/terminal_on.ogg', 20, FALSE)
	balloon_alert_to_viewers("live!")
	var/tell_viewers = COOLDOWN_FINISHED(src, live_message)
	if(tell_viewers)
		COOLDOWN_START(src, live_message, LIVE_MESSAGE_COOLDOWN)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_NEWS_CHANNEL, live_name, TRUE, tell_viewers)
	log_game("[key_name(user)] started the broadcast \"[live_name]\" at [AREACOORD(user)].")
	return TRUE

/obj/item/broadcast_camera/proc/is_name_live(name)
	for(var/camera in GLOB.live_broadcasts)
		if(GLOB.live_broadcasts[camera] == name)
			return TRUE
	return FALSE

/obj/item/broadcast_camera/proc/stop_filming()
	if(!lens)
		return
	GLOB.live_broadcasts -= src
	if(operator)
		UnregisterSignal(operator, COMSIG_MOVABLE_MOVED)
	QDEL_NULL(lens)
	QDEL_NULL(microphone)
	set_light_on(FALSE)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_NEWS_CHANNEL, live_name, FALSE, FALSE)
	if(!QDELETED(src))
		update_appearance(UPDATE_ICON)
		operator?.update_inv_l_hand()
		operator?.update_inv_r_hand()
		playsound(src, 'sound/machines/terminal_off.ogg', 20, FALSE)
		balloon_alert_to_viewers("offline")
	operator = null

/obj/item/broadcast_camera/proc/on_operator_moved()
	SIGNAL_HANDLER
	lens?.parent_cameranet.updatePortableCamera(lens)

/obj/item/broadcast_camera/dropped(mob/user)
	. = ..()
	stop_filming()

/obj/item/broadcast_camera/on_enter_storage(obj/item/storage/storage_item)
	. = ..()
	stop_filming()

/obj/item/broadcast_camera/AltClick(mob/user)
	if(!can_interact(user))
		return ..()
	microphone_on = !microphone_on
	microphone?.set_broadcasting(microphone_on)
	balloon_alert(user, "microphone [microphone_on ? "on" : "off"]")

/obj/item/broadcast_camera/RightClick(mob/user)
	. = ..()
	if(loc == user)
		rename_channel(user)

/obj/item/broadcast_camera/proc/rename_channel(mob/user)
	if(lens)
		balloon_alert(user, "stop filming first")
		return
	var/new_name = tgui_input_text(user, "What's your channel called?", "Channel Name", html_decode(channel_name), MAX_NAME_LEN)
	if(!new_name || lens || QDELETED(src) || loc != user || user.incapacitated() || is_typed_text_refused(user, new_name))
		return
	channel_name = new_name
	balloon_alert(user, "channel renamed")
	log_game("[key_name(user)] renamed a broadcast camera to \"[new_name]\".")

/obj/machinery/camera/news
	name = "broadcast camera lens"
	network = list(NEWS_NETWORK)
	resistance_flags = RESIST_ALL
	use_power = NO_POWER_USE

// ---- Watching it ----

/obj/item/hud_tablet/pocket_tv
	name = "pocket TV"
	desc = "A little TV with two antennae. It shows whatever is being broadcast."
	icon = 'ntf_modular/icons/news.dmi'
	icon_state = "pocket_tv"
	worn_icon_state = "radio"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/equipment/tools_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/equipment/tools_right.dmi',
	)
	network = list(NEWS_NETWORK)
	max_view_dist = WORLD_VIEW_NUM
	var/obj/item/radio/news/speaker/speaker

/obj/item/hud_tablet/pocket_tv/Initialize(mapload)
	. = ..()
	speaker = new(src)
	RegisterSignal(SSdcs, COMSIG_GLOB_NEWS_CHANNEL, PROC_REF(on_channel_changed))
	update_appearance(UPDATE_ICON)

/obj/item/hud_tablet/pocket_tv/Destroy()
	QDEL_NULL(speaker)
	return ..()

/obj/item/hud_tablet/pocket_tv/examine(mob/user)
	. = ..()
	. += span_notice("[length(GLOB.live_broadcasts) ? "Something is on!" : "Nothing is on right now."] The sound is [speaker.get_listening() ? "on" : "off"]. Alt-click it to change that.")

/obj/item/hud_tablet/pocket_tv/update_icon_state()
	. = ..()
	icon_state = length(GLOB.live_broadcasts) ? "pocket_tv_live" : "pocket_tv"

/obj/item/hud_tablet/pocket_tv/AltClick(mob/user)
	if(!can_interact(user))
		return ..()
	speaker.set_listening(!speaker.get_listening())
	balloon_alert(user, "sound [speaker.get_listening() ? "on" : "off"]")

/// Tunes in to the first channel, so nobody has to look for it.
/obj/item/hud_tablet/pocket_tv/ui_interact(mob/user, datum/tgui/ui)
	if(!active_camera)
		var/list/channels = get_available_cameras()
		if(length(channels))
			set_active_camera(channels[channels[1]])
			last_turf = null
	return ..()

/obj/item/hud_tablet/pocket_tv/proc/on_channel_changed(datum/source, channel_name, is_live, tell_viewers)
	SIGNAL_HANDLER
	update_appearance(UPDATE_ICON)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/datum, update_static_data_for_all_viewers))
	if(tell_viewers && speaker.get_listening())
		say("[channel_name] is live!", range = 2)

// Old TVs and wall TVs show the news on top of whatever they're hooked up to.
/obj/machinery/computer/security/wooden_tv
	var/obj/item/radio/news/speaker/speaker

/obj/machinery/computer/security/wooden_tv/Initialize(mapload)
	. = ..()
	network |= NEWS_NETWORK
	speaker = new(src)

/obj/machinery/computer/security/wooden_tv/Destroy()
	QDEL_NULL(speaker)
	return ..()

/obj/machinery/computer/security/telescreen/entertainment
	name = "wall TV"
	desc = "It shows whatever is being broadcast. Usually that's nothing."
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "security_det"
	screen_overlay = "security_det_screen"
	var/obj/item/radio/news/speaker/speaker

/obj/machinery/computer/security/telescreen/entertainment/box_tv
	name = "TV"
	desc = "An old TV."
	icon_state = "security_det"
	screen_overlay = "security_det_screen"
	circuit = null
	density = TRUE

/obj/machinery/computer/security/telescreen/entertainment/Initialize(mapload)
	. = ..()
	network |= NEWS_NETWORK
	speaker = new(src)
	RegisterSignal(SSdcs, COMSIG_GLOB_NEWS_CHANNEL, PROC_REF(on_channel_changed))

/obj/machinery/computer/security/telescreen/entertainment/Destroy()
	QDEL_NULL(speaker)
	return ..()

/obj/machinery/computer/security/telescreen/entertainment/proc/on_channel_changed(datum/source, channel_name, is_live, tell_viewers)
	SIGNAL_HANDLER
	if(tell_viewers && !(machine_stat & (NOPOWER|BROKEN|DISABLED)))
		say("[channel_name] is live!")

/obj/machinery/computer/security/telescreen/entertainment/attack_hand(mob/living/user)
	if(!length(get_available_cameras()))
		balloon_alert(user, "nothing is on")
		return
	return ..()

/// A wall TV that isn't on a wall yet.
/obj/item/wall_tv
	name = "wall TV"
	desc = "A flat TV. Use it on a wall to hang it up."
	icon = 'icons/obj/machines/computer3.dmi'
	icon_state = "entertainment"
	w_class = WEIGHT_CLASS_BULKY

/obj/item/wall_tv/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity || !iswallturf(target))
		return
	var/turf/standing_on = get_turf(user)
	var/direction = get_dir(standing_on, target)
	if(!(direction in GLOB.cardinals))
		balloon_alert(user, "stand right in front of it")
		return
	for(var/obj/machinery/computer/security/telescreen/other in standing_on)
		if(other.pixel_x == direction_offset(direction, EAST, WEST) && other.pixel_y == direction_offset(direction, NORTH, SOUTH))
			balloon_alert(user, "there's one here already")
			return
	if(!do_after(user, 3 SECONDS, NONE, target, BUSY_ICON_BUILD) || QDELETED(src) || get_turf(user) != standing_on)
		return
	var/obj/machinery/computer/security/telescreen/entertainment/hung = new(standing_on)
	hung.pixel_x = direction_offset(direction, EAST, WEST)
	hung.pixel_y = direction_offset(direction, NORTH, SOUTH)
	playsound(standing_on, 'sound/machines/click.ogg', 25, TRUE)
	user.visible_message(span_notice("[user] hangs [src] on the wall."), span_notice("You hang [src] on the wall."))
	qdel(src)

/// How far something moves to hang on the wall in this direction.
/obj/item/wall_tv/proc/direction_offset(direction, positive, negative)
	return direction == positive ? 32 : direction == negative ? -32 : 0

/obj/machinery/computer/security/telescreen/entertainment/wrench_act(mob/living/user, obj/item/tool)
	if(!pixel_x && !pixel_y)
		return FALSE
	if(!tool.use_tool(src, user, 3 SECONDS, volume = 50) || QDELETED(src))
		return TRUE
	new /obj/item/wall_tv(loc)
	qdel(src)
	return TRUE

// ---- Buying it ----

/datum/supply_packs/news
	group = "Operations"
	containertype = /obj/structure/closet/crate/supply

/datum/supply_packs/news/broadcast_kit
	name = "Broadcast kit"
	notes = "A broadcast camera, a microphone and two pocket TVs."
	contains = list(/obj/item/broadcast_camera, /obj/item/radio/news/microphone/stick, /obj/item/hud_tablet/pocket_tv, /obj/item/hud_tablet/pocket_tv)
	cost = 15

/datum/supply_packs/news/pocket_tvs
	name = "Pocket TVs (x5)"
	contains = list(/obj/item/hud_tablet/pocket_tv, /obj/item/hud_tablet/pocket_tv, /obj/item/hud_tablet/pocket_tv, /obj/item/hud_tablet/pocket_tv, /obj/item/hud_tablet/pocket_tv)
	cost = 5

/datum/supply_packs/news/wall_tvs
	name = "Wall TVs (x3)"
	contains = list(/obj/item/wall_tv, /obj/item/wall_tv, /obj/item/wall_tv)
	cost = 5

#undef NEWS_NETWORK
#undef LIVE_MESSAGE_COOLDOWN
#undef COMSIG_GLOB_NEWS_CHANNEL
