/**
 * The Cult of Evolution used to live under the CLF's name, so older maps and saved loadouts still hold cult typepaths spelled with "clf".
 * Reads a typepath from text, sending the old spelling to the cult type that replaced it.
 */
/proc/renamed_text2path(path_text)
	. = text2path(path_text)
	if(. || !istext(path_text) || path_text[1] != "/" || !findtext(path_text, "clf"))
		return
	return text2path(replacetext(path_text, "clf", "cult"))
