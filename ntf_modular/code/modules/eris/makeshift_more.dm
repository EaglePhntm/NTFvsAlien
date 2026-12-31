/**
 * The rest of what people craft on CEV-Eris: weapons, traps, clothes, cases and barriers, with their recipes.
 * Original: code/datums/craft/recipes/ and code/game/objects/ in discordia-space/CEV-Eris (AGPL v3).
 */
#define GEAR_MORE_WORN list(\
	slot_l_hand_str = 'ntf_modular/icons/eris/gear_more_left.dmi', \
	slot_r_hand_str = 'ntf_modular/icons/eris/gear_more_right.dmi', \
	slot_back_str = 'ntf_modular/icons/eris/gear_more_worn.dmi', \
	slot_head_str = 'ntf_modular/icons/eris/gear_more_worn.dmi', \
	slot_wear_suit_str = 'ntf_modular/icons/eris/gear_more_worn.dmi')

/obj/item/weapon/makeshift/bone_club
	force = 20
	attack_verb = list("smashes", "beats", "slams", "smacks", "strikes", "batters", "bonks")
	name = "bone club"
	desc = "Seems like someone gave up an arm and a leg for this thing. And a head."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "bonemace"
	worn_icon_state = "bonemace"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/weapon/makeshift/mace/refined
	name = "mace"
	desc = "Used for applying blunt force trauma to a person's ribcage."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "mace"
	worn_icon_state = "mace"
	worn_icon_list = GEAR_MORE_WORN
	force = 26
	penetration = 20

/obj/item/weapon/makeshift/meat_hook
	name = "meat hook"
	desc = "A sharp, metal hook what sticks into things."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "hook_knife"
	worn_icon_state = "hook_knife"
	worn_icon_list = GEAR_MORE_WORN
	force = 20
	penetration = 20
	sharp = IS_SHARP_ITEM_ACCURATE
	edge = TRUE
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("hooks", "tears", "rips", "gores")

/obj/item/weapon/makeshift/butterfly_knife
	name = "butterfly knife"
	desc = "A basic metal blade concealed in a lightweight plasteel grip. Small enough when folded to fit in a pocket."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "butterflyknife"
	worn_icon_state = "butterflyknife"
	worn_icon_list = GEAR_MORE_WORN
	force = 5
	w_class = WEIGHT_CLASS_SMALL
	equip_slot_flags = ITEM_SLOT_POCKET
	attack_verb = list("pats", "taps")

/obj/item/weapon/makeshift/telespear
	name = "Telespear"
	desc = "A crude-looking metal stick with some dodgy device tied to the end."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "telespear"
	worn_icon_state = "telespear"
	worn_icon_list = GEAR_MORE_WORN
	force = 10
	reach = 2
	equip_slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY

/obj/item/weapon/makeshift/toolmop
	name = "toolmop the maul"
	desc = "Toolbox tied to mop. A weapon of choice."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "hm_hammer"
	worn_icon_state = "hm_hammer"
	worn_icon_list = GEAR_MORE_WORN
	force = 22
	reach = 2
	w_class = WEIGHT_CLASS_BULKY
	equip_slot_flags = ITEM_SLOT_BACK
	attack_verb = list("robusts", "slams", "batters")

/obj/item/weapon/twohanded/makeshift_axe/staff
	name = "makeshift staff"
	desc = "Three rods, some duct tape and a lot of bloodlust give you this. Its size helps greatly with reaching far."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "staff"
	worn_icon_state = "staff"
	worn_icon_list = GEAR_MORE_WORN
	force = 15
	force_activated = 30
	penetration = 5
	reach = 2
	sharp = FALSE
	edge = FALSE
	hitsound = 'sound/weapons/smash.ogg'
	attack_verb = list("smashes", "beats", "slams", "smacks", "strikes", "batters", "bonks")

/obj/item/weapon/twohanded/makeshift_axe/charge_hammer
	name = "charge hammer"
	desc = "After many issues with scientists trying to hammer a nail, one bright individual wondered what could be achieved by attaching a stellar-grade ship engine to the back."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "chargehammer"
	worn_icon_state = "chargehammer"
	worn_icon_list = GEAR_MORE_WORN
	force = 20
	force_activated = 60
	penetration = 25
	attack_speed = 15
	sharp = FALSE
	edge = FALSE
	w_class = WEIGHT_CLASS_HUGE
	hitsound = 'sound/weapons/smash.ogg'
	attack_verb = list("smashes", "crushes", "flattens")

/obj/item/weapon/twohanded/spear/eris_glass
	name = "glass spear"
	desc = "A piece of glass tied using cable coil onto two welded rods. Impressive work."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "spear_glass"
	worn_icon_state = "spear_glass"
	worn_icon_list = GEAR_MORE_WORN
	force = 20
	force_activated = 40
	throwforce = 40
	penetration = 5

/obj/item/weapon/twohanded/spear/eris_steel
	name = "steel spear"
	desc = "A steel spearhead welded to a crude metal shaft, made from two welded rods. It'll serve well enough."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "spear_steel"
	worn_icon_state = "spear_steel"
	worn_icon_list = GEAR_MORE_WORN
	force = 25
	force_activated = 50
	throwforce = 50
	penetration = 10

/obj/item/weapon/twohanded/spear/eris_plasteel
	name = "plasteel spear"
	desc = "A carefully crafted plasteel spearhead affixed to a metal shaft, it is welded securely on and feels balanced. Show them the past still lives."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "spear_plasteel"
	worn_icon_state = "spear_plasteel"
	worn_icon_list = GEAR_MORE_WORN
	force = 30
	force_activated = 60
	throwforce = 65
	penetration = 20

/obj/item/weapon/twohanded/spear/eris_uranium
	name = "uranium spear"
	desc = "A steel spear with a uranium lined spearhead. Your foes may survive the stab, but the toxin will linger."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "spear_uranium"
	worn_icon_state = "spear_uranium"
	worn_icon_list = GEAR_MORE_WORN
	force = 25
	force_activated = 50
	throwforce = 50
	penetration = 15

/obj/item/weapon/shield/riot/tray
	name = "tray shield"
	desc = "A thin makeshift shield, but with a good size."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "tray_shield"
	worn_icon_state = "tray_shield"
	worn_icon_list = GEAR_MORE_WORN
	max_integrity = 100
	equip_slot_flags = NONE
	soft_armor = list(MELEE = 20, BULLET = 5, LASER = 0, ENERGY = 10, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	hard_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

/obj/item/weapon/shield/riot/dozer
	name = "bulldozer shield"
	desc = "A crude beast of a shield hewn from slabs of metal welded to a locker door, it has been forged into a wall that stands between you and your foes."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "dozershield"
	worn_icon_state = "dozershield"
	worn_icon_list = GEAR_MORE_WORN
	max_integrity = 400
	force = 20
	slowdown = 0.6
	w_class = WEIGHT_CLASS_HUGE
	soft_armor = list(MELEE = 45, BULLET = 45, LASER = 30, ENERGY = 40, BOMB = 20, BIO = 100, FIRE = 0, ACID = 0)

/obj/item/weapon/brass_knuckle/eris_steel
	name = "steel knuckle dusters"
	desc = "More pain for them, less for you."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "dusters"
	force = 18

/obj/item/weapon/brass_knuckle/eris_silver
	name = "silver knuckle dusters"
	desc = "More pain for them, more bling for you."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "dusters_silver"
	force = 18

/obj/item/weapon/brass_knuckle/eris_gold
	name = "golden knuckle dusters"
	desc = "More pain for them, more style for you."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "dusters_gold"
	force = 20

/obj/item/weapon/brass_knuckle/eris_plasteel
	name = "plasteel knuckle dusters"
	desc = "More pain for them, now doubled."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "dusters_plasteel"
	force = 22

/obj/item/weapon/brass_knuckle/eris_platinum
	name = "spiked platinum knuckle dusters"
	desc = "Hurt like hell, and stylish as well."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "dusters_platinum"
	force = 25

/obj/item/weapon/brass_knuckle/eris_gloves
	name = "knuckle gloves"
	desc = "Gloves with additional reinforcment on the knuckles."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "knuckles"
	force = 16

/obj/item/clothing/suit/poncho/oversized
	name = "oversized poncho"
	desc = "More of a fashion statement than anything else."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "oversized_poncho"
	worn_icon_state = "oversized_poncho"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/suit/poncho/oversized/blue
	name = "blue oversized poncho"
	desc = "The tactical choice."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "oversized_poncho_blue"
	worn_icon_state = "oversized_poncho_blue"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/suit/poncho/oversized/red
	name = "red oversized poncho"
	desc = "Good for hiding bloodstains."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "oversized_poncho_red"
	worn_icon_state = "oversized_poncho_red"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/suit/poncho/oversized/green
	name = "green oversized poncho"
	desc = "The roach guts blend right in."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "oversized_poncho_green"
	worn_icon_state = "oversized_poncho_green"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/suit/poncho/oversized/purple
	name = "purple oversized poncho"
	desc = "For someone wearing a glorified sack, you feel quite regal."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "oversized_poncho_purple"
	worn_icon_state = "oversized_poncho_purple"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/suit/poncho/oversized/ash
	name = "ash oversized poncho"
	desc = "Good for stalking the tunnels."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "oversized_poncho_ash"
	worn_icon_state = "oversized_poncho_ash"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/suit/poncho/oversized/white
	name = "white oversized poncho"
	desc = "A bold move considering how filthy everything gets."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "oversized_poncho_white"
	worn_icon_state = "oversized_poncho_white"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/suit/poncho/oversized/clown
	name = "clown poncho"
	desc = "This is certainly a choice."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "clowncho"
	worn_icon_state = "clowncho"
	worn_icon_list = GEAR_MORE_WORN

/obj/item/clothing/head/helmet/handmade/scavenger
	name = "scavenger helmet"
	desc = "A sturdy, handcrafted helmet. It's well balanced and sits low on your head, with padding on the inside."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "scav_helmet"
	worn_icon_state = "scav_helmet"
	worn_icon_list = GEAR_MORE_WORN
	soft_armor = list(MELEE = 35, BULLET = 35, LASER = 30, ENERGY = 20, BOMB = 35, BIO = 0, FIRE = 10, ACID = 10)

/obj/item/clothing/suit/armor/vest/handmade/scavenger
	name = "scavenger armor"
	desc = "A sturdy, rigged Scavenger armor. strong and sturdy as most vests. made fully from junk."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "scav_armor"
	worn_icon_state = "scav_armor"
	worn_icon_list = GEAR_MORE_WORN
	armor_protection_flags = CHEST|GROIN|ARMS|LEGS
	slowdown = 0.3
	soft_armor = list(MELEE = 35, BULLET = 35, LASER = 30, ENERGY = 20, BOMB = 30, BIO = 0, FIRE = 10, ACID = 10)

/obj/item/clothing/suit/space/rigged
	name = "makeshift armored voidsuit"
	desc = "A makeshift armored voidsuit you can see the glue holding it, just close enough to be airtight."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "makeshift_void"
	worn_icon_state = "makeshift_void"
	worn_icon_list = GEAR_MORE_WORN
	slowdown = 1.5
	soft_armor = list(MELEE = 30, BULLET = 30, LASER = 25, ENERGY = 15, BOMB = 25, BIO = 75, FIRE = 10, ACID = 10)
	allowed = list(/obj/item/weapon/gun, /obj/item/flashlight, /obj/item/tank)

/obj/item/clothing/suit/storage/makeshift_rig
	name = "makeshift chest rig"
	desc = "A makeshift chest rig made for carrying some stuff. Has little protective value."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "mchestrig"
	worn_icon_state = "mchestrig"
	worn_icon_list = GEAR_MORE_WORN
	allowed = list(/obj/item/weapon/gun, /obj/item/flashlight, /obj/item/weapon/makeshift)

// ***************************************
// *********** What some of them do
// ***************************************
/obj/item/weapon/makeshift/butterfly_knife
	var/unfolded = FALSE

/obj/item/weapon/makeshift/butterfly_knife/attack_self(mob/user)
	. = ..()
	unfolded = !unfolded
	playsound(src, 'sound/weapons/flipblade.ogg', 15, TRUE)
	force = unfolded ? 22 : initial(force)
	penetration = unfolded ? 10 : 0
	sharp = unfolded ? IS_SHARP_ITEM_ACCURATE : FALSE
	edge = unfolded
	hitsound = unfolded ? 'sound/weapons/bladeslice.ogg' : initial(hitsound)
	attack_verb = unfolded ? list("slashes", "stabs", "slices", "cuts") : list("pats", "taps")
	icon_state = unfolded ? "butterflyknife_on" : "butterflyknife"
	worn_icon_state = icon_state
	balloon_alert(user, unfolded ? "unfolded" : "folded")
	user.update_inv_l_hand()
	user.update_inv_r_hand()

/// One jab sends whoever it hits somewhere nearby, and now and then the one holding it
/obj/item/weapon/makeshift/telespear/attack(mob/living/M, mob/living/user)
	. = ..()
	var/mob/living/traveller = prob(5) ? user : M
	if(!isliving(traveller) || traveller.anchored || traveller.mob_size > MOB_SIZE_XENO)
		return
	var/list/turf/options = list()
	for(var/turf/open/spot in view(8, user))
		if(get_dist(spot, user) >= 4 && !isspaceturf(spot) && !is_blocked_turf(spot))
			options += spot
	if(!length(options))
		return
	playsound(src, 'sound/effects/EMPulse.ogg', 65, TRUE)
	do_sparks(5, TRUE, traveller)
	traveller.buckled?.unbuckle_mob(traveller, TRUE)
	traveller.forceMove(pick(options))
	do_sparks(5, TRUE, traveller)
	log_combat(user, traveller, "teleported", src)
	user.temporarilyRemoveItemFromInventory(src)
	user.put_in_hands(new /obj/item/stack/rods(user.drop_location()))
	qdel(src)

/obj/item/weapon/twohanded/makeshift_axe/charge_hammer
	COOLDOWN_DECLARE(launch_cooldown)

/// Its engine carries whoever holds on to it
/obj/item/weapon/twohanded/makeshift_axe/charge_hammer/afterattack(atom/target, mob/user, has_proximity, click_parameters)
	. = ..()
	if(has_proximity || !(item_flags & WIELDED) || !isturf(user.loc) || !isturf(target.loc) && !isturf(target) || user.incapacitated() || user.buckled)
		return
	if(!COOLDOWN_FINISHED(src, launch_cooldown))
		balloon_alert(user, "still cooling")
		return
	COOLDOWN_START(src, launch_cooldown, 8 SECONDS)
	playsound(src, 'sound/machines/hiss.ogg', 50, FALSE)
	user.visible_message(span_danger("[user] is launched forward by [src]!"))
	new /obj/effect/temp_visual/smoke(user.loc)
	user.throw_at(target, min(get_dist(user, target), 5), 2, user, FALSE)

/obj/item/weapon/twohanded/spear/eris_uranium/attack(mob/living/M, mob/living/user)
	. = ..()
	if(. && ishuman(M))
		M.adjustToxLoss(5)

/obj/item/storage/holster/blade/junkblade
	name = "makeshift scabbard"
	desc = "A sturdy metal scabbard with a rough finish. There's killing to do, draw your junkblade!"
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "sheath_scrapsword"
	equip_slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_BACK
	holsterable_allowed = list(/obj/item/weapon/makeshift/junkblade)

/obj/item/storage/holster/blade/junkblade/Initialize(mapload, ...)
	. = ..()
	storage_datum.set_holdable(can_hold_list = list(/obj/item/weapon/makeshift/junkblade))

// ***************************************
// *********** Traps and explosives
// ***************************************
/// Snaps shut on whoever walks into it
/obj/item/makeshift_trap
	name = "jury-rigged mechanical trap"
	desc = "A wicked looking construct of spiky bits of metal and wires. Will snap shut on anyone who steps in it. It'll do some nasty damage."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "sawtrap0"
	w_class = WEIGHT_CLASS_NORMAL
	throw_range = 1
	var/deployed = FALSE

/obj/item/makeshift_trap/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_cross))
	AddElement(/datum/element/connect_loc, connections)

/obj/item/makeshift_trap/update_icon_state()
	. = ..()
	icon_state = deployed ? "sawtrap1" : "sawtrap0"

/obj/item/makeshift_trap/proc/set_deployed(new_state)
	deployed = new_state
	anchored = new_state
	update_icon()

/obj/item/makeshift_trap/attack_self(mob/user)
	. = ..()
	if(!isturf(user.loc) || (locate(/obj/item/makeshift_trap) in user.loc))
		balloon_alert(user, "no room!")
		return
	user.visible_message(span_danger("[user] starts to deploy [src]."), span_danger("You begin deploying [src]!"))
	if(!do_after(user, 6 SECONDS, NONE, src, BUSY_ICON_HOSTILE) || !user.is_holding(src) || (locate(/obj/item/makeshift_trap) in user.loc))
		return
	user.dropItemToGround(src)
	forceMove(user.loc)
	set_deployed(TRUE)
	playsound(src, 'sound/weapons/flipblade.ogg', 40, TRUE)

/obj/item/makeshift_trap/attack_hand(mob/living/user)
	if(!deployed)
		return ..()
	user.visible_message(span_danger("[user] starts to carefully disarm [src]."), span_danger("You begin to carefully disarm [src]."))
	if(do_after(user, 2.5 SECONDS, NONE, src, BUSY_ICON_FRIENDLY))
		set_deployed(FALSE)

/obj/item/makeshift_trap/proc/on_cross(datum/source, atom/movable/crosser, oldloc, oldlocs)
	SIGNAL_HANDLER
	if(!deployed || !isliving(crosser) || CHECK_MULTIPLE_BITFIELDS(crosser.pass_flags, HOVERING) || crosser.throwing)
		return
	var/mob/living/victim = crosser
	if(victim.lying_angle || victim.stat == DEAD || (victim.status_flags & (INCORPOREAL|GODMODE)) || victim.buckled)
		return
	set_deployed(FALSE)
	playsound(src, 'sound/effects/snap.ogg', 80, TRUE)
	victim.visible_message(span_danger("[victim] steps on [src]!"), span_userdanger("You step on [src]!"))
	ASYNC
		victim.apply_damage(20, BRUTE, pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG), MELEE, sharp = TRUE, updating_health = TRUE)
		victim.Immobilize(isxeno(victim) ? 1 SECONDS : 4 SECONDS)

/obj/item/explosive/mine/makeshift
	name = "makeshift mine"
	desc = "An improvised explosive mounted in a bear trap. Dangerous to step on, but easy to defuse."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "mine_improv"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/explosive/mine/makeshift/trigger_explosion()
	if(triggered)
		return
	// Thrown together, so it doesn't always go off
	if(prob(25))
		visible_message(span_warning("[src] clicks and fizzles."))
		return
	triggered = TRUE
	explosion(tripwire ? tripwire.loc : loc, light_impact_range = 2, flame_range = 1, explosion_cause = src)
	QDEL_NULL(tripwire)
	qdel(src)

/obj/item/explosive/grenade/pipebomb
	name = "improvised pipebomb"
	desc = "A jury rigged medium cell filled with plasma. Throw at authorities."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "frag_pipebomb"
	light_impact_range = 2

/// Loud enough to wake every roach around
/obj/item/explosive/grenade/loudmouth
	name = "SG \"Loudmouth\""
	desc = "A power cell wired into a short circuit to reproduce a noise similar to the leading roaches."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "screamer"
	dangerous = FALSE

/obj/item/explosive/grenade/loudmouth/prime(mob/user)
	playsound(loc, 'ntf_modular/sound/eris/shriek1.ogg', 100, TRUE, 16)
	visible_message(span_danger("[src] emits a horrifying wail!"))
	for(var/obj/structure/roach_burrow/burrow in range(20, src))
		burrow.visible_message(span_danger("[burrow] springs to life with interior motion!"))
		burrow.distress()
	qdel(src)

// ***************************************
// *********** Odds and ends
// ***************************************
/obj/item/stack/medical/heal_pack/gauze/handmade
	name = "non sterile bandage"
	singular_name = "non sterile bandage"
	desc = "Parts of clothes that can be wrapped around bloody stumps."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "hm_brutepack"
	heal_brute = 2

/obj/item/duct_tape/web
	name = "web tape"
	desc = "A strip of fabric covered in an all-natural adhesive. Holds things together with the power of thoughts and prayers."

/obj/item/knife_part
	name = "knife part"
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "butterfly1"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/knife_part/grip
	name = "concealed knife grip"
	desc = "A plasteel grip with screw fittings for a blade."
	icon_state = "butterfly1"

/obj/item/knife_part/blade
	name = "knife blade"
	desc = "A knife blade. Unusable as a weapon without a grip."
	icon_state = "butterfly2"

/obj/item/storage/briefcase/hard_case
	name = "parts hard case"
	desc = "A lacquer coated hard case that can hold weapon, armor, machine, and electronic parts."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "scrap_parts"
	storage_type = /datum/storage/briefcase/hard_case

/obj/item/storage/briefcase/hard_case/tools
	name = "tool hard case"
	desc = "An old lacquer coated hardcase with engineering markings that can hold a variety of different tools and materials."
	icon_state = "scrap_engi"
	storage_type = /datum/storage/briefcase/hard_case/tools

/obj/item/storage/briefcase/hard_case/medical
	name = "medical hard case"
	desc = "A lacquer coated hardcase with medical markings that can hold a lot of medical supplies."
	icon_state = "scrap_medi"
	storage_type = /datum/storage/briefcase/hard_case/medical

/obj/item/storage/briefcase/hard_case/ammo
	name = "ammo hard case"
	desc = "A lacquer coated ammo can. Can hold ammo magazines, boxes, and bullets."
	icon_state = "ammo_case_scrap"
	storage_type = /datum/storage/briefcase/hard_case/ammo

/datum/storage/briefcase/hard_case
	max_storage_space = 24
	/// Only things of these types go in
	var/list/fits = list(/obj/item/gun_part, /obj/item/armor_part, /obj/item/knife_part, /obj/item/stock_parts, /obj/item/circuitboard, /obj/item/assembly, /obj/item/cell, /obj/item/attachable)

/datum/storage/briefcase/hard_case/New(atom/parent)
	. = ..()
	set_holdable(can_hold_list = fits)

/datum/storage/briefcase/hard_case/tools
	fits = list(/obj/item/tool, /obj/item/stack, /obj/item/duct_tape, /obj/item/flashlight)

/datum/storage/briefcase/hard_case/medical
	fits = list(/obj/item/stack/medical, /obj/item/reagent_containers, /obj/item/storage/pill_bottle, /obj/item/healthanalyzer, /obj/item/tool/surgery)

/datum/storage/briefcase/hard_case/ammo
	fits = list(/obj/item/ammo_magazine, /obj/item/cell/lasgun, /obj/item/explosive/grenade)

/// Turns scrap into ammo for the handmade guns
/obj/item/ammo_kit
	name = "scrap ammo kit"
	desc = "A somewhat jank looking crafting kit. It has a can of single-use tools, cheap pliers and a box of bullet making materials."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "ammo_kit-1"
	w_class = WEIGHT_CLASS_SMALL
	var/uses_left = 3
	var/static/list/options = list(
		"SMG-2 magazine" = /obj/item/ammo_magazine/smg/uzi,
		".44 speed loader" = /obj/item/ammo_magazine/revolver,
		"Buckshot shells" = /obj/item/ammo_magazine/handful/buckshot,
		"Shotgun slugs" = /obj/item/ammo_magazine/handful/slug,
		"Crossbow bolts" = /obj/item/ammo_magazine/handful/crossbow_bolt,
	)

/obj/item/ammo_kit/examine(mob/user)
	. = ..()
	. += span_notice("There's enough in it to make ammo [uses_left] more time\s.")

/obj/item/ammo_kit/attack_self(mob/user)
	. = ..()
	var/choice = tgui_input_list(user, "What do you want to make?", name, options)
	if(!choice || QDELETED(src) || user.incapacitated() || !user.is_holding(src))
		return
	make_ammo(user, choice)

/obj/item/ammo_kit/proc/make_ammo(mob/user, choice)
	if(!do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD) || uses_left <= 0 || !user.is_holding(src))
		return FALSE
	var/ammo_type = options[choice]
	user.put_in_hands(new ammo_type(user.drop_location()))
	uses_left--
	if(uses_left <= 0)
		to_chat(user, span_notice("That was the last of what was in [src]."))
		qdel(src)
	return TRUE

// ***************************************
// *********** Barriers
// ***************************************
/// People get past these, mechs and vehicles don't
/obj/structure/barrier
	name = "bollards"
	desc = "A barrier that allows humans to pass, but blocks mechs. Not very durable."
	icon = 'ntf_modular/icons/eris/barriers.dmi'
	icon_state = "bollards"
	anchored = TRUE
	density = FALSE
	max_integrity = 100
	coverage = 10
	var/blocks_vehicles = TRUE
	var/is_open = FALSE
	/// Sheets it's made from
	var/sheet_type = /obj/item/stack/sheet/metal
	var/sheet_amount = 10
	var/can_be_climbed = FALSE

/obj/structure/barrier/Initialize(mapload)
	. = ..()
	if(can_be_climbed)
		AddComponent(/datum/component/climbable, 2 SECONDS)

/obj/structure/barrier/examine(mob/user)
	. = ..()
	. += span_notice("It's repaired by welding and taken apart with a wrench.")

/obj/structure/barrier/update_icon_state()
	. = ..()
	icon_state = "[initial(icon_state)][obj_integrity < max_integrity * 0.75 ? "_damaged" : ""][is_open ? "_open" : ""]"

/obj/structure/barrier/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	. = ..()
	if(!QDELETED(src))
		update_icon()

/obj/structure/barrier/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(blocks_vehicles && (ismecha(mover) || isvehicle(mover)))
		return FALSE

/obj/structure/barrier/wrench_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(is_open)
		balloon_alert(user, "close it first!")
		return
	if(!tool.use_tool(src, user, 5 SECONDS, 0, 50))
		return
	new sheet_type(loc, max(1, round(sheet_amount * obj_integrity / max_integrity)))
	qdel(src)

/obj/structure/barrier/welder_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(obj_integrity >= max_integrity)
		balloon_alert(user, "nothing to repair")
		return
	if(!tool.use_tool(src, user, 5 SECONDS, 1, 25))
		return
	repair_damage(max_integrity)
	update_icon()

/obj/structure/barrier/four_way
	name = "4-way barrier"
	desc = "Retractable barrier. Can be climbed over."
	icon_state = "4-way"
	max_integrity = 750
	blocks_vehicles = FALSE
	can_be_climbed = TRUE
	sheet_type = /obj/item/stack/sheet/plasteel
	sheet_amount = 15

/obj/structure/barrier/four_way/examine(mob/user)
	. = ..()
	. += span_notice("A crowbar raises or lowers it.")

/obj/structure/barrier/four_way/crowbar_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(tool.use_tool(src, user, 3 SECONDS, 0, 50))
		toggle_barrier()

/obj/structure/barrier/four_way/proc/toggle_barrier()
	is_open = !is_open
	density = is_open
	coverage = is_open ? 60 : 10
	playsound(src, 'sound/machines/boltsdown.ogg', 20)
	update_icon()
	flick("[icon_state]_animation", src)

/obj/structure/barrier/hedgehog
	name = "serbian hedgehog"
	desc = "Static anti-mech barrier. Can be climbed over."
	icon_state = "hedgehog"
	max_integrity = 500
	density = TRUE
	can_be_climbed = TRUE
	coverage = 50
	sheet_amount = 15

/obj/structure/barrier/barbed_wire
	name = "barbed wire"
	desc = "A mesh of metal strips with sharp edges, meant to prevent trespassing."
	icon_state = "barbed_wire"
	blocks_vehicles = FALSE
	sheet_amount = 5

/obj/structure/barrier/barbed_wire/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_cross))
	AddElement(/datum/element/connect_loc, connections)

/obj/structure/barrier/barbed_wire/examine(mob/user)
	. = ..()
	. += span_notice("Wirecutters get rid of it as well.")

/obj/structure/barrier/barbed_wire/wirecutter_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(tool.use_tool(src, user, 3 SECONDS, 0, 50))
		deconstruct(TRUE)

/obj/structure/barrier/barbed_wire/proc/on_cross(datum/source, atom/movable/crosser, oldloc, oldlocs)
	SIGNAL_HANDLER
	if(!isliving(crosser) || CHECK_MULTIPLE_BITFIELDS(crosser.pass_flags, HOVERING) || (crosser.pass_flags & PASS_DEFENSIVE_STRUCTURE))
		return
	var/mob/living/victim = crosser
	if(victim.stat == DEAD || (victim.status_flags & (INCORPOREAL|GODMODE)))
		return
	ASYNC
		victim.apply_damage(20, BRUTE, pick(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG), MELEE, sharp = TRUE, updating_health = TRUE)
		victim.adjust_slowdown(2)
	playsound(src, 'sound/effects/barbed_wire_movement.ogg', 25, TRUE)
	to_chat(victim, span_danger("You have been cut by the barbed wire!"))

/// Folds up to be moved, and covers one side once it's unfolded
/obj/structure/barrier/ballistic
	name = "ballistic barrier"
	desc = "Portable and robust directional cover."
	icon_state = "ballistic"
	max_integrity = 600
	anchored = FALSE
	blocks_vehicles = FALSE
	soft_armor = list(MELEE = 20, BULLET = 50, LASER = 40, ENERGY = 40, BOMB = 20, BIO = 100, FIRE = 50, ACID = 20)
	sheet_type = /obj/item/stack/sheet/plasteel
	sheet_amount = 20

/obj/structure/barrier/ballistic/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_EXIT = PROC_REF(on_try_exit))
	AddElement(/datum/element/connect_loc, connections)

/obj/structure/barrier/ballistic/examine(mob/user)
	. = ..()
	. += span_notice("Alt-click to fold or unfold it the way you're facing.")

/obj/structure/barrier/ballistic/AltClick(mob/user)
	if(!user.Adjacent(src) || user.incapacitated() || !ishuman(user))
		return ..()
	for(var/obj/structure/barrier/ballistic/other in loc)
		if(other != src && other.is_open)
			balloon_alert(user, "no room!")
			return
	if(!do_after(user, 1 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	// Somebody may have unfolded another one meanwhile
	for(var/obj/structure/barrier/ballistic/other in loc)
		if(other != src && other.is_open)
			balloon_alert(user, "no room!")
			return
	set_unfolded(!is_open, user.dir)

/obj/structure/barrier/ballistic/proc/set_unfolded(new_state, new_dir)
	is_open = new_state
	anchored = is_open
	density = is_open
	coverage = is_open ? 90 : 10
	if(is_open)
		atom_flags |= ON_BORDER
		setDir(new_dir)
	else
		atom_flags &= ~ON_BORDER
	playsound(src, 'sound/machines/click.ogg', 20)
	update_icon()

/obj/structure/barrier/ballistic/update_overlays()
	. = ..()
	if(is_open)
		. += image(icon, icon_state = "ballistic_overlay[obj_integrity < max_integrity * 0.75 ? "_damaged" : ""]", layer = ABOVE_MOB_LAYER)

#undef GEAR_MORE_WORN

// ***************************************
// *********** Recipes
// ***************************************
/// What recipes that take any of them call it
/obj/item/clothing/under
	name = "jumpsuit"

/obj/item/shard
	icon_state_preview = "large"

/datum/crafting_recipe/eris/more_weapon_melee
	category = CAT_WEAPON_MELEE

/datum/crafting_recipe/eris/more_weapon_melee/weapon_baseballbat
	result = /obj/item/weapon/baseballbat
	reqs = list(/obj/item/stack/sheet/wood = 6)

/datum/crafting_recipe/eris/more_weapon_melee/makeshift_bone_club
	result = /obj/item/weapon/makeshift/bone_club
	reqs = list(/obj/item/limb/head = 1, /obj/item/stack/rods = 2, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/more_weapon_melee/mace_refined
	result = /obj/item/weapon/makeshift/mace/refined
	reqs = list(/obj/item/stack/rods = 5, /obj/item/stack/sheet/plasteel = 5, /obj/item/stack/cable_coil = 2)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/makeshift_meat_hook
	result = /obj/item/weapon/makeshift/meat_hook
	reqs = list(/obj/item/stack/sheet/plasteel = 5, /obj/item/stack/sheet/mineral/plastic = 2)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_weapon_melee/item_knife_part
	result = /obj/item/knife_part/grip
	reqs = list(/obj/item/stack/sheet/plasteel = 4)

/datum/crafting_recipe/eris/more_weapon_melee/knife_part_blade
	result = /obj/item/knife_part/blade
	reqs = list(/obj/item/stack/sheet/metal = 6)

/datum/crafting_recipe/eris/more_weapon_melee/makeshift_butterfly_knife
	result = /obj/item/weapon/makeshift/butterfly_knife
	reqs = list(/obj/item/knife_part/grip = 1, /obj/item/knife_part/blade = 1)
	tool_behaviors = list(TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/more_weapon_melee/stack_throwing_knife
	result = /obj/item/stack/throwing_knife
	reqs = list(/obj/item/stack/sheet/plasteel = 3)
	tool_behaviors = list(TOOL_WELDER)
	result_amount = 3

/datum/crafting_recipe/eris/more_weapon_melee/makeshift_telespear
	result = /obj/item/weapon/makeshift/telespear
	reqs = list(/obj/item/stack/rods = 2, /obj/item/assembly/igniter = 1, /obj/item/stack/cable_coil = 10, /obj/item/stack/sheet/mineral/phoron = 2)

/datum/crafting_recipe/eris/more_weapon_melee/makeshift_toolmop
	result = /obj/item/weapon/makeshift/toolmop
	reqs = list(/obj/item/tool/mop = 1, /obj/item/storage/toolbox = 1, /obj/item/stack/cable_coil = 10)

/datum/crafting_recipe/eris/more_weapon_melee/makeshift_axe_staff
	result = /obj/item/weapon/twohanded/makeshift_axe/staff
	reqs = list(/obj/item/stack/rods = 3, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/more_weapon_melee/makeshift_axe_charge_hammer
	result = /obj/item/weapon/twohanded/makeshift_axe/charge_hammer
	reqs = list(/obj/item/weapon/twohanded/makeshift_axe/homewrecker = 1, /obj/item/stack/sheet/plasteel = 4, /obj/item/stack/sheet/mineral/phoron = 2, /obj/item/cell = 1, /obj/item/tank = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/more_weapon_melee/spear_eris_glass
	result = /obj/item/weapon/twohanded/spear/eris_glass
	reqs = list(/obj/item/stack/rods = 2, /obj/item/stack/cable_coil = 2, /obj/item/stack/sheet/glass/glass = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/spear_eris_steel
	result = /obj/item/weapon/twohanded/spear/eris_steel
	reqs = list(/obj/item/stack/rods = 2, /obj/item/stack/cable_coil = 2, /obj/item/stack/sheet/metal = 2)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/spear_eris_plasteel
	result = /obj/item/weapon/twohanded/spear/eris_plasteel
	reqs = list(/obj/item/stack/rods = 2, /obj/item/stack/cable_coil = 2, /obj/item/stack/sheet/plasteel = 2)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/spear_eris_uranium
	result = /obj/item/weapon/twohanded/spear/eris_uranium
	reqs = list(/obj/item/stack/rods = 2, /obj/item/stack/cable_coil = 2, /obj/item/stack/sheet/metal = 2, /obj/item/stack/sheet/mineral/uranium = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/riot_tray
	result = /obj/item/weapon/shield/riot/tray
	reqs = list(/obj/item/stack/sheet/metal = 2, /obj/item/storage/belt = 1)

/datum/crafting_recipe/eris/more_weapon_melee/riot_dozer
	result = /obj/item/weapon/shield/riot/dozer
	reqs = list(/obj/item/stack/sheet/metal = 6, /obj/item/armor_part = 2, /obj/item/stack/sheet/plasteel = 15)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/brass_knuckle_eris_steel
	result = /obj/item/weapon/brass_knuckle/eris_steel
	reqs = list(/obj/item/stack/sheet/metal = 3)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/brass_knuckle_eris_silver
	result = /obj/item/weapon/brass_knuckle/eris_silver
	reqs = list(/obj/item/stack/sheet/mineral/silver = 3)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/brass_knuckle_eris_gold
	result = /obj/item/weapon/brass_knuckle/eris_gold
	reqs = list(/obj/item/stack/sheet/mineral/gold = 3, /obj/item/stack/sheet/plasteel = 3)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/brass_knuckle_eris_plasteel
	result = /obj/item/weapon/brass_knuckle/eris_plasteel
	reqs = list(/obj/item/stack/sheet/plasteel = 3)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/brass_knuckle_eris_platinum
	result = /obj/item/weapon/brass_knuckle/eris_platinum
	reqs = list(/obj/item/stack/sheet/mineral/platinum = 3, /obj/item/stack/rods = 2, /obj/item/stack/sheet/plasteel = 3)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/brass_knuckle_eris_gloves
	result = /obj/item/weapon/brass_knuckle/eris_gloves
	reqs = list(/obj/item/clothing/gloves = 1, /obj/item/stack/sheet/plasteel = 3, /obj/item/stack/medical/heal_pack/gauze/handmade = 2)

/datum/crafting_recipe/eris/more_weapon_melee/item_makeshift_trap
	category = CAT_EQUIPMENT
	result = /obj/item/makeshift_trap
	reqs = list(/obj/item/weapon/makeshift/choppa = 1, /obj/item/stack/sheet/metal = 20, /obj/item/stack/cable_coil = 2)
	tool_behaviors = list(TOOL_SCREWDRIVER, TOOL_WRENCH)

/datum/crafting_recipe/eris/more_weapon_melee/mine_makeshift
	category = CAT_EQUIPMENT
	result = /obj/item/explosive/mine/makeshift
	reqs = list(/obj/item/makeshift_trap = 1, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/phoron = 5, /obj/item/assembly/igniter = 2, /obj/item/stack/cable_coil = 5)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_weapon_melee/grenade_pipebomb
	category = CAT_EQUIPMENT
	result = /obj/item/explosive/grenade/pipebomb
	reqs = list(/obj/item/cell = 1, /obj/item/stack/sheet/plasteel = 2, /obj/item/stack/sheet/mineral/phoron = 1, /obj/item/assembly/igniter = 1, /obj/item/stack/cable_coil = 5)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER, TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_weapon_melee/grenade_loudmouth
	category = CAT_EQUIPMENT
	result = /obj/item/explosive/grenade/loudmouth
	reqs = list(/obj/item/cell = 1, /obj/item/stack/sheet/plasteel = 1, /obj/item/stack/cable_coil = 3, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_MULTITOOL, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/more_weapon_ammo
	category = CAT_WEAPON_AMMO

/datum/crafting_recipe/eris/more_weapon_ammo/item_ammo_kit
	result = /obj/item/ammo_kit
	reqs = list(/obj/item/gun_part = 1, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/cardboard = 1, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing
	category = CAT_CLOTHING

/datum/crafting_recipe/eris/more_clothing/poncho_oversized
	result = /obj/item/clothing/suit/poncho/oversized
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/oversized_blue
	result = /obj/item/clothing/suit/poncho/oversized/blue
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/oversized_red
	result = /obj/item/clothing/suit/poncho/oversized/red
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/oversized_green
	result = /obj/item/clothing/suit/poncho/oversized/green
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/oversized_purple
	result = /obj/item/clothing/suit/poncho/oversized/purple
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/oversized_ash
	result = /obj/item/clothing/suit/poncho/oversized/ash
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/oversized_white
	result = /obj/item/clothing/suit/poncho/oversized/white
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/oversized_clown
	result = /obj/item/clothing/suit/poncho/oversized/clown
	reqs = list(/obj/item/bedsheet = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_clothing/handmade_scavenger
	result = /obj/item/clothing/head/helmet/handmade/scavenger
	reqs = list(/obj/item/armor_part = 1, /obj/item/stack/sheet/plasteel = 2, /obj/item/stack/sheet/mineral/plastic = 2, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_clothing/vest_handmade_scavenger
	result = /obj/item/clothing/suit/armor/vest/handmade/scavenger
	reqs = list(/obj/item/armor_part = 5, /obj/item/stack/sheet/plasteel = 5, /obj/item/stack/sheet/mineral/plastic = 10, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_clothing/space_rigged
	result = /obj/item/clothing/suit/space/rigged
	reqs = list(/obj/item/clothing/under = 1, /obj/item/armor_part = 3, /obj/item/stack/sheet/plasteel = 10, /obj/item/stack/sheet/mineral/plastic = 20, /obj/item/stack/sheet/glass/glass = 10, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_clothing/storage_makeshift_rig
	result = /obj/item/clothing/suit/storage/makeshift_rig
	reqs = list(/obj/item/stack/medical/heal_pack/gauze/handmade = 3, /obj/item/stack/rods = 2, /obj/item/stack/cable_coil = 2)

/datum/crafting_recipe/eris/more_clothing/blade_junkblade
	result = /obj/item/storage/holster/blade/junkblade
	reqs = list(/obj/item/stack/sheet/metal = 2, /obj/item/stack/cable_coil = 5, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_clothing/suit_cardborg
	result = /obj/item/clothing/suit/cardborg
	reqs = list(/obj/item/stack/sheet/cardboard = 3)

/datum/crafting_recipe/eris/more_clothing/head_cardborg
	result = /obj/item/clothing/head/cardborg
	reqs = list(/obj/item/stack/sheet/cardboard = 1)

/datum/crafting_recipe/eris/more_clothing/shoes_sandal
	result = /obj/item/clothing/shoes/sandal
	reqs = list(/obj/item/stack/sheet/wood = 1)

/datum/crafting_recipe/eris/more_clothing/cigarette_pipe
	result = /obj/item/clothing/mask/cigarette/pipe
	reqs = list(/obj/item/stack/sheet/wood = 5)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/more_containers
	category = CAT_CONTAINERS

/datum/crafting_recipe/eris/more_containers/briefcase_hard_case
	result = /obj/item/storage/briefcase/hard_case
	reqs = list(/obj/item/stack/sheet/metal = 25)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_containers/hard_case_tools
	result = /obj/item/storage/briefcase/hard_case/tools
	reqs = list(/obj/item/stack/sheet/metal = 25)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_containers/hard_case_medical
	result = /obj/item/storage/briefcase/hard_case/medical
	reqs = list(/obj/item/stack/sheet/metal = 25)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_containers/hard_case_ammo
	result = /obj/item/storage/briefcase/hard_case/ammo
	reqs = list(/obj/item/stack/sheet/metal = 15)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_containers/storage_box
	result = /obj/item/storage/box
	reqs = list(/obj/item/stack/sheet/cardboard = 1)

/datum/crafting_recipe/eris/more_containers/bag_plasticbag
	result = /obj/item/storage/bag/plasticbag
	reqs = list(/obj/item/stack/sheet/mineral/plastic = 1)

/datum/crafting_recipe/eris/more_containers/bag_trash
	result = /obj/item/storage/bag/trash
	reqs = list(/obj/item/stack/sheet/mineral/plastic = 5, /obj/item/stack/cable_coil = 1)

/datum/crafting_recipe/eris/more_containers/glass_bucket
	result = /obj/item/reagent_containers/glass/bucket
	reqs = list(/obj/item/stack/sheet/mineral/plastic = 2)

/datum/crafting_recipe/eris/more_containers/item_folder
	result = /obj/item/folder
	reqs = list(/obj/item/stack/sheet/cardboard = 1)

/datum/crafting_recipe/eris/more_structure
	category = CAT_STRUCTURE

/datum/crafting_recipe/eris/more_structure/structure_barrier
	result = /obj/structure/barrier
	reqs = list(/obj/item/stack/sheet/metal = 10)

/datum/crafting_recipe/eris/more_structure/barrier_four_way
	result = /obj/structure/barrier/four_way
	reqs = list(/obj/item/stack/sheet/plasteel = 15)

/datum/crafting_recipe/eris/more_structure/barrier_hedgehog
	result = /obj/structure/barrier/hedgehog
	reqs = list(/obj/item/stack/sheet/metal = 15)

/datum/crafting_recipe/eris/more_structure/barrier_barbed_wire
	result = /obj/structure/barrier/barbed_wire
	reqs = list(/obj/item/stack/sheet/metal = 5)

/datum/crafting_recipe/eris/more_structure/barrier_ballistic
	result = /obj/structure/barrier/ballistic
	reqs = list(/obj/item/stack/sheet/plasteel = 20)

/datum/crafting_recipe/eris/more_structure/structure_kitchenspike
	result = /obj/structure/kitchenspike
	reqs = list(/obj/item/stack/rods = 3)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_structure/structure_janitorialcart
	result = /obj/structure/janitorialcart
	reqs = list(/obj/item/stack/rods = 20, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/plastic = 10)
	tool_behaviors = list(TOOL_SCREWDRIVER, TOOL_WRENCH)

/datum/crafting_recipe/eris/more_structure/structure_mopbucket
	result = /obj/structure/mopbucket
	reqs = list(/obj/item/stack/sheet/mineral/plastic = 15)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/more_robot
	category = CAT_ROBOT

/datum/crafting_recipe/eris/more_robot/robot_parts_l_arm
	result = /obj/item/robot_parts/l_arm
	reqs = list(/obj/item/stack/sheet/metal = 8, /obj/item/stack/cable_coil = 10)
	tool_behaviors = list(TOOL_WELDER, TOOL_WIRECUTTER, TOOL_MULTITOOL)

/datum/crafting_recipe/eris/more_robot/robot_parts_r_arm
	result = /obj/item/robot_parts/r_arm
	reqs = list(/obj/item/stack/sheet/metal = 8, /obj/item/stack/cable_coil = 10)
	tool_behaviors = list(TOOL_WELDER, TOOL_WIRECUTTER, TOOL_MULTITOOL)

/datum/crafting_recipe/eris/more_robot/robot_parts_l_leg
	result = /obj/item/robot_parts/l_leg
	reqs = list(/obj/item/stack/sheet/metal = 5, /obj/item/stack/cable_coil = 10)
	tool_behaviors = list(TOOL_WELDER, TOOL_WIRECUTTER, TOOL_MULTITOOL)

/datum/crafting_recipe/eris/more_robot/robot_parts_r_leg
	result = /obj/item/robot_parts/r_leg
	reqs = list(/obj/item/stack/sheet/metal = 5, /obj/item/stack/cable_coil = 10)
	tool_behaviors = list(TOOL_WELDER, TOOL_WIRECUTTER, TOOL_MULTITOOL)

/datum/crafting_recipe/eris/more_misc
	category = CAT_MISC

/datum/crafting_recipe/eris/more_misc/gauze_handmade
	result = /obj/item/stack/medical/heal_pack/gauze/handmade
	reqs = list(/obj/item/clothing/under = 1)

/datum/crafting_recipe/eris/more_misc/duct_tape_web
	result = /obj/item/duct_tape/web
	reqs = list(/obj/item/stack/medical/heal_pack/gauze/handmade = 3)
	structures = list(/obj/structure/spider_web = CRAFTING_STRUCTURE_CONSUME)

/datum/crafting_recipe/eris/more_misc/tool_mop
	result = /obj/item/tool/mop
	reqs = list(/obj/item/clothing/under = 1, /obj/item/stack/rods = 2)
	tool_behaviors = list(TOOL_WRENCH)

/datum/crafting_recipe/eris/more_misc/utensil_fork
	result = /obj/item/tool/kitchen/utensil/fork
	reqs = list(/obj/item/stack/sheet/metal = 1)

/datum/crafting_recipe/eris/more_misc/utensil_spoon
	result = /obj/item/tool/kitchen/utensil/spoon
	reqs = list(/obj/item/stack/sheet/metal = 1)

/datum/crafting_recipe/eris/more_misc/kitchen_knife
	result = /obj/item/tool/kitchen/knife
	reqs = list(/obj/item/stack/sheet/metal = 1)

/datum/crafting_recipe/eris/more_misc/kitchen_rollingpin
	result = /obj/item/tool/kitchen/rollingpin
	reqs = list(/obj/item/stack/sheet/wood = 2)

/datum/crafting_recipe/eris/more_misc/ashtray_bronze
	result = /obj/item/ashtray/bronze
	reqs = list(/obj/item/stack/sheet/metal = 1)

/obj/effect/spawner/random/makeshift_tool/Initialize(mapload)
	loot += list(
		/obj/item/weapon/baseballbat = 4,
		/obj/item/weapon/makeshift/meat_hook = 2,
		/obj/item/weapon/makeshift/butterfly_knife = 3,
		/obj/item/weapon/makeshift/toolmop = 2,
		/obj/item/weapon/twohanded/makeshift_axe/staff = 3,
		/obj/item/weapon/twohanded/spear/eris_glass = 2,
		/obj/item/weapon/twohanded/spear/eris_steel = 1,
		/obj/item/weapon/brass_knuckle/eris_steel = 2,
		/obj/item/makeshift_trap = 2,
		/obj/item/explosive/grenade/pipebomb = 1,
		/obj/item/ammo_kit = 2,
		/obj/item/clothing/suit/storage/makeshift_rig = 1,
	)
	return ..()

// A head with someone in it can still be put back on
/datum/crafting_recipe/eris/more_weapon_melee/makeshift_bone_club/check_requirements(mob/user, list/collected_requirements)
	for(var/obj/item/limb/head/skull in collected_requirements[/obj/item/limb/head])
		if(skull.brainmob)
			return FALSE
	return TRUE
