/*
/mob/proc/get_iff_signal()
	var/obj/item/card/id/id = get_idcard()
	return id?.iff_signal
*/
//ntf
/mob/proc/get_iff_signal()
	return faction

/mob/living/silicon/ai/get_iff_signal()
	return NONE

/mob/camera/aiEye/get_iff_signal()
	if(ai)
		return ai.get_iff_signal()
	return NONE
