// Adult fluid-derived research samples.

/obj/item/research_resource/humancum
	name = "Human genetic materials"
	desc = "Research grade human genetic material, could be useful to secure some funding."
	research_type = RES_HUMANCUM
	w_class = WEIGHT_CLASS_TINY
	color = "#ffffff"
	icon_state = "paint_white"
	reward_probs = list(
		RES_TIER_BASIC = 40,
		RES_TIER_COMMON = 10,
		RES_TIER_UNCOMMON = 5,
		RES_TIER_RARE = 1,
	) // Pretty decent chance to give nothing for your efforts, since humans are easier to find

/obj/item/research_resource/xenocum
	name = "Alien genetic materials"
	desc = "Research grade alien genetic material, could be useful to secure some funding."
	research_type = RES_XENOCUM
	w_class = WEIGHT_CLASS_TINY
	color = "#ffffff"
	icon_state = "paint_green"
	reward_probs = list(
		RES_TIER_BASIC = 100,
		RES_TIER_COMMON = 30,
		RES_TIER_UNCOMMON = 20,
		RES_TIER_RARE = 5,
	)
