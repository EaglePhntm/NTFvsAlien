/obj/machinery/hydroponics/soil
	/// The sack this is dug up into
	var/sack_type = /obj/item/soil_sack

/obj/machinery/hydroponics/soil/examine(mob/user)
	. = ..()
	. += span_notice("<b>Right click</b> it with a shovel to put it in a sack.")

/obj/machinery/hydroponics/soil/attackby_alternate(obj/item/I, mob/user, params)
	var/obj/item/tool/shovel/shovel = I
	if(!istype(shovel) || shovel.folded)
		return ..()
	balloon_alert(user, "digging up soil...")
	playsound(src, 'sound/weapons/shovel.ogg', 25, TRUE)
	if(do_after(user, 3 SECONDS, TRUE, src, BUSY_ICON_BUILD) && !QDELETED(src))
		new sack_type(loc)
		qdel(src)
	return TRUE

/obj/machinery/hydroponics/soil/vermaculite
	name = "vermaculite growing medium"
	desc = "A plant bed made of light, expanded mineral granules. You can take three grafts from a plant in here, and grafts grow roots in it."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "soil_verm"
	tray_traits = TRAY_GRAFTS
	sack_type = /obj/item/soil_sack/vermaculite

/obj/machinery/hydroponics/soil/gel
	name = "hydrogel beads"
	desc = "A plant bed made of superabsorbent polymer beads, which hold onto their water for twice as long."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "soil_gel"
	tray_traits = TRAY_KEEPS_WATER
	sack_type = /obj/item/soil_sack/gel

/obj/machinery/hydroponics/soil/coir
	name = "korta root coir"
	desc = "A growing medium made from waste korta roots. Mushrooms of all kinds mature faster in it."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "soil_coir"
	tray_traits = TRAY_MUSHROOMS
	sack_type = /obj/item/soil_sack/coir

/obj/machinery/hydroponics/soil/worm
	name = "worm castings"
	desc = "A type of compost created by the humble worm. It keeps making its own nutrients."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "soil_worm"
	tray_traits = TRAY_SELF_FEEDING
	sack_type = /obj/item/soil_sack/worm

/obj/machinery/hydroponics/soil/rich
	name = "rich soil"
	desc = "A rich patch of dirt, usually used in gardens. Its nutrients last twice as long."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "rich_soil"
	tray_traits = TRAY_KEEPS_NUTRIENTS
	sack_type = /obj/item/soil_sack/rich

/// Soil to go
/obj/item/soil_sack
	name = "soil sack"
	desc = "A large plastic bag of garden soil. Empty it on the ground to have something to grow plants in."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "soil_sack"
	w_class = WEIGHT_CLASS_BULKY
	throw_range = 3
	var/soil_type = /obj/machinery/hydroponics/soil

/obj/item/soil_sack/afterattack(atom/target, mob/user, proximity)
	. = ..()
	var/turf/open/spot = target
	if(!proximity || !istype(spot) || isspaceturf(spot))
		return
	if((locate(/obj/machinery/hydroponics) in spot) || is_blocked_turf(spot))
		balloon_alert(user, "no room!")
		return
	if(!do_after(user, 1 SECONDS, TRUE, spot, BUSY_ICON_BUILD) || QDELETED(src) || (locate(/obj/machinery/hydroponics) in spot))
		return
	new soil_type(spot)
	playsound(spot, 'ntf_modular/sound/effects/soil_plop.ogg', 50, TRUE)
	qdel(src)

/obj/item/soil_sack/vermaculite
	name = "vermaculite sack"
	desc = "A sack of expanded mineral granules. You can take three grafts from a plant in this, and grafts grow roots in it."
	icon_state = "soil_sack_verm"
	soil_type = /obj/machinery/hydroponics/soil/vermaculite

/obj/item/soil_sack/gel
	name = "hydrogel bead sack"
	desc = "A sack of superabsorbent gel beads, which hold onto their water for twice as long as other soil."
	icon_state = "soil_sack_gel"
	soil_type = /obj/machinery/hydroponics/soil/gel

/obj/item/soil_sack/coir
	name = "korta coir sack"
	desc = "A sack of korta root coir. Mushrooms love it."
	icon_state = "soil_sack_coir"
	soil_type = /obj/machinery/hydroponics/soil/coir

/obj/item/soil_sack/worm
	name = "worm castings sack"
	desc = "A sack of vermicompost, also known as worm castings. Keeps making its own nutrients."
	icon_state = "soil_sack_worm"
	soil_type = /obj/machinery/hydroponics/soil/worm

/obj/item/soil_sack/rich
	name = "rich soil sack"
	desc = "A sack of rich black soil. Its nutrients last twice as long."
	soil_type = /obj/machinery/hydroponics/soil/rich
