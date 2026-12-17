// Geological surveys, mineral deposits and deposit drills.
// See ntf_modular/code/modules/geo_survey/.

/// A deep survey: finds one large deposit, worth a points disk.
#define GEO_SURVEY_DEEP "deep"
/// A shallow survey: finds a few small ore veins, ores only.
#define GEO_SURVEY_SHALLOW "shallow"

#define DEPOSIT_MAJOR "major"
#define DEPOSIT_VEIN "vein"

// How long each survey takes on the computer (it pauses without power).
#define GEO_SURVEY_DEEP_TIME (6 MINUTES)
#define GEO_SURVEY_SHALLOW_TIME (3 MINUTES)
// How long the survey arrays cool down after a survey before the next one can start.
#define GEO_SURVEY_DEEP_COOLDOWN (10 MINUTES)
#define GEO_SURVEY_SHALLOW_COOLDOWN (4 MINUTES)

// How many undrilled deposits can exist at once. A survey refuses to start past this.
#define GEO_SURVEY_MAX_MAJOR 2
#define GEO_SURVEY_MAX_VEINS 6
/// How many veins one shallow survey finds.
#define GEO_SURVEY_VEINS_PER_SCAN 3
/// The coordinates the computer reports are off by up to this many tiles; drills find the exact spot.
#define GEO_SURVEY_COORD_ERROR 3
/// New deposits are kept at least this far from each other.
#define GEO_DEPOSIT_SPACING 20
/// A mined vein keeps new veins this far away from it...
#define GEO_VEIN_REGROWTH_RANGE 15
/// ...for this long.
#define GEO_VEIN_REGROWTH_TIME (30 MINUTES)

// Deposit drill states.
#define DRILL_STATE_IDLE 0
#define DRILL_STATE_SCANNING 1
#define DRILL_STATE_DRILLING 2

/// Mobs this close to a working drill get a noticeable screen shake.
#define DEPOSIT_DRILL_SHAKE_NEAR 8
/// Mobs this close to a drill on a large deposit get a very slight one.
#define DEPOSIT_DRILL_SHAKE_FAR 24
/// Seconds between shakes while drilling.
#define DEPOSIT_DRILL_SHAKE_INTERVAL (8 SECONDS)

/// Refined ingots sell for this much more than the raw ore.
#define GEO_REFINE_MULTIPLIER 1.6
