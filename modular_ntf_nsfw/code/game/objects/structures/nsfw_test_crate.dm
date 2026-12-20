// Admin-only test crate for the adult content module.
// It contains the adult items, and has deploy verbs for content that cannot be
// safely stored inside a crate (vendors, mobs, and structures).

/obj/structure/closet/crate/nsfw_test
	name = "NSFW test crate"
	desc = "An admin test crate packed with adult-module items. Right-click it to deploy test vendors, xenos, facehuggers, or structures around it."
	var/list/test_item_types = list(
		// Clothing and underwear
		/obj/item/clothing/under/dress/maid/sexy,
		/obj/item/clothing/under/lewd/chaps,
		/obj/item/clothing/under/lewd/corset,
		/obj/item/clothing/under/lewd/gear_harness,
		/obj/item/clothing/under/lewd/keyholesweater,
		/obj/item/clothing/under/lewd/panties,
		/obj/item/clothing/under/lewd/stripper,
		/obj/item/clothing/under/lewd/stripper/green,
		/obj/item/clothing/under/lewd/stripper/mankini,
		/obj/item/clothing/under/lewd/stripper/slutcurity,
		/obj/item/clothing/under/lewd/stripper/string,
		/obj/item/clothing/under/marine/sneaking,
		/obj/item/clothing/under/marine/sneaking/armoredsuit,
		/obj/item/clothing/under/marine/kzsneaking,
		/obj/item/clothing/underwear/bra/bra_kinky,
		/obj/item/clothing/underwear/bra/chastbra,
		/obj/item/clothing/underwear/bra/latex,
		/obj/item/clothing/underwear/bra/pasties,
		/obj/item/clothing/underwear/bra/pasties_alt,
		/obj/item/clothing/underwear/bra/shibari,
		/obj/item/clothing/underwear/bra/shibari_sleeves,
		/obj/item/clothing/underwear/socks/socks_latex,
		/obj/item/clothing/underwear/undies/female_kinky,
		/obj/item/clothing/underwear/undies/male_kinky,
		/obj/item/clothing/underwear/undies/panties_chastbelt,
		/obj/item/clothing/underwear/undies/panties_chastcage,
		/obj/item/clothing/underwear/undies/panties_latex,
		/obj/item/clothing/underwear/briefs/panties/kinky,
		/obj/item/clothing/underwear/shirt/leotard_turtleneck,
		/obj/item/clothing/underwear/shirt/leotard_turtleneck_sleeveless,
		/obj/item/clothing/glasses/hypno,
		/obj/item/clothing/suit/modular/xenonauten/light/bikini,
		/obj/item/clothing/resin_sack,
		/obj/item/clothing/suit/resin_bodysuit,
		// Armor and ERP event gear
		/obj/item/armor_module/armor/chest/marine/vsd_hardsuit/aphrodite,
		/obj/item/armor_module/storage/uniform/webbing/erp,
		/obj/item/clothing/head/tgmcberet/red2/erp,
		/obj/item/clothing/head/tgmcberet/red2/erp/masterprankster,
		/obj/item/clothing/shoes/clown_shoes/erp,
		/obj/item/clothing/suit/modular/rownin/erp,
		/obj/item/clothing/under/rank/clown/erp,
		/obj/item/encryptionkey/erp,
		/obj/item/radio/headset/distress/erp,
		/obj/item/explosive/grenade/creampie,
		/obj/item/weapon/gun/grenade_launcher/multinade_launcher/erp,
		// BDSM construction kits and bedrolls
		/obj/item/bdsm_bed_kit,
		/obj/item/construction_kit/bdsm/bed,
		/obj/item/construction_kit/bdsm/x_stand,
		/obj/item/construction_kit/pole,
		/obj/item/roller/bedroll/sec,
		/obj/item/roller/bedroll/sec/quik_clap,
		// Aphrotoxin and chemistry-related items
		/obj/item/reagent_containers/glass/bottle/aphrotoxin,
		/obj/item/reagent_containers/hypospray/advanced/aphrotoxin,
		/obj/item/reagent_containers/hypospray/autoinjector/aphrotoxin,
		/obj/item/reagent_containers/pill/aphrotoxin,
		/obj/item/storage/pill_bottle/aphrotoxin,
		/obj/item/explosive/grenade/smokebomb/aphrotoxin,
		/obj/item/storage/box/visual/grenade/aphrotoxin,
		/obj/item/explosive/grenade/bednade,
		/obj/item/mortal_shell/rocket/mlrs/aphro,
		/obj/item/mortal_shell/smoke/aphrotox,
		/obj/item/storage/box/mlrs_rockets/aphro,
		/obj/item/research_resource/humancum,
		/obj/item/research_resource/xenocum,
		// Facehugger items
		/obj/item/clothing/mask/facehugger,
		/obj/item/clothing/mask/facehugger/combat/chem_injector/aphrotoxin,
		/obj/item/clothing/mask/facehugger/combat/chem_injector/tricordrazine,
		/obj/item/clothing/mask/facehugger/latching,
		/obj/item/clothing/mask/facehugger/latching/clawer,
		/obj/item/clothing/mask/facehugger/latching/chemical/acid,
		/obj/item/clothing/mask/facehugger/latching/chemical/aphrotox,
		/obj/item/clothing/mask/facehugger/latching/chemical/medical,
		/obj/item/clothing/mask/facehugger/latching/chemical/neuro,
		/obj/item/clothing/mask/facehugger/latching/chemical/ozelomelyn,
		/obj/item/clothing/mask/facehugger/latching/chemical/resin,
		/obj/item/clothing/mask/facehugger/latching/chemical/tricordrazine,
		/obj/item/clothing/mask/facehugger/latching/friendly,
	)
	var/list/test_vendor_types = list(
		/obj/machinery/vending/uniform_supply,
		/obj/machinery/vending/medical,
		/obj/machinery/vending/MarineMed,
		/obj/machinery/vending/SyndiMed,
		/obj/machinery/vending/security,
		/obj/machinery/vending/armor_supply,
		/obj/machinery/vending/weapon,
	)
	var/list/test_xeno_types = list(
		/mob/living/carbon/xenomorph/baneling,
		/mob/living/carbon/xenomorph/boiler,
		/mob/living/carbon/xenomorph/carrier,
		/mob/living/carbon/xenomorph/defiler,
		/mob/living/carbon/xenomorph/spitter,
		/mob/living/carbon/xenomorph/runner/panther,
		/mob/living/carbon/xenomorph/chimera/phantom,
	)
	var/list/test_facehugger_types = list(
		/mob/living/carbon/xenomorph/facehugger,
		/mob/living/carbon/xenomorph/facehugger/chemical/aphrotoxin,
	)
	var/list/test_structure_types = list(
		/obj/structure/bed/nest/advanced,
		/obj/structure/bed/bdsm_bed,
		/obj/structure/bed/chair/x_stand,
		/obj/structure/stripper_pole,
	)

/obj/structure/closet/crate/nsfw_test/PopulateContents()
	for(var/item_type in test_item_types)
		new item_type(src)

/obj/structure/closet/crate/nsfw_test/proc/admin_check()
	if(!usr?.client || !check_rights(R_ADMIN, FALSE))
		if(usr)
			to_chat(usr, span_warning("Only admins can deploy test fixtures."))
		return FALSE
	return TRUE

/obj/structure/closet/crate/nsfw_test/proc/deploy_test_atoms(list/atom_types, radius)
	var/list/open_turfs = list()
	for(var/turf/open/candidate in range(radius, src))
		if(candidate == loc)
			continue
		var/blocked = FALSE
		for(var/atom/movable/obstacle in candidate)
			if(obstacle.density)
				blocked = TRUE
				break
		if(!blocked)
			open_turfs += candidate
	if(!length(open_turfs))
		return FALSE
	shuffle(open_turfs)
	var/index = 1
	for(var/atom_type in atom_types)
		new atom_type(open_turfs[(index - 1) % length(open_turfs) + 1])
		index++
	return TRUE

/obj/structure/closet/crate/nsfw_test/verb/deploy_vendors()
	set name = "Deploy Test Vendors"
	set category = "Admin"
	set src in view(1)
	if(!admin_check())
		return
	if(deploy_test_atoms(test_vendor_types, 2))
		to_chat(usr, span_notice("Deployed test vendors around [src]."))
	else
		to_chat(usr, span_warning("There is not enough open space around [src] to deploy the test vendors."))

/obj/structure/closet/crate/nsfw_test/verb/deploy_xenos()
	set name = "Deploy Test Xenos"
	set category = "Admin"
	set src in view(1)
	if(!admin_check())
		return
	if(deploy_test_atoms(test_xeno_types, 4))
		to_chat(usr, span_notice("Deployed test xenos around [src]."))
	else
		to_chat(usr, span_warning("There is not enough open space around [src] to deploy the test xenos."))

/obj/structure/closet/crate/nsfw_test/verb/deploy_facehuggers()
	set name = "Deploy Test Facehuggers"
	set category = "Admin"
	set src in view(1)
	if(!admin_check())
		return
	if(deploy_test_atoms(test_facehugger_types, 2))
		to_chat(usr, span_notice("Deployed test facehuggers around [src]."))
	else
		to_chat(usr, span_warning("There is not enough open space around [src] to deploy the test facehuggers."))

/obj/structure/closet/crate/nsfw_test/verb/deploy_structures()
	set name = "Deploy Test Structures"
	set category = "Admin"
	set src in view(1)
	if(!admin_check())
		return
	if(deploy_test_atoms(test_structure_types, 3))
		to_chat(usr, span_notice("Deployed test structures around [src]."))
	else
		to_chat(usr, span_warning("There is not enough open space around [src] to deploy the test structures."))
