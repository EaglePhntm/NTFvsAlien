// Sprite from CEV-Eris.
/obj/item/cell/nuclear
	name = "nuclear power cell"
	desc = "A heavy, bulky nuclear battery. Self-charges it's self even when under load."
	icon = 'ntf_modular/icons/obj/power_cells.dmi'
	icon_state = "nuclear"
	charge_overlay = "nuclear"
	w_class = WEIGHT_CLASS_NORMAL
	maxcharge = 15000
	self_recharge = TRUE
	charge_amount = 120

/obj/item/cell/nuclear/process()
	// Charging a rigged cell sets it off, and this one would do that to itself. It waits to be used or primed, like any other.
	if(rigged || is_fully_charged())
		return
	return ..()

/obj/item/cell/nuclear/examine(mob/user)
	. = ..()
	. += span_notice("It recharges itself: empty to full in about [DisplayTimeText(maxcharge / charge_amount * SSobj.wait, 10)].")
