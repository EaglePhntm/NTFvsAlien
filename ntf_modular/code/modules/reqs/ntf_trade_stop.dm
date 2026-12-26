/// How long a strike stops trade for.
#define STRIKE_LENGTH (20 MINUTES)

/// When the strike ends, in world.time. 0 if there never was one.
GLOBAL_VAR_INIT(strike_ends_at, 0)

/// Why nothing can be bought or exported right now, or null if it can. Every purchase and export asks this.
/proc/trade_stop_reason()
	if(world.time >= GLOB.strike_ends_at)
		return null
	return "The workers are on strike. Nothing is bought or exported for another [DisplayTimeText(GLOB.strike_ends_at - world.time, 1)]."

/// Refuses a purchase or export during a strike, and tells whoever tried it why.
/proc/is_trade_stopped(mob/user)
	var/reason = trade_stop_reason()
	if(!reason)
		return FALSE
	if(user)
		to_chat(user, span_warning(reason))
	return TRUE

/// Stops purchases and exports for every faction for a while.
/proc/start_strike()
	if(trade_stop_reason())
		return FALSE
	GLOB.strike_ends_at = world.time + STRIKE_LENGTH
	priority_announce("The workers of this region have gone on strike. For the next [STRIKE_LENGTH / (1 MINUTES)] minutes, no requisitions are filled and no exports leave, for anyone.", "General Strike", "To all factions.")
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(end_strike)), STRIKE_LENGTH)
	return TRUE

/proc/end_strike()
	priority_announce("The strike is over. Requisitions and exports are moving again.", "General Strike", "To all factions.")

#undef STRIKE_LENGTH

// ---- Everything that buys or sells ----

/datum/controller/subsystem/points/approve_request(datum/supply_order/O, mob/living/user)
	if(!is_trade_stopped(user))
		return ..()

/datum/controller/subsystem/points/buy_cart(mob/living/user)
	if(!is_trade_stopped(user))
		return ..()

/datum/supply_ui/ui_data(mob/living/user)
	. = ..()
	.["trade_stopped"] = trade_stop_reason() || ""

/// Sending the elevator down is what sells the things on it, so it stays up. One that is down already can still come up with what was paid for.
/datum/supply_ui/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(action == "send" && supply_shuttle && (is_mainship_level(supply_shuttle.z) || is_antagmainship_level(supply_shuttle.z)) && is_trade_stopped(ui.user))
		return TRUE
	return ..()

/obj/machinery/exportpad/attack_hand(mob/living/user)
	if(!is_trade_stopped(user))
		return ..()

/obj/machinery/exportpad/attackby(obj/item/I, mob/user, params)
	if((istype(I, /obj/item/card/voucher) || istype(I, /obj/item/disk/intel_disk)) && is_trade_stopped(user))
		return TRUE
	return ..()

/obj/machinery/computer/voucher/attackby(obj/item/I, mob/user, params)
	if((istype(I, /obj/item/card/voucher) || istype(I, /obj/item/disk/intel_disk)) && is_trade_stopped(user))
		return TRUE
	return ..()

/obj/item/fulton_extraction_pack/do_checks(atom/movable/spirited_away, mob/user)
	if(is_trade_stopped(user))
		return FALSE
	return ..() && !is_trade_stopped(user) // It may have started while they were tying it on.

/obj/machinery/miner/attack_hand(mob/living/user)
	if(stored_mineral && miner_status == MINER_RUNNING && miner_upgrade_type != MINER_AUTOMATED && is_trade_stopped(user))
		return
	return ..()

/// Automated miners sell by themselves. During a strike they stand still.
/obj/machinery/miner/process()
	if(miner_upgrade_type == MINER_AUTOMATED && trade_stop_reason())
		return
	return ..()

/// Fitting one for automatic export sells what is stored first.
/obj/machinery/miner/attempt_upgrade(obj/item/minerupgrade/upgrade, mob/user, params)
	if(stored_mineral && upgrade.uptype == MINER_AUTOMATED && is_trade_stopped(user))
		return FALSE
	return ..()

/obj/machinery/computer/communications/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(action == "purchaseert" && is_trade_stopped(ui?.user))
		return TRUE
	return ..()
