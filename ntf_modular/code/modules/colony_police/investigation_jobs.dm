// Roles that visit the colony with a CMB investigation. They have no slots of their own.

/datum/job/icc/security/k99_handler
	title = CMB_K99_HANDLER
	paygrade = "CMBK"
	comm_title = "CMBK"
	total_positions = 0
	job_flags = JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_CAN_SEE_ORDERS
	jobworth = list()
	outfit = /datum/outfit/job/icc_security/k99_handler
	shadow_languages = list(/datum/language/machine)
	html_description = {"
		<b>Difficulty</b>: Easy<br /><br />
		<b>You answer to the</b> CMB Marshal<br /><br />
		<b>Duty</b>: Work with a K-99, a robot dog that smells drugs. You're the only marshal who understands it.
	"}

/datum/job/icc/security/k99_handler/New()
	. = ..()
	GLOB.paygrade_overrides["CMBK"] = list("HNDLR", "Handler")

/datum/job/icc/security/k99_handler/get_spawn_message_information(mob/M)
	. = ..()
	. += "You understand the <b>K-99</b>'s beeps, also on the radio, so pass on what it finds. It smells drugs on people, in bags and in lockers. Repair it with your <b>welding tool</b>, even if it was shut down."

/datum/outfit/job/icc_security/k99_handler
	name = "CMB K-99 Handler"
	jobtype = /datum/job/icc/security/k99_handler

	head = /obj/item/clothing/head/soft/green
	suit_store = /obj/item/storage/holster/belt/pistol/m4a3/full

	backpack_contents = list(
		/obj/item/evidencebag = 3,
		/obj/item/tool/weldingtool = 1,
		/obj/item/clothing/glasses/welding = 1,
		/obj/item/stack/medical/heal_pack/gauze = 1,
		/obj/item/tool/crowbar = 1,
	)

/datum/skills/ufc_observer
	name = "UFC Observer"
	combat = SKILL_COMBAT_DEFAULT
	pistols = SKILL_PISTOLS_TRAINED
	medical = SKILL_MEDICAL_COMPETENT
	surgery = SKILL_SURGERY_AMATEUR

/datum/job/ufc_observer
	title = UFC_OBSERVER
	paygrade = "UFCO"
	comm_title = "UFCO"
	job_category = JOB_CAT_ICC
	faction = FACTION_ICC
	supervisors = "the United Free Cities"
	access = list(ACCESS_ICC_PREP, ACCESS_ICC_SECURITY, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_SECURITY, ACCESS_CIVILIAN_MEDICAL)
	minimal_access = list(ACCESS_ICC_PREP, ACCESS_ICC_SECURITY, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_SECURITY, ACCESS_CIVILIAN_MEDICAL)
	skills_type = /datum/skills/ufc_observer
	minimap_icon = "icc"
	job_flags = JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_CAN_SEE_ORDERS
	outfit = /datum/outfit/job/ufc_observer
	html_description = {"
		<b>Difficulty</b>: Easy<br /><br />
		<b>You answer to the</b> United Free Cities<br /><br />
		<b>Duty</b>: Watch how the marshals treat the colony, and treat anyone who gets hurt.
	"}

/datum/job/ufc_observer/New()
	. = ..()
	GLOB.paygrade_overrides["UFCO"] = list("OBS", "Observer")

/datum/job/ufc_observer/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"The <b>United Free Cities</b> sent you along to see that the Colonial Marshals follow the law here.
You don't give them orders. Watch arrests and searches, and speak up when somebody's rights are ignored.
You also carry <b>medical supplies</b>. Treat anyone who needs it, whichever side they're on. Your pistol is only for protecting yourself.
Talk to the marshals with <b>[RADIO_TOKEN_CMB]</b> on your headset."}

/datum/outfit/job/ufc_observer
	name = "UFC Observer"
	jobtype = /datum/job/ufc_observer

	id = /obj/item/card/id/silver
	ears = /obj/item/radio/headset/mainship/marine/icc/cmb
	w_uniform = /obj/item/clothing/under/liaison_suit/formal
	wear_suit = /obj/item/clothing/suit/storage/labcoat/paramedic
	head = /obj/item/clothing/head/soft/blue
	shoes = /obj/item/clothing/shoes/marine/full
	gloves = /obj/item/clothing/gloves/latex
	glasses = /obj/item/clothing/glasses/hud/health
	belt = /obj/item/storage/holster/belt/pistol/m4a3/vp78
	back = /obj/item/storage/backpack/satchel/norm
	l_pocket = /obj/item/healthanalyzer
	r_pocket = /obj/item/flashlight
	l_hand = /obj/item/storage/firstaid/adv

	backpack_contents = list(
		/obj/item/stack/medical/heal_pack/advanced/bruise_pack = 1,
		/obj/item/stack/medical/heal_pack/advanced/burn_pack = 1,
		/obj/item/clipboard = 1,
		/obj/item/paper = 3,
		/obj/item/tool/pen = 1,
		/obj/item/camera = 1,
		/obj/item/taperecorder = 1,
	)
