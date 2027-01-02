// Realspace vehicles: vehicles built out of ordinary objects standing on the map. You walk in through a
// door, everything aboard is carried along, and each wall, wheel and engine is damaged on its own.
//
// The idea and layout come from the ms13_ground_vehicle system of a Mojave Sun / Daedalus Dock fork, itself
// derived from Civ13 (https://github.com/Civ13/Civ13). Both, and the Civ13 sprites used here, are AGPLv3.

/// The turf is free, or whatever stood on it has been moved out of the way.
#define REALSPACE_PATH_CLEAR 0
/// The turf is free because something on it was destroyed.
#define REALSPACE_PATH_SMASHED 1
/// Something on the turf stopped the vehicle.
#define REALSPACE_PATH_BLOCKED 2

/// Layer of the vehicle's floor. Things under the vehicle that draw above this get hidden.
#define REALSPACE_FLOOR_LAYER LOW_OBJ_LAYER

/// Layer of the roof, over everybody inside
#define REALSPACE_ROOF_LAYER ABOVE_ALL_MOB_LAYER
/// Layer of the walls, whose top edge shows around the roof
#define REALSPACE_WALL_LAYER (ABOVE_ALL_MOB_LAYER + 0.01)

/// Layer of the floor of the bay, which is drawn over the tile next to the vehicle
#define REALSPACE_BAY_LAYER (ABOVE_ALL_MOB_LAYER + 0.1)
/// Layer of an empty seat: on top of the machinery, under whoever stands there
#define REALSPACE_SEAT_LAYER (BELOW_MOB_LAYER + 0.01)

/// Fraction of the damage dealt by ramming that the vehicle's own hull takes.
#define REALSPACE_RECOIL 0.3

/// Trait source for people pinned under a vehicle
#define REALSPACE_UNDER_TRAIT "realspace_under"

/// Somebody aboard a realspace vehicle, who its walls protect
#define TRAIT_REALSPACE_RIDER "realspace_rider"
/// How much of the volume of engines, guns and everything else outside is left in the cabin
#define REALSPACE_MUFFLED_VOLUME 0.4
/// How bright the cabin is with the lights off
#define REALSPACE_CABIN_DARKNESS "#2e3036"
/// How long it takes until the same kind of impact on a vehicle can be heard again
#define REALSPACE_IMPACT_GAP (0.3 SECONDS)

/// Invisibility of what's inside a closed vehicle which hides its interior. Nothing else uses this level.
#define INVISIBILITY_REALSPACE_INTERIOR 30

/// Nobody can see through this wall
#define REALSPACE_OPAQUE 0
/// Only the driver can see out through this wall
#define REALSPACE_VISION_SLIT 1
/// Everybody can see out through this wall
#define REALSPACE_WINDOW 2
/// How far the walls block the view of people inside, in tiles. More than anybody's screen.
#define REALSPACE_SIGHT_RANGE 15
/// How dark it is behind walls, out of 255
#define REALSPACE_SIGHT_DARKNESS 165
/// How far the edge of that darkness is smeared out, in pixels
#define REALSPACE_SIGHT_BLUR 7

/// How far the edge of what night vision lights up is smeared out, in pixels
#define REALSPACE_NIGHT_VISION_BLUR 12
/// Light which night vision adds to what it covers
#define REALSPACE_NIGHT_VISION_LIGHT "#62a86a"
/// What's left of the colours of everything seen through it
#define REALSPACE_NIGHT_VISION_TINT "#90ff9c"

/// How much armour against explosions it takes to make them one step weaker
#define REALSPACE_ARMOUR_PER_BLAST_STEP 20
/// The most steps that armour can take off
#define REALSPACE_MAX_BLAST_STEPS 3
/// Chance for a shot that got into the cabin to go for whoever is there, and not for the machinery around them
#define REALSPACE_CREW_HIT_CHANCE 50

/// How long it takes to climb onto what's in a bay
#define REALSPACE_BAY_CLIMB_TIME (2 SECONDS)
/// How far up that lifts somebody, in pixels
#define REALSPACE_BAY_CLIMB_HEIGHT 10

/// Camera which lights up what it sees
#define REALSPACE_NIGHT_VISION "night"
/// Camera which shows living things by their heat, through darkness and cover
#define REALSPACE_THERMAL_VISION "thermal"
/// How often heat pictures are brought up to date
#define REALSPACE_HEAT_INTERVAL (0.4 SECONDS)

/// Battery charge it takes to start the engine
#define REALSPACE_STARTER_CHARGE 100
/// Battery charge the lights inside use per process while the engine is off
#define REALSPACE_CABIN_LIGHT_DRAIN 2
/// Battery charge the alternator makes per process
#define REALSPACE_ALTERNATOR_CHARGE 40
/// Processes the engine is left running for with nobody at the wheel
#define REALSPACE_IDLE_LIMIT 30

/// Damage a shot needs to have left to get through a wall at all
#define REALSPACE_MIN_PIERCE 10
/// The most of a shot that can get through a wall which isn't a wreck
#define REALSPACE_MAX_PIERCE 0.75
/// How much of a shot gets through the holes in a wreck
#define REALSPACE_WRECK_PIERCE 0.9
/// How much of the damage a wrecked wall takes from anything which isn't overwhelming or explosive
#define REALSPACE_WRECK_DAMAGE 0.1
/// Damage it takes in one hit to overwhelm a wrecked wall
#define REALSPACE_OVERWHELMING 80

/// How long a driver has to hold a key to the side before a moving vehicle turns, instead of only changing lanes
#define REALSPACE_TURN_TIME (0.8 SECONDS)
/// How long a turret takes to turn by a quarter
#define REALSPACE_SWIVEL_TIME (0.4 SECONDS)
/// How many more tiles the gunner sees across when zoomed out
#define REALSPACE_GUNNER_ZOOM 6

/// How long a driver's last key press counts for
#define REALSPACE_INPUT_TIME (0.3 SECONDS)

// What's inside a vehicle that's bigger on the inside is drawn on these, over everything else in the world and under the lighting.
// There's one for each distance between where a place really is and where it's drawn: a number of rows, and whether it's a column
// to the right as well. Floors are drawn on the first plane of their tile, so those further along have to be higher.
#define REALSPACE_PLANE_ROW_0 6
#define REALSPACE_PLANE_ROW_1 7
#define REALSPACE_PLANE_ROW_2 8
#define REALSPACE_PLANE_ROW_3 9
#define REALSPACE_PLANE_ROW_4 28
#define REALSPACE_PLANE_ASIDE_0 29
#define REALSPACE_PLANE_ASIDE_1 32
#define REALSPACE_PLANE_ASIDE_2 33
#define REALSPACE_PLANE_ASIDE_4 34
/// Icons over people who are hidden inside any vehicle. Has to be under the floor.
#define REALSPACE_ICON_PLANE -13
/// Fast enough that things are in their new place right away. With the usual maximum they still glide for a tick if it's next to the old one.
#define REALSPACE_JUMP_GLIDE_SIZE 1024
/// How long it looks like a turn takes
#define REALSPACE_SWING_TIME 3
/// How many pixels the walls of an expanded vehicle are drawn past its rooms: up and down, sideways, and at the front if that's sideways
#define REALSPACE_HULL_UPRIGHT 22
#define REALSPACE_HULL_SIDE 4
#define REALSPACE_HULL_FRONT 15

// How much can be seen through a wall of a vehicle that's bigger on the inside
#define REALSPACE_NO_HOLE 0
#define REALSPACE_SMALL_HOLE 1
#define REALSPACE_BIG_HOLE 2

#define MOVESPEED_ID_REALSPACE_CRAMPED "REALSPACE_CRAMPED"

/// The deck outside on top, level with the cockpit
#define REALSPACE_ROOF_DECK 3
/// How far up it is, in pixels
#define REALSPACE_ROOF_HEIGHT 112
/// Paint on the outside of the cockpit up there
#define REALSPACE_COCKPIT_COLOR "#7d8868"
/// Damage from falling off
#define REALSPACE_FALL_DAMAGE 25
/// Chance to lose one's footing when the vehicle turns
#define REALSPACE_STUMBLE_CHANCE 20
