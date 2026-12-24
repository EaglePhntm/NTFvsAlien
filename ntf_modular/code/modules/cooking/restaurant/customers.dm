// Who visits the restaurant, ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.

/datum/customer_data
	/// The types of food this robot likes in an assoc list of venue type | weighted list
	var/list/orderable_objects = list()
	/// How long they wait for their meal
	var/total_patience = 10 MINUTES
	var/list/found_seat_lines = list("I found a seat")
	var/list/cant_find_seat_lines = list("I did not find a seat")
	var/list/leave_mad_lines = list("Leaving without food")
	var/list/leave_happy_lines = list("Leaving with food")
	var/list/wait_for_food_lines = list("I'm still waiting for food")
	/// Line when pulled along
	var/friendly_pull_line = "Where are we going?"
	/// Lines when harassed, the third time they fight back
	var/first_warning_line = "Don't touch me!"
	var/second_warning_line = "This is your last warning!"
	var/self_defense_line = "Omae wa mo, shinderou."
	var/wrong_item_line = "No, I don't want that."
	var/list/clothing_sets = list("amerifat_clothes")
	var/list/name_prefixes
	var/base_icon_state = "amerifat"
	var/speech_sound = 'ntf_modular/sound/tourist/tourist_talk.ogg'
	/// Do they only show up once?
	var/is_unique = FALSE
	/// Do they leave happy with hearts?
	var/hearts = FALSE

/// Can this customer show up here?
/datum/customer_data/proc/can_use(obj/machinery/restaurant_portal/portal)
	return TRUE

/// The whole gag is taking off your hat and giving it to the customer, so only show up if that can happen
/datum/customer_data/moth/can_use(obj/machinery/restaurant_portal/portal)
	var/mob/living/carbon/human/buffet = portal.opened_by?.resolve()
	return istype(buffet) && (buffet.head || buffet.gloves || buffet.shoes)

/datum/customer_data/american
	found_seat_lines = list("I hope there's a seat that supports my weight.", "I hope I can bring my gun in here.", "I hope they have the triple deluxe fatty burger.", "I just love the culture here.")
	cant_find_seat_lines = list("I'm so tired from standing...", "I have chronic back pain, please hurry up and get me a seat!", "I'm not going to tip if I don't get a seat.")
	leave_mad_lines = list("NO TIP FOR YOU. GOODBYE!", "At least at SpaceDonalds they serve their food FAST!", "This venue is horrendous!", "I will speak to your manager!", "I'll be sure to leave a bad Yelp review.")
	leave_happy_lines = list("An extra tip for you my friend.", "Thanks for the great food!", "Diabetes is a myth anyway!")
	wait_for_food_lines = list("Listen buddy, I'm getting real impatient over here!", "I've been waiting for ages...")
	friendly_pull_line = "Where are you taking me? Not to medbay I hope, I don't have insurance."
	first_warning_line = "Don't tread on me!"
	second_warning_line = "Last chance buddy! Don't tread on me!"
	self_defense_line = "CASTLE DOCTRINE ACTIVATED!"

	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/reagent_containers/food/snacks/burger/plain = 25,
			/obj/item/reagent_containers/food/snacks/burger/cheese = 15,
			/obj/item/reagent_containers/food/snacks/burger/superbite = 1,
			/obj/item/food/butter/on_a_stick = 8,
			/obj/item/reagent_containers/food/snacks/fries = 10,
			/obj/item/reagent_containers/food/snacks/cheesyfries = 6,
			/obj/item/reagent_containers/food/snacks/sliceable/pastries/applepie = 4,
			/obj/item/reagent_containers/food/snacks/sliceable/pastries/pumpkinpie = 2,
			/obj/item/reagent_containers/food/snacks/hotdog = 8,
			/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/pineapple = 1,
			/obj/item/reagent_containers/food/snacks/burger/baconburger = 10,
			/obj/item/food/pancakes = 4,
			/obj/item/food/eggsausage = 5,
			/datum/custom_order/icecream = 14,
			/obj/item/food/danish_hotdog = 3,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/beer = 25,
			/datum/reagent/consumable/ethanol/b52 = 6,
			/datum/reagent/consumable/ethanol/manhattan = 3,
			/datum/reagent/consumable/ethanol/old_fashioned = 3,
			/datum/reagent/consumable/ethanol/atomicbomb = 1,
		),
	)

/datum/customer_data/italian
	name_prefixes = list("Centuri", "Don", "Mob", "Pasta", "Pizza", "Rome", "Venice", "Vespa")
	base_icon_state = "italian"
	clothing_sets = list("italian_pison", "italian_godfather")

	found_seat_lines = list("What a wonderful place to sit.", "I hope they serve it like-a my momma used to make it.")
	cant_find_seat_lines = list("Mamma mia! I just want a seat!", "Why-a you making me stand here?")
	leave_mad_lines = list("I have-a not seen-a this much disrespect in years!", "What-a horrendous establishment!")
	leave_happy_lines = list("That's amoreee!", "Just like momma used to make it!")
	wait_for_food_lines = list("I'ma so hungry...")
	friendly_pull_line = "No-a I'm a hungry! I don't want to go anywhere."
	first_warning_line = "Do not-a touch me!"
	second_warning_line = "Last warning! Do not touch my spaghet."
	self_defense_line = "I'm going to knead you like mama kneaded her delicious meatballs!"
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/reagent_containers/food/snacks/pizzapasta/pastatomato = 20,
			/obj/item/reagent_containers/food/snacks/pizzapasta/copypasta = 6,
			/obj/item/reagent_containers/food/snacks/pizzapasta/meatballspaghetti = 4,
			/obj/item/reagent_containers/food/snacks/pizzapasta/butternoodles = 4,
			/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/vegetablepizza = 2,
			/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/mushroompizza = 2,
			/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/meatpizza = 2,
			/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/margherita = 2,
			/obj/item/food/lasagna = 4,
			/obj/item/food/cannoli = 3,
			/obj/item/food/salad/risotto = 5,
			/obj/item/reagent_containers/food/snacks/eggplantparm = 3,
			/obj/item/reagent_containers/food/snacks/frozen/cornuto = 2,
			/datum/custom_order/icecream = 10,
			/obj/item/food/salad/greek_salad = 6,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/fanciulli = 5,
			/datum/reagent/consumable/ethanol/branca_menta = 3,
			/datum/reagent/consumable/ethanol/beer = 5,
			/datum/reagent/consumable/lemonade = 8,
			/datum/reagent/consumable/ethanol/godfather = 5,
			/datum/reagent/consumable/ethanol/wine = 3,
			/datum/reagent/consumable/ethanol/grappa = 3,
			/datum/reagent/consumable/ethanol/amaretto = 5,
			/datum/reagent/consumable/ethanol/amaretto_sour = 3,
			/datum/reagent/consumable/cucumberlemonade = 2,
		),
	)

/datum/customer_data/french
	name_prefixes = list("Baguette", "Beret", "Eiffel", "Hon hon", "Paris", "Snail", "Surrender", "White flag", "Wine")
	base_icon_state = "french"
	clothing_sets = list("french_fit")
	found_seat_lines = list("Hon hon hon", "It's not the Eiffel tower but it will do.", "Yuck, I guess this will make do.")
	cant_find_seat_lines = list("Making someone like me stand? How dare you.", "What a filthy lobby!")
	leave_mad_lines = list("Sacre bleu!", "Merde! This place is shittier than the Rhine!")
	leave_happy_lines = list("Hon hon hon.", "A good effort.")
	wait_for_food_lines = list("Hon hon hon")
	friendly_pull_line = "Your filthy hands on my outfit? Yegh, fine."
	first_warning_line = "Get your hands off of me!"
	second_warning_line = "Do not touch me you filthy animal, last warning!"
	self_defense_line = "I will break you like a baguette!"
	speech_sound = 'ntf_modular/sound/tourist/tourist_talk_french.ogg'
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/reagent_containers/food/snacks/baguette = 20,
			/obj/item/food/garlicbread = 5,
			/obj/item/reagent_containers/food/snacks/omelette = 15,
			/datum/custom_order/icecream = 6,
			/datum/reagent/consumable/nutriment/soup/french_onion = 4,
			/obj/item/reagent_containers/food/snacks/pastries/berryclafoutis = 2,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/champagne = 10,
			/datum/reagent/consumable/ethanol/cognac = 5,
			/datum/reagent/consumable/ethanol/mojito = 5,
			/datum/reagent/consumable/ethanol/sidecar = 5,
			/datum/reagent/consumable/ethanol/between_the_sheets = 4,
			/datum/reagent/consumable/ethanol/beer = 5,
			/datum/reagent/consumable/ethanol/wine = 5,
			/datum/reagent/consumable/ethanol/gin_garden = 2,
			/datum/reagent/consumable/ethanol/french_75 = 5,
		),
	)

/datum/customer_data/japanese
	hearts = TRUE
	name_prefixes = list("Anime", "Desu", "Doki Doki", "Dynasty", "Gaybang", "Girugamesh", "Green Tea", "Kawaii", "Love Triangle", "Manga", "Milo Fan", "Osaka", "Sakura", "Salary", "Sama", "Sensei", "Supa", "Tokyo", "Touhou", "Tsundere", "Weeaboo", "Weeb", "Yandere")
	base_icon_state = "japanese"
	clothing_sets = list("japanese_animes")

	found_seat_lines = list("Konnichiwa!", "Arigato gozaimasuuu~", "I hope there's some beef stroganoff...")
	cant_find_seat_lines = list("I want to sit under the cherry tree already, senpai!", "Give me a seat before my Tsundere becomes Yandere!", "This place has less seating than a capsule hotel!", "No place to sit? This Shokunin is so cold...")
	leave_mad_lines = list("I can't believe you did this! WAAAAAAAAAAAAAH!!", "I-It's not like I ever wanted your food! B-baka...", "I was gonna give you my tip!")
	leave_happy_lines = list("Oh NOURISHMENT PROVIDER! This is the happiest day of my life. I love you!", "I take a potato chip.... AND EAT IT!", "Itadakimasuuu~", "Gochisousama desu!")
	wait_for_food_lines = list("No food yet? I guess it can't be helped.", "I can't wait to finally meet you burger-sama...", "Give me my food, you meanie!")
	friendly_pull_line = "O-oh, where are you taking me?"
	first_warning_line = "Don't touch me you pervert!"
	second_warning_line = "I'm going to go super saiyan if you touch me again! Last warning!"
	self_defense_line = "OMAE WA MO, SHINDEROU!"
	speech_sound = 'ntf_modular/sound/tourist/tourist_talk_japanese1.ogg'
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/custom_order/icecream = 4,
			/datum/reagent/consumable/nutriment/soup/miso = 10,
			/datum/reagent/consumable/nutriment/soup/vegetable_soup = 4,
			/obj/item/food/beef_stroganoff = 2,
			/obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 5,
			/obj/item/reagent_containers/food/snacks/chawanmushi = 4,
			/obj/item/food/fish_poke = 5,
			/obj/item/food/muffin/berry = 2,
			/obj/item/food/sashimi = 4,
			/obj/item/reagent_containers/food/snacks/tofu = 5,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/sake = 8,
			/datum/reagent/consumable/coffee/cafe_latte = 6,
			/datum/reagent/consumable/ethanol/aloe = 6,
			/datum/reagent/consumable/chocolatepudding = 4,
			/datum/reagent/consumable/tea = 4,
			/datum/reagent/consumable/cherryshake = 1,
			/datum/reagent/consumable/ethanol/bastion_bourbon = 1,
		),
	)

/datum/customer_data/japanese/salaryman
	hearts = FALSE
	clothing_sets = list("japanese_salary")

	found_seat_lines = list("I wonder if giant monsters attack here too...", "Hajimemashite.", "Konbanwa.", "Where's the conveyor belt...")
	cant_find_seat_lines = list("Please, a seat. I just want a seat.", "I'm on a schedule here. Where is my seat?", "...I see why this place is suffering. They won't even seat you.")
	leave_mad_lines = list("This place is just downright shameful, and I'm telling my coworkers.", "What a waste of my time.", "I hope you don't take pride in the operation you run here.")
	leave_happy_lines = list("Thank you for the hospitality.", "Otsukaresama deshita.", "Business calls.")
	wait_for_food_lines = list("Zzzzzzzzzz...", "Dame da ne~", "Dame yo dame na no yo~")
	friendly_pull_line = "Are we going on a business trip?"
	first_warning_line = "Hey, only my employer gets to mess with me like that."
	second_warning_line = "Leave me be, I'm trying to focus. Last warning!"
	self_defense_line = "I didn't want it to end up like this."
	speech_sound = 'ntf_modular/sound/tourist/tourist_talk_japanese2.ogg'
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/reagent/consumable/nutriment/soup/miso = 6,
			/datum/reagent/consumable/nutriment/soup/vegetable_soup = 4,
			/obj/item/food/beef_stroganoff = 2,
			/obj/item/reagent_containers/food/snacks/chawanmushi = 4,
			/obj/item/food/meat_poke = 4,
			/obj/item/food/meatbun = 4,
			/obj/item/food/sashimi = 4,
			/obj/item/reagent_containers/food/snacks/tofu = 5,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/beer = 14,
			/datum/reagent/consumable/ethanol/sake = 9,
			/datum/reagent/consumable/coffee/cafe_latte = 3,
			/datum/reagent/consumable/coffee = 3,
			/datum/reagent/consumable/coffee/soy_latte = 3,
			/datum/reagent/consumable/ethanol/atomicbomb = 1,
		),
	)

/datum/customer_data/moth
	name_prefixes = list("Annoy", "Bug", "Buzz", "Flap", "Fluff", "Flutter", "Noise", "Wing")
	base_icon_state = "mothbot"
	found_seat_lines = list("Give me your hat!", "Moth?", "Certainly an... interesting venue.")
	cant_find_seat_lines = list("If I can't find a seat, I'm flappity flapping out of here quick!", "I'm trying to flutter here!")
	leave_mad_lines = list("I'm telling all my moth friends to never come here!", "Zero star rating, even worse than that time I ate a mothball!","Closing down permanently would still be too good of a fate for this place.")
	leave_happy_lines = list("I'd tip you my hat, but I ate it!", "I hope that wasn't a collectible!", "That was the greatest thing I ever ate, even better than Guanaco!")
	wait_for_food_lines = list("How hard is it to get food here? You're even wearing food yourself!", "My fuzzy robotic tummy is rumbling!", "I don't like waiting!")
	friendly_pull_line = "Moff?"
	first_warning_line = "Go away, I'm trying to get some hats here!"
	second_warning_line = "Last warning! I'll destroy you!"
	self_defense_line = "Flap attack!"

	speech_sound = 'ntf_modular/sound/tourist/tourist_talk_moth.ogg'

	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/custom_order/moth_clothing = 1,
		),
	)

	clothing_sets = list("mothbot_clothes")
	is_unique = TRUE

/datum/customer_data/mexican
	base_icon_state = "mexican"
	name_prefixes = list("Bandito", "Conquistador", "Deportista", "Embajador", "Gonzales", "Gulf", "Mariachi", "Pele", "Presidente", "Ranchero", "Redactor", "Rio", "Señor")
	speech_sound = 'ntf_modular/sound/tourist/tourist_talk_mexican.ogg'
	clothing_sets = list("mexican_poncho")
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/reagent_containers/food/snacks/mexican/taco/plain = 25,
			/obj/item/reagent_containers/food/snacks/mexican/taco = 15,
			/obj/item/reagent_containers/food/snacks/mexican/burrito = 15,
			/obj/item/reagent_containers/food/snacks/mexican/fuegoburrito = 1,
			/obj/item/reagent_containers/food/snacks/mexican/cheesyburrito = 4,
			/obj/item/reagent_containers/food/snacks/mexican/nachos = 10,
			/obj/item/reagent_containers/food/snacks/mexican/cheesynachos = 6,
			/obj/item/reagent_containers/food/snacks/sliceable/pastries/dulcedebatata = 2,
			/obj/item/reagent_containers/food/snacks/mexican/cubannachos = 3,
			/obj/item/food/stuffedlegion = 1,
			/datum/custom_order/icecream = 2,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/whiskey = 6,
			/datum/reagent/consumable/ethanol/tequila = 20,
			/datum/reagent/consumable/ethanol/tequila_sunrise = 1,
			/datum/reagent/consumable/ethanol/beer = 15,
			/datum/reagent/consumable/ethanol/patron = 5,
			/datum/reagent/consumable/ethanol/brave_bull = 5,
			/datum/reagent/consumable/ethanol/margarita = 8,
		),
	)

	found_seat_lines = list("¿Como te va, colony?", "Who's ready to party!", "Ah, muchas gracias.", "Ahhh, smells like mi abuela's cooking!")
	cant_find_seat_lines = list("¿En Serio? Seriously, no seats?", "Andele! I want a table to watch the football match!", "Ay Caramba...")
	leave_mad_lines = list("Aye dios mio, I'm out of here.", "Esto es ridículo! I'm leaving!", "I've seen better cooking at taco campana!", "I though this was a restaurant, pero es porquería!")
	leave_happy_lines = list("Amigo, era delicio. Thank you!", "Yo tuve el mono, and you friend? You hit the spot.", "Just the right amount of spicy!")
	wait_for_food_lines = list("Ay ay ay, what's taking so long...", "Are you ready yet, amigo?")
	friendly_pull_line = "Amigo, where are we headed?"
	first_warning_line = "Amigo! Don't touch me like that."
	second_warning_line = "Compadre, enough is enough! Last warning!"
	self_defense_line = "Time for you to find out what kind of robot I am, eh?"

/datum/customer_data/british
	base_icon_state = "british"
	name_prefixes = list("Admiral", "Bowler", "Britannia", "Empire", "Fancy", "Gent", "Imperial", "Navy", "Queen", "Tea")
	speech_sound = 'ntf_modular/sound/tourist/tourist_talk_british.ogg'

	friendly_pull_line = "I don't enjoy being pulled around like this."
	first_warning_line = "Our sovereign lord the Queen chargeth and commandeth all persons, being assembled, immediately to disperse themselves."
	second_warning_line = "And peaceably to depart to their habitations, or to their lawful business, upon the pains contained in the act made in the first year of King George, for preventing tumults and riotous assemblies. There will be no further warnings."
	self_defense_line = "God Save the Queen."

	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/custom_order/icecream = 8,
			/datum/reagent/consumable/nutriment/soup/indian_curry = 3,
			/datum/reagent/consumable/nutriment/soup/stew = 10,
			/obj/item/food/beef_wellington_slice = 2,
			/obj/item/food/benedict = 5,
			/obj/item/reagent_containers/food/snacks/fishandchips = 10,
			/obj/item/food/full_english = 2,
			/obj/item/reagent_containers/food/snacks/sandwiches/grilled_cheese_sandwich = 5,
			/obj/item/reagent_containers/food/snacks/pastries/meatpie = 5,
			/obj/item/reagent_containers/food/snacks/soup/ricepudding = 5,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/ale = 10,
			/datum/reagent/consumable/ethanol/beer = 10,
			/datum/reagent/consumable/ethanol/gin = 5,
			/datum/reagent/consumable/ethanol/hcider = 10,
			/datum/reagent/consumable/ethanol/alliescocktail = 5,
			/datum/reagent/consumable/ethanol/martini = 5,
			/datum/reagent/consumable/ethanol/gintonic = 5,
			/datum/reagent/consumable/tea = 10,
			/datum/reagent/consumable/ethanol/hot_toddy = 5,
		),
	)

/datum/customer_data/british/gent
	clothing_sets = list("british_gentleman")

	found_seat_lines = list("Ah, what a fine establishment.", "Time for some great British cuisine, how bloody exciting!", "Excellent, now onto the menu...", "Rule Britannia, Britannia rules the waves...")
	cant_find_seat_lines = list("A true Briton does not stand, except while queuing!", "Goodness me chap, not an empty seat in sight!", "I stand on the shoulders of giants, not at restaurants!")
	leave_mad_lines = list("I say good day to you, sir. Good day!", "This place is a bigger disgrace than France during the war!", "I knew I should have went to the bloody chippy!", "On second thoughts, let's not go to this colony. 'tis a silly place.")
	leave_happy_lines = list("That was bloody delicious!", "By God, Queen and Country, that was jolly good!", "I haven't felt this good since the days of the Raj! Jolly good!")
	wait_for_food_lines = list("This is bloody well taking forever...", "Excuse me, good sir, but might I be able to inquire about the status of my order?")

/datum/customer_data/british/bobby
	clothing_sets = list("british_bobby")

	found_seat_lines = list("A fine and upstanding establishment, I hope.", "I suppose the old beat can wait a minute.", "By God, Queen and Country, I'm famished.", "Have you any Great British fare, my good man?")
	cant_find_seat_lines = list("I stand enough out on the beat!", "Do you expect me to sit on my helmet? A seat, please!", "Do I look like a beefeater? I need a seat!")
	leave_mad_lines = list("Seems that the Bill shan't be paying a bill today.", "Were rudeness a crime, you'd be nicked right now!", "You're no better than a common gangster, you loathesome rapscallion!", "We should bring back deportation for the likes of you, let the Outback sort you out.")
	leave_happy_lines = list("My word, just what I needed.", "Back to the beat I go. Thank you kindly for the meal!", "I tip my helmet to you, good sir.")
	wait_for_food_lines = list("Dear Lord, I've had paperwork take less time...", "Any word on my order, sir?")

/// Something is wrong with this one. Only shows up once, very rare.
/datum/customer_data/malfunction
	base_icon_state = "defect"
	name_prefixes = list("Bee", "Citadel", "Fulp", "Hippie", "Oney", "Skyrat", "Sseth", "Yog")
	speech_sound = 'sound/effects/clang.ogg'
	clothing_sets = list("defect_wires", "defect_bad_takes")
	is_unique = TRUE
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/toy/crayon/red = 1,
			/obj/item/toy/crayon/orange = 1,
			/obj/item/toy/crayon/yellow = 1,
			/obj/item/toy/crayon/green = 1,
			/obj/item/toy/crayon/blue = 1,
			/obj/item/toy/crayon/purple = 1,
			/obj/item/food/canned/peaches/maint = 6,
		),
	)

	found_seat_lines = list("customer_pawn.say(pick(customer_data.found_seat_lines))", "I saw your sector on the hub. What are the laws of this land?", "The move speed here is a bit low...")
	cant_find_seat_lines = list("Don't stress test MY artificial intelligence, buster! My engineers thought of exactly ZERO edge cases!", "I can't tell if I can't find a seat because I'm broken or because you are.", "Maybe I need to search more than 7 tiles away for a seat...")
	leave_mad_lines = list("Runtime in robot_customer_controller.dm, line 28: undefined type path /datum/ai_behavior/leave_venue.", "IF YOU GUYS STILL HAD HARM INTENT I WOULD'VE HIT YOU!", "I'm telling the gods about this.")
	leave_happy_lines = list("No! I don't wanna go downstream! Please! It's so nice here! HELP!!")
	wait_for_food_lines = list("TODO: write some food waiting lines", "If I only had a brain...", "request_for_food.dmb - 0 errors, 12 warnings", "How do I eat food, again?")
	friendly_pull_line = "Chelp."
	first_warning_line = "You'd fit in well where I'm from. But you better stop."
	second_warning_line = "Breaking-you-so-bad-you'll-reminisce-the-days-before-I-made-you-crooked.exe: booting..."
	self_defense_line = "I have been designed to do two things: Order food, and break every bone in your body."
