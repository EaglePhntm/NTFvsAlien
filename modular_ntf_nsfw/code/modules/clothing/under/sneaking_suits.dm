// Restore the adult/fetish variants of the NTF and KN stealth suits.
// The base suit override cycles only the non-adult variants. Call the atom parent
// explicitly so this override does not run the base suit proc a second time.

/obj/item/clothing/under/marine/sneaking/AltRightClick(mob/user)
	. = call(src, /atom/proc/AltRightClick)(user)
	icon = 'ntf_modular/icons/obj/clothing/uniforms/uniforms.dmi'
	worn_icon_list = list(slot_w_uniform_str = 'ntf_modular/icons/mob/clothing/uniforms/marine_uniforms.dmi')
	variant ++
	shows_top_genital = FALSE
	shows_butt = FALSE
	shows_bottom_genital = FALSE
	if(variant == 7)
		variant = 1
	switch(variant)
		if(1)
			name = "NTF Infiltration Uniform"
			desc = "An extremely expensive sneaking suit created by a Ninetails Corporation for high risk stealth missions, made with several layers of a nano-fiber that, while light, molds to the wearer's body shape and hardens protecting them. Only provided rarely to most successful Senior Operatives or higher. This uniform allows you to walk quietly and crawl through vents with ALT-CLICK. To change the variant of the suit, ALT-CLICK on it."
			icon_state = "sneak"
		if(2)
			name = "NTC Spec-Ops Tactical T-Back Leotard"
			desc = "An extremely expensive sneaking leotard with extra skin-showing properties created by an Ninetails Corporation for high risk missions with high risk clothes, made with several layers of a nano-fiber that, while light, molds to the wearer's body shape and hardens protecting them. Only provided rarely to most successful Senior Operatives or higher. This leotard allows you to walk quietly and crawl through vents with ALT-CLICK"
			icon_state = "sneak_leotard"
			shows_butt = TRUE
		if(3)
			name = "NTC Spec-Ops Tactical String bikini"
			desc = "An extremely expensive sneaking... string bikini? with ultra-extra skin-showing properties created by an Ninetails Corporation for high risk missions with highest risk clothes, made with several layers of a nano-fiber that, while light-- It doesn't even matter, it practically doesn't exist, guess the sneakiest suit of all so far. This bikini allows you to walk quietly and crawl through vents with ALT-CLICK"
			icon_state = "sneak_kini"
			shows_butt = TRUE
		if(4)
			name = "executive suit"
			desc = "An extremely expensive looking formal uniform that seems to have toughened, kevlar or maybe another material fabric... Reminds you of john wick's suit but nowhere near as bulletproof."
			icon_state = "sneak_suit"
		if(5)
			name = "executive suit"
			desc = "An extremely expensive looking formal uniform with a short, side split skirt that seems to have toughened, kevlar or maybe another material fabric... Reminds you of john wick's suit but nowhere near as bulletproof."
			icon_state = "sneak_suitskirt"
		if(6)
			name = "sneaking harness"
			desc = "You are pretty much naked for maximum stealth, almost a NAKED SNAKE through the vents and all, good luck. This uniform allows you to walk quietly and crawl through vents with ALT-CLICK. To change the variant of the suit, ALT-CLICK on it."
			icon = 'modular_ntf_nsfw/icons/obj/clothing/uniforms/lewdclothes.dmi'
			icon_state = "gear_harness"
			worn_icon_list = list(slot_w_uniform_str = 'modular_ntf_nsfw/icons/mob/clothing/uniforms/lewdclothes.dmi')
			worn_icon_state = "gear_harness"
			shows_top_genital = TRUE
			shows_butt = TRUE
			shows_bottom_genital = TRUE
	update_icon()
	update_clothing_icon()

/obj/item/clothing/under/marine/kzsneaking/AltRightClick(mob/user)
	. = call(src, /atom/proc/AltRightClick)(user)
	icon = 'ntf_modular/icons/obj/clothing/uniforms/uniforms.dmi'
	worn_icon_list = list(slot_w_uniform_str = 'ntf_modular/icons/mob/clothing/uniforms/marine_uniforms.dmi')
	variant ++
	shows_top_genital = FALSE
	shows_butt = FALSE
	shows_bottom_genital = FALSE
	if(variant == 7)
		variant = 1
	switch(variant)
		if(1)
			name = "KN Covert Outfit"
			desc = "A costly stealth outfit devised by the Kurogane Zaibatsu Counterintelligence intended for covert operations. The uniform is created with layers of light nano-fibers, allowing the wearer to mold their body into tight spaces. Parts of the armor have light amounts of kevlar interweaving with nano-fibers, impacting the speed of the average NTF variant. The uniform allows you to walk quietly and crawl through vents with ALT-CLICK. To change the variant of the suit, ALT-RIGHTCLICK on it."
			icon_state = "sneak"
		if(2)
			name = "KN Counterintel Tactical T-Back Leotard"
			desc = "An extremely expensive sneaking leotard with extra skin-showing properties created by the Kurogane Zaibatsu for high risk tasking with high risk clothes, made with several layers of a nano-fiber that, while light, molds to the wearer's body shape and hardens protecting them. This leotard allows you to walk quietly and crawl through vents with ALT-CLICK"
			icon_state = "sneak_leotard"
			shows_butt = TRUE
		if(3)
			name = "KN Counterintel Tactical String bikini"
			desc = "An extremely expensive sneaking... string bikini? with ultra-extra skin-showing properties created by the Kurogane Zaibatsu for high risk tasking with highest risk clothes, made with several layers of a nano-fiber that, while light-- It doesn't even matter, it practically doesn't exist, guess the sneakiest suit of all so far. This bikini allows you to walk quietly and crawl through vents with ALT-CLICK"
			icon_state = "sneak_kini"
			shows_butt = TRUE
		if(4)
			name = "executive suit"
			desc = "An extremely expensive looking formal uniform that seems to have toughened, kevlar or maybe another material fabric... Reminds you of john wick's suit but nowhere near as bulletproof."
			icon_state = "sneak_suit"
		if(5)
			name = "executive suit"
			desc = "An extremely expensive looking formal uniform with a short, side split skirt that seems to have toughened, kevlar or maybe another material fabric... Reminds you of john wick's suit but nowhere near as bulletproof."
			icon_state = "sneak_suitskirt"
		if(6)
			name = "sneaking harness"
			desc = "You are pretty much naked for maximum stealth, almost a NAKED SNAKE through the vents and all, good luck. This uniform allows you to walk quietly and crawl through vents with ALT-CLICK. To change the variant of the suit, ALT-CLICK on it."
			icon = 'modular_ntf_nsfw/icons/obj/clothing/uniforms/lewdclothes.dmi'
			icon_state = "gear_harness"
			worn_icon_list = list(slot_w_uniform_str = 'modular_ntf_nsfw/icons/mob/clothing/uniforms/lewdclothes.dmi')
			worn_icon_state = "gear_harness"
			shows_top_genital = TRUE
			shows_butt = TRUE
			shows_bottom_genital = TRUE
	update_icon()
	update_clothing_icon()
