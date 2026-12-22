/obj/item/spacecash
	name = "0 credits"
	desc = "You have no credits."
	gender = PLURAL
	icon = 'icons/obj/stack_objects.dmi'
	icon_state = "spacecash1"
	opacity = FALSE
	density = FALSE
	anchored = FALSE
	force = 1
	throwforce = 1
	throw_speed = 1
	throw_range = 2
	w_class = WEIGHT_CLASS_TINY
	var/access = list()
	access = ACCESS_MARINE_CAPTAIN
	var/worth = 0

/obj/item/spacecash/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return

	if(istype(I, /obj/item/spacecash) && !istype(I, /obj/item/spacecash/ewallet))
		var/obj/item/spacecash/bundle/bundle
		if(!istype(I, /obj/item/spacecash/bundle))
			var/obj/item/spacecash/cash = I
			user.temporarilyRemoveItemFromInventory(cash)
			bundle = new(loc)
			bundle.worth += cash.worth
			qdel(cash)
		else
			bundle = I
		bundle.worth += worth
		bundle.update_icon()
		if(ishuman(user))
			var/mob/living/carbon/human/h_user = user
			h_user.temporarilyRemoveItemFromInventory(src)
			h_user.temporarilyRemoveItemFromInventory(bundle)
			h_user.put_in_hands(bundle)
		to_chat(user, span_notice("You add [worth] papercreds worth of money to the bundles.<br>It holds [bundle.worth] credits now."))
		qdel(src)

/obj/item/spacecash/bundle
	name = "stack of papercreds"
	icon_state = "blank"
	desc = "They are worth 0 credits."
	worth = 0

/obj/item/spacecash/bundle/update_desc(updates)
	. = ..()
	desc = "They are worth [worth] credits."

/obj/item/spacecash/bundle/update_overlays()
	. = ..()
	var/sum = worth
	var/num = 0
	for(var/i in list(500,200,100,50,20,10,1))
		while(sum >= i && num < 50)
			sum -= i
			num++
			var/image/banknote = image('icons/obj/stack_objects.dmi', "spacecash[i]")
			var/matrix/M = matrix()
			M.Translate(rand(-6, 6), rand(-4, 8))
			M.Turn(pick(-45, -27.5, 0, 0, 0, 0, 0, 0, 0, 27.5, 45))
			banknote.transform = M
			. += banknote
	if(num == 0) // Less than one thaler, let's just make it look like 1 for ease
		var/image/banknote = image('icons/obj/stack_objects.dmi', "spacecash1")
		var/matrix/M = matrix()
		M.Translate(rand(-6, 6), rand(-4, 8))
		M.Turn(pick(-45, -27.5, 0, 0, 0, 0, 0, 0, 0, 27.5, 45))
		banknote.transform = M
		. += banknote

/obj/item/spacecash/bundle/attack_self(mob/user)
	var/oldloc = loc
	var/amount = tgui_input_number(user, "How many credits do you want to take? (0 to [src.worth])", "Take Money", 20)
	amount = round(clamp(amount, 0, src.worth))
	if(amount==0) return 0
	if(gc_destroyed || loc != oldloc) return

	src.worth -= amount
	src.update_appearance()
	if(!worth)
		usr.temporarilyRemoveItemFromInventory(src)
	if(amount in list(500,200,100,50,20,1))
		var/cashtype = text2path("/obj/item/spacecash/c[amount]")
		var/obj/cash = new cashtype (usr.loc)
		user.put_in_hands(cash)
	else
		var/obj/item/spacecash/bundle/bundle = new (usr.loc)
		bundle.worth = amount
		bundle.update_appearance()
		user.put_in_hands(bundle)
	if(!worth)
		qdel(src)

/obj/item/spacecash/c1
	name = "1 papercred"
	icon_state = "spacecash1"
	desc = "A single ATM-printed one papercred. Waste of paper, Could probably get you half a gum (if you also had a knife). "
	worth = 1

/obj/item/spacecash/c10
	name = "10 papercred"
	icon_state = "spacecash10"
	desc = "A single ATM-printed ten papercred. Waste of paper, Could probably pay for a stale kibble."
	worth = 10

/obj/item/spacecash/c20
	name = "20 papercred"
	icon_state = "spacecash20"
	desc = "A single ATM-printed twenty papercred. Waste of paper, Could probably afford you a 9mm magazine... excluding the bullets.."
	worth = 20

/obj/item/spacecash/c50
	name = "50 papercred"
	icon_state = "spacecash50"
	desc = "A single ATM-printed fifty papercred. Waste of paper, You could probably buy a locust pizza slice with this."
	worth = 50

/obj/item/spacecash/c100
	name = "100 papercred"
	icon_state = "spacecash100"
	desc = "A single ATM-printed hundred papercred. Waste of paper, You could probably finally buy a full 9mm magazine with this."
	worth = 100

/obj/item/spacecash/c200
	name = "200 papercreds"
	icon_state = "spacecash200"
	desc = "Two ATM-printed hundred papercreds. Waste of paper, Now you can buy two magazines but not a gun for them."
	worth = 200

/obj/item/spacecash/c500
	name = "500 papercreds"
	icon_state = "spacecash500"
	desc = "Five ATM-printed hundred papercreds. Waste of paper, You could probably buy one full magazine of 9mm and a g-force pistol, now you can finally end it once and for all after seeing this economy."
	worth = 500


/proc/spawn_money(sum, spawnloc, mob/living/carbon/human/human_user)
	if(sum in list(1000,500,200,100,50,20,10,1))
		var/cash_type = text2path("/obj/item/spacecash/c[sum]")
		var/obj/cash = new cash_type (usr.loc)
		if(ishuman(human_user) && !human_user.get_active_held_item())
			human_user.put_in_hands(cash)
		return
	var/obj/item/spacecash/bundle/bundle = new (spawnloc)
	bundle.worth = sum
	bundle.update_appearance()
	if (ishuman(human_user) && !human_user.get_active_held_item())
		human_user.put_in_hands(bundle)

/obj/item/spacecash/ewallet
	name = "\improper Phabank cash card"
	icon = 'icons/obj/items/items.dmi'
	icon_state = "efundcard"
	desc = "A Phabank backed cash card that holds an amount of money."
	var/owner_name = "" //So the ATM can set it so the EFTPOS can put a valid name on transactions.

/obj/item/spacecash/ewallet/examine(mob/user)
	. = ..()
	if(user == loc)
		. += span_notice("Charge card's owner: [owner_name]. creds remaining: [worth].")
