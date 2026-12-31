/// Dirt dug out of a trench tile, and what it takes to fill one in again. A sandbag holds one.
#define TRENCH_DIRT 25
/// Shovelfuls (each as long as a normal dig) it takes to dig a trench tile by hand, or cut a ramp.
#define TRENCH_DIG_STROKES 5
#define TRENCH_RAMP_STROKES 3

/// Percent chance a passing shot goes over someone in a trench, over someone who's been shooting out of
/// it, and over someone on a ramp or too big to fit.
#define TRENCH_COVER 100
#define TRENCH_COVER_EXPOSED 60
#define TRENCH_COVER_PARTIAL 50
/// How long after shooting out of a trench someone stays exposed.
#define TRENCH_EXPOSED_TIME (3 SECONDS)

/// How long it takes to climb out.
#define TRENCH_CLIMB_TIME (1.2 SECONDS)
#define TRENCH_CLIMB_TIME_VEHICLE (4 SECONDS)
#define TRENCH_CLIMB_TIME_MECH (5 SECONDS)
#define TRENCH_CLIMB_TIME_ARMORED (6 SECONDS)
/// Damage to a vehicle dropping into one.
#define TRENCH_FALL_DAMAGE 30
/// Percent chance an exosuit trips dropping into one, before stability.
#define TRENCH_FALL_TOPPLE 60

/// Climbing over the edge right now, so the edge doesn't stop it.
#define TRAIT_LEAVING_TRENCH "leaving_trench"
/// Working its way out.
#define TRAIT_CLIMBING_TRENCH "climbing_trench"
#define TRENCH_TRAIT "trench"

/// TRUE for a person or thing on a trench tile.
#define IN_TRENCH(thing) (istype(thing.loc, /turf/open/floor/plating/ground/trench))
