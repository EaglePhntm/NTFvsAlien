// Adult fluid decals.

/obj/effect/decal/cleanable/blood/splatter/cum
	name = "human fluid"
	basecolor = "#ffffff"
	desc = "Some semen or something, yuck."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	alpha = 150
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/cum/dry()
	name = "dried [name]"
	desc = "Some semen or something, yuck. It seems to have dried."
	color = adjust_brightness(color, -75)
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/robotcum
	name = "synthetic fluid"
	basecolor = "#272727"
	desc = "It's literally oil-y cum."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/robotcum/dry()
	name = "dried [name]"
	desc = "It's literally oil-y cum. It seems to have dried."
	color = adjust_brightness(color, -75)
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/xenocum
	name = "xeno fluid"
	basecolor = "#62ff8a"
	desc = "Some acidic xeno semen or something, yuck."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/xenocum/dry()
	name = "dried [name]"
	desc = "Some semen or something, yuck. It seems to have dried."
	color = adjust_brightness(color, -75)
	layer = ABOVE_WEEDS_LAYER


/obj/effect/decal/cleanable/blood/splatter/girlcum
	name = "human fluid"
	basecolor = "#999999"
	desc = "Some pussy juice or something, yuck."
	random_icon_states = list("mgibbl1", "mgibbl2", "mgibbl3", "mgibbl4", "mgibbl5")
	alpha = 80
	amount = 2
	layer = ABOVE_WEEDS_LAYER

/obj/effect/decal/cleanable/blood/splatter/girlcum/dry()
	name = "dried [name]"
	desc = "Some pussy juice or something, yuck. It seems to have dried."
	color = adjust_brightness(color, -75)
