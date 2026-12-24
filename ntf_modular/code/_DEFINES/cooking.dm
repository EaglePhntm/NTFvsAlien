// Defines for the cooking port from tgstation.

/// How elaborate a dish is. Better dishes give a longer and stronger "good meal" bonus.
#define FOOD_COMPLEXITY_0 0
#define FOOD_COMPLEXITY_1 1
#define FOOD_COMPLEXITY_2 2
#define FOOD_COMPLEXITY_3 3
#define FOOD_COMPLEXITY_4 4
#define FOOD_COMPLEXITY_5 5

/// How a custom dish shows what was put into it
#define CUSTOM_INGREDIENT_ICON_NOCHANGE 0
#define CUSTOM_INGREDIENT_ICON_FILL 1
#define CUSTOM_INGREDIENT_ICON_SCATTER 2
#define CUSTOM_INGREDIENT_ICON_STACK 3
#define CUSTOM_INGREDIENT_ICON_LINE 4
#define CUSTOM_INGREDIENT_ICON_STACKPLUSTOP 5

/// Size of one bowl of soup
#define SOUP_SERVING_SIZE 25
/// Temperature (kelvin) at which soup is ready
#define SOUP_COOK_TEMP 450
/// Temperature (kelvin) a burner heats its pot towards
#define STOVE_BURNER_TEMP 580

/// How much milk makes one stick of butter in a grinder
#define MILK_TO_BUTTER_COEFF 25

#define FRYING_TIME_FRIED (15 SECONDS)
#define FRYING_TIME_PERFECT (50 SECONDS)
#define FRYING_TIME_BURNT (85 SECONDS)

#define ICE_CREAM_BLAND "bland"
#define ICE_CREAM_CUSTOM "custom"

/// From /obj/machinery/oven when the door closes on an item: (obj/machinery/oven/oven, mob/baker)
#define COMSIG_ITEM_OVEN_PLACED_IN "item_placed_in_oven"
/// From /obj/machinery/oven/process: (obj/machinery/oven/oven, seconds)
#define COMSIG_ITEM_OVEN_PROCESS "item_baked"
	/// The item bakes instead of burning up
	#define COMPONENT_HANDLED_BAKING (1<<0)
	/// It is turning into something good
	#define COMPONENT_BAKING_GOOD_RESULT (1<<1)
	/// It is turning into something bad
	#define COMPONENT_BAKING_BAD_RESULT (1<<2)

/// This food has already been through a deep fryer
#define TRAIT_FOOD_FRIED "food_fried"
/// More ingredients can be put on this dish
#define TRAIT_INGREDIENTS_HOLDER "ingredients_holder"

/// Kinds of places that robot tourists visit
#define VENUE_RESTAURANT "restaurant"
#define VENUE_BAR "bar"
