// Adult job flavour restored from the original base job procs. The base job
// procs carry sanitized text, so call the generic parent job proc directly
// instead of appending the adult text to the sanitized version.

/datum/job/cult/get_spawn_message_information(mob/M)
	. = call(src, /datum/job/proc/get_spawn_message_information)(M)
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"As a Xeno cultist, you are an ex worker of the colonies or a defector from one of the main factions. Whatever your reasons, you are now a servant of Xenomorphs and the cult of evolution, xenomorphs, the overevolved beings that you must serve.
You can understand but not speak xeno language but they can understand your language already, Obey your Xenomorph masters.
You hear the hivemind, and can speak to the hive and the rest of the cult through it. Start your message with <b>:a</b> or <b>.a</b> to do so.
Your primary goal is to serve the hive, and ultimate goal is to liberate the colonies from all forces so the Xenos may reclaim the lands, and breed your kind forever until they are ascended into xenohood aswell by dying in birth."}

//Cultist
/datum/job/cult/messiah/get_spawn_message_information(mob/M)
	. = call(src, /datum/job/proc/get_spawn_message_information)(M)
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"You are the current great leader of the cult of evolution, lead your cult from safety and comfort, get them to kidnap people for breeding and probably sacrifice after,
	or at the same time, whatever you want, you can do it. Well you are still below the queen and the queen mother of the hive."}

//used for modes like colony fall
/datum/job/cult/liaison_cult/get_spawn_message_information(mob/M)
	. = call(src, /datum/job/proc/get_spawn_message_information)(M)
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"As a representative of Cult of Evolution you are expected to not spill any secrets and stay loyal to the cause at all times.
You are expected to make sure the operations are functioning as intended with the interests of Cult and resolve external and internal issues.
Your primary job is to build good relations, protect the interests of the cult and report critical events to Cult Leadership. Follow regular game rules unless told otherwise by your superiors.
Use a fax machine to communicate with grand temple or to acquire new directives when in doubt. You may not receive anything back (especially if the game staff is absent or otherwise busy), and this is normal.
Cult is formed out of people realizing the evolutionary superiority of xenomorphs or people brainwashed into thinking so or... not thinking at all, becoming breed stock. Various reasons but one cause...
To serve the xenomorphs and join the ascended ones. (willingly or not, depends on the person.)"}
