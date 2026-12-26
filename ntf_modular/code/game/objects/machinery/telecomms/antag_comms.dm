//i give up, this dont work, except cult for some fucking reason

//CM/ICC
/obj/machinery/telecomms/bus/preset_four/cm
	id = "Bus cm"
	freq_listening = list(FREQ_ICC, FREQ_CMB)
	autolinkers = list("processor4_cm", "common_cm")

/obj/machinery/telecomms/processor/preset_four/cm
	id = "Processor cm 4"
	autolinkers = list("processor4_cm")

/obj/machinery/telecomms/server/presets/common/cm
	id = "Common Server CM"
	freq_listening = list(FREQ_ICC, FREQ_CMB)
	autolinkers = list("common_cm")

/obj/machinery/telecomms/hub/preset/cm
	id = "Hub CM"
	autolinkers = list("hub_cm", "relay", "s_relay", "common_cm",
	"receiverA_cm", "receiverB_cm", "broadcasterA_cm")

/obj/machinery/telecomms/receiver/preset_right/cm
	id = "Receiver B cm"
	autolinkers = list("receiverB_cm") // link to relay
	freq_listening = list(FREQ_ICC, FREQ_CMB)

/obj/machinery/telecomms/broadcaster/preset_left/cm
	id = "Broadcaster A cm"
	network = "tcommsat"
	autolinkers = list("broadcasterA_cm")

/obj/machinery/telecomms/allinone/cm
	freq_listening = list(FREQ_ICC, FREQ_CMB)


//KN

/obj/machinery/telecomms/bus/preset_four/kn
	id = "Bus kn"
	freq_listening = list(FREQ_VSD)
	autolinkers = list("processor4_kz", "common_kz")

/obj/machinery/telecomms/processor/preset_four/kn
	id = "Processor kn 4"
	autolinkers = list("processor4_kz")

/obj/machinery/telecomms/server/presets/common/kn
	id = "Common Server KN"
	freq_listening = list(FREQ_VSD)
	autolinkers = list("common_kz")

/obj/machinery/telecomms/hub/preset/kn
	id = "Hub KN"
	autolinkers = list("hub_kz", "relay", "s_relay", "common_kz",
	"receiverA_kz", "receiverB_kz", "broadcasterA_kz")

/obj/machinery/telecomms/receiver/preset_right/kn
	id = "Receiver B kn"
	autolinkers = list("receiverB_kz") // link to relay
	freq_listening = list(FREQ_VSD)

/obj/machinery/telecomms/broadcaster/preset_left/kn
	id = "Broadcaster A kn"
	network = "tcommsat"
	autolinkers = list("broadcasterA_kz")

/obj/machinery/telecomms/allinone/kn
	freq_listening = list(FREQ_VSD)

//Cult

/obj/machinery/telecomms/bus/preset_four/cult
	id = "Bus cult"
	freq_listening = list(FREQ_COLONIST)
	autolinkers = list("processor4_cult", "common_cult")

/obj/machinery/telecomms/processor/preset_four/cult
	id = "Processor cult 4"
	autolinkers = list("processor4_cult")

/obj/machinery/telecomms/server/presets/common/cult
	id = "Common Server Cult"
	freq_listening = list(FREQ_COLONIST)
	autolinkers = list("common_cult")

/obj/machinery/telecomms/hub/preset/cult
	id = "Hub Cult"
	autolinkers = list("hub_cult", "relay", "s_relay", "common_cult",
	"receiverA_cult", "receiverB_cult", "broadcasterA_cult")

/obj/machinery/telecomms/receiver/preset_right/cult
	id = "Receiver B cult"
	autolinkers = list("receiverB_cult") // link to relay
	freq_listening = list(FREQ_COLONIST)

/obj/machinery/telecomms/broadcaster/preset_left/cult
	id = "Broadcaster A cult"
	network = "tcommsat"
	autolinkers = list("broadcasterA_cult")

/obj/machinery/telecomms/allinone/cult
	freq_listening = list(FREQ_COLONIST)

//PMC

/obj/machinery/telecomms/bus/preset_four/pmc
	id = "Bus pmc"
	freq_listening = list(FREQ_PMC)
	autolinkers = list("processor4_pmc", "common_pmc")

/obj/machinery/telecomms/processor/preset_four/pmc
	id = "Processor pmc 4"
	autolinkers = list("processor4_pmc")

/obj/machinery/telecomms/server/presets/common/pmc
	id = "Common Server PMC"
	freq_listening = list(FREQ_PMC)
	autolinkers = list("common_pmc")

/obj/machinery/telecomms/hub/preset/pmc
	id = "Hub PMC"
	autolinkers = list("hub_pmc", "relay", "s_relay", "common_pmc",
	"receiverA_pmc", "receiverB_pmc", "broadcasterA_pmc")

/obj/machinery/telecomms/receiver/preset_right/pmc
	id = "Receiver B pmc"
	autolinkers = list("receiverB_pmc") // link to relay
	freq_listening = list(FREQ_PMC)

/obj/machinery/telecomms/broadcaster/preset_left/pmc
	id = "Broadcaster A pmc"
	network = "tcommsat"
	autolinkers = list("broadcasterA_pmc")

/obj/machinery/telecomms/allinone/pmc
	freq_listening = list(FREQ_PMC)
