/*
 * Painting exosuits. An exosuit painter paints parts, or a whole exosuit in maintenance.
 * An exosuit decal kit applies a decal the same way.
 */

/// Paints `parts` with an exosuit painter. Returns TRUE if the painter was used for it.
/// The painter's "Remove Color" mode puts the parts back to bare gunmetal.
/proc/paint_mech_parts(obj/item/toy/crayon/exosuit_painter/can, mob/user, list/parts, atom/target)
	if(!length(parts))
		return FALSE
	// Paint mode 4 is the painter's "Remove Color" (COLOR_REMOVAL in exosuit_painter.dm).
	var/new_color = can.paint_mode == 4 ? MECH_COLOR_GUNMETAL : can.paint_color
	if(!new_color)
		to_chat(user, span_warning("Pick a colour with [can] first (use it in hand)."))
		return FALSE
	var/cost = length(parts)
	if(can.charges < cost)
		to_chat(user, span_warning("[can] doesn't have enough paint left."))
		return FALSE
	can.charges -= cost
	for(var/obj/item/mech_part/part as anything in parts)
		part.set_part_color(new_color)
	playsound(target, 'sound/effects/spray.ogg', 50, TRUE)
	user.visible_message(span_notice("[user] sprays [target] with [can]."), span_notice("You paint [target]."))
	target.update_appearance()
	return TRUE

/// Applies a decal to `parts`. Returns TRUE on success.
/proc/decal_mech_parts(obj/item/mech_decal_kit/kit, mob/user, list/parts, atom/target)
	if(!length(parts))
		return FALSE
	for(var/obj/item/mech_part/part as anything in parts)
		part.decal = kit.selected_decal
		part.owner?.update_appearance()
	playsound(target, 'sound/effects/spray2.ogg', 50, TRUE)
	user.visible_message(span_notice("[user] applies a decal to [target]."), span_notice("You [kit.selected_decal ? "apply the [kit.selected_decal] decal to" : "strip the decals from"] [target]."))
	target.update_appearance()
	return TRUE

/// Exosuit decal kit. Use in hand to pick a decal, then use on a part, frame or exosuit.
/obj/item/mech_decal_kit
	name = "exosuit decal kit"
	desc = "A kit of stencils and adhesive films for decorating exosuits. Use it in hand to pick a pattern."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "labeler0"
	w_class = WEIGHT_CLASS_SMALL
	/// Decal from mech_decals.dmi, or null to remove decals.
	var/selected_decal

/obj/item/mech_decal_kit/examine(mob/user)
	. = ..()
	. += span_notice("Selected pattern: [selected_decal || "none (removes decals)"].")

/obj/item/mech_decal_kit/attack_self(mob/user)
	var/list/options = list("none" = image('icons/mob/radial.dmi', "delete"))
	for(var/decal in GLOB.modular_mech_decals)
		options[decal] = image('ntf_modular/icons/mecha/modular/mech_decals.dmi', decal)
	var/choice = show_radial_menu(user, src, options, require_near = TRUE, tooltips = TRUE)
	if(!choice || !user.modular_mech_can_reach(src))
		return
	selected_decal = choice == "none" ? null : choice
	to_chat(user, span_notice("You pick the [choice] pattern."))

// Loose parts.
/obj/item/mech_part/attackby(obj/item/tool, mob/user, params)
	if(istype(tool, /obj/item/toy/crayon/exosuit_painter))
		paint_mech_parts(tool, user, list(src), src)
		return TRUE
	if(istype(tool, /obj/item/mech_decal_kit))
		decal_mech_parts(tool, user, list(src), src)
		return TRUE
	return ..()

// Built exosuits can only be repainted with the maintenance panel open.
/obj/vehicle/sealed/mecha/modular/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/toy/crayon/exosuit_painter) || istype(W, /obj/item/mech_decal_kit))
		if(!parts_accessible())
			to_chat(user, span_warning("Open [src]'s maintenance panel to repaint it."))
			return TRUE
		if(istype(W, /obj/item/mech_decal_kit))
			decal_mech_parts(W, user, get_parts(), src)
		else
			paint_mech_parts(W, user, get_parts(), src)
		return TRUE
	return ..()
