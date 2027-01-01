/*
 * Help for writing on paper, and making sure that logos show up wherever paper is read.
 * The tags themselves are in code/__HELPERS/pencode.dm.
 */

/// Sends the pictures that paper can have on it.
/proc/send_paper_images(mob/user)
	if(!user?.client)
		return
	var/datum/asset/paper_asset = get_asset_datum(/datum/asset/simple/paper)
	paper_asset.send(user)

/obj/item/paper/updateinfolinks()
	. = ..()
	info_links += " <font face=\"[deffont]\"><A href='byond://?src=[text_ref(src)];pencode_help=1'>help</A></font>"

/obj/item/paper/Topic(href, href_list)
	if(href_list["pencode_help"])
		openhelp(usr)
		return
	send_paper_images(usr)
	return ..()

/obj/item/paper/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/tool/pen) || istype(I, /obj/item/toy/crayon))
		send_paper_images(user)
	return ..()

/obj/item/paper_bundle/attack_self(mob/user)
	send_paper_images(user)
	return ..()

/obj/item/clipboard/Topic(href, href_list)
	if(href_list["read"])
		send_paper_images(usr)
	return ..()

/obj/item/paper/openhelp(mob/user)
	var/list/for_everything = list(
		"\[b\]text\[/b\]" = "<b>Bold</b>",
		"\[i\]text\[/i\]" = "<i>Italic</i>",
		"\[u\]text\[/u\]" = "<u>Underlined</u>",
		"\[large\]text\[/large\]" = "<font size='4'>Large</font>",
		"\[h1\]text\[/h1\]" = "A heading. \[h2\] and \[h3\] are smaller.",
		"\[center\]text\[/center\]" = "Puts the text in the middle",
		"\[br\]" = "A new line. Pressing Enter works too.",
		"\[sign\]" = "Your signature",
		"\[field\]" = "A blank that can be filled in later. Good for forms.",
		"\[date\] \[time\]" = "The date and time",
		"\[mapname\] \[shipname\]" = "The name of the ground map and the ship",
		"\[redacted\]" = "A blacked out word",
	)
	var/list/for_pens = list(
		"\[small\]text\[/small\]" = "<font size='1'>Small</font>",
		"\[fontred\]text\[/font\]" = "<span style='color: red'>Red</span>. Also \[fontblue\] and \[fontgreen\].",
		"\[hr\]" = "A line across the page",
		"\[list\]\[*\]one\[*\]two\[/list\]" = "<ul><li>one<li>two</ul>",
		"\[table\]<br>\[row\]\[cell\]Name\[cell\]Rank<br>\[row\]\[cell\]Ada\[cell\]Sergeant<br>\[/table\]" = "<table border='1' cellspacing='0' cellpadding='3'><tr><td>Name<td>Rank<tr><td>Ada<td>Sergeant</table>",
		"\[grid\] ... \[/grid\]" = "The same, without lines",
		"\[pre\]text\[/pre\]" = "Keeps your spacing as typed",
		"\[logo\] \[tgmclogo\]" = "Logos",
	)
	var/body = "<center><b>Pens and crayons</b></center>[pencode_help_table(for_everything)]<br><center><b>Pens only</b></center>[pencode_help_table(for_pens)]"
	user << browse(HTML_SKELETON_TITLE("Writing help", body), "window=paper_help;size=520x680")

/obj/item/paper/proc/pencode_help_table(list/tags)
	. = "<table width='100%' cellpadding='4'>"
	for(var/tag in tags)
		. += "<tr><td width='50%'><code>[tag]</code></td><td>[tags[tag]]</td></tr>"
	. += "</table>"

#if defined(UNIT_TESTS)

/// Pens can use every tag, crayons only the simple ones.
/datum/unit_test/pencode

/datum/unit_test/pencode/Run()
	var/source = "\[list\]\[*\]one\[/list\]\[hr\]\[table\]\n\[row\]\[cell\]a\[/table\]\[b\]bold\[/b\]"
	var/with_pen = parse_pencode(source)
	for(var/expected in list("<ul><li>one</ul>", "<hr />", "<td>a</td>", "<b>bold</b>"))
		TEST_ASSERT(findtext(with_pen, expected), "A pen didn't write [expected]")
	TEST_ASSERT(!findtext(with_pen, "<br />"), "A new line inside a table left a gap above it")
	var/with_crayon = parse_pencode(source, is_crayon = TRUE)
	TEST_ASSERT(findtext(with_crayon, "<b>bold</b>"), "A crayon can't write in bold")
	for(var/blocked in list("<ul>", "<hr", "<table", "\["))
		TEST_ASSERT(!findtext(with_crayon, blocked), "A crayon wrote [blocked]")

#endif
