// The marshals' radio channel, which the colony's security guards also hear.

/obj/item/encryptionkey/cmb/guard
	name = "security guard encryption key"
	channels = list(RADIO_CHANNEL_CMB = TRUE)

/obj/item/radio/headset/survivor/security
	name = "security guard headset"
	desc = "A colonist's headset that also reaches the Colonial Marshals."
	icon_state = "sec_headset"
	keyslot = /obj/item/encryptionkey/cmb/guard

/datum/outfit/job/survivor/security
	ears = /obj/item/radio/headset/survivor/security

/datum/job/survivor/security/get_spawn_message_information(mob/M)
	. = ..()
	. += "Your headset also reaches the <b>Colonial Marshals</b>, the colony's police. Talk to them with <b>[RADIO_TOKEN_CMB]</b>."

/obj/item/radio/cmb_alert
	name = "CMB Dispatch"
	frequency = FREQ_CMB
	freerange = TRUE
	listening = FALSE

/**
 * Puts an automatic message on the marshals' radio. Works everywhere, even without telecomms.
 * It's shown as is, so anything a player typed has to be encoded already.
 *
 * * message - What it says.
 * * source - Where it happened. The name of the area is added to the end. Optional.
 * * sender - Who seems to be talking.
 */
/proc/cmb_radio_alert(message, atom/source, sender = "CMB Dispatch")
	if(!message)
		return
	var/area/place = source ? get_area(source) : null
	var/obj/item/radio/cmb_alert/radio = new
	radio.name = sender
	radio.independent = TRUE // Radios without an encryption key turn this off when they're made.
	radio.talk_into(radio, "[message][place ? " Location: [place.name]." : ""]")
	QDEL_IN(radio, 5 SECONDS)
