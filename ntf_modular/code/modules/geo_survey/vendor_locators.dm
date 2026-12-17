/*
 * Makes survey locators easy to come by: every vendor that sells plain binoculars (the marine and
 * SOM gear vendors' "Utility" tabs, among others) also sells survey locators, right after them and
 * in the same amount. Done on the vendor's stock list before it builds its inventory, so no vendor
 * file needs editing and new vendors that sell binoculars pick it up too.
 */

/obj/machinery/vending/Initialize(mapload, ...)
	geo_add_locators(products)
	return ..()

/// Adds survey locators next to plain binoculars in a vendor stock list, recursing into category lists.
/proc/geo_add_locators(list/stock)
	if(!islist(stock))
		return
	var/binocular_index = stock.Find(/obj/item/binoculars)
	if(binocular_index && !stock.Find(/obj/item/survey_locator))
		var/amount = stock[/obj/item/binoculars]
		stock.Insert(binocular_index + 1, /obj/item/survey_locator)
		stock[/obj/item/survey_locator] = amount
	for(var/key in stock)
		if(!istext(key))
			continue
		var/list/category = stock[key]
		if(islist(category))
			geo_add_locators(category)
