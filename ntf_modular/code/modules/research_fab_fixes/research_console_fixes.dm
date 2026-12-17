/*
 * Research console fixes.
 *
 * - The medbay access it asked for was never checked. It's removed, so the console no longer
 *   claims a restriction it doesn't have.
 * - Putting a sample in an unbolted console no longer starts research. The UI already refused this;
 *   hitting the console with the sample skipped that check.
 * - Everyone with the console open sees research finish. The original refreshed the UI for `usr`,
 *   which means nothing inside a timer.
 * - Selling research credits reports the dropship points they give as well as the supply points.
 */

/obj/machinery/researchcomp
	req_access = null

/obj/machinery/researchcomp/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/research_resource) && !researching && !anchored)
		balloon_alert(user, "bolt it down first")
		return TRUE
	return ..()

/obj/machinery/researchcomp/finish_research()
	. = ..()
	update_static_data_for_all_viewers()

/obj/item/research_product/supply_export(faction_selling, mob/user)
	. = ..()
	for(var/datum/export_report/report AS in .)
		report.dropship_points = export_points
