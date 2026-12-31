// Power armor: the powered frame systems on NTF's exoskeletons (ntf_modular/code/modules/clothing/power_armor/).

/// Time it takes to put on or take off a powered exoskeleton.
#define POWER_ARMOR_SEAL_TIME 4 SECONDS

/// Movespeed modifier id for the frame's power, damage and EMP penalties.
#define MOVESPEED_ID_POWER_ARMOR "power_armor"

// Normal armor resolves penetration once. A 50-rated plate stops another 20 damage.
// Wear is half the post-armor hit, even if the flat reduction stops it completely.
#define POWER_ARMOR_FRAME_RATING 5
#define POWER_ARMOR_BALLISTIC_CAP 80
/// Share of the suit's fire and acid armor that counts while powered armor: it's plate carriers strapped together, full of gaps.
#define POWER_ARMOR_GAP_FACTOR 0.7
/// Most acid armor a powered suit gives with a Mimir, which seals those gaps against acid.
#define POWER_ARMOR_SEALED_ACID_CAP 90
#define POWER_ARMOR_FLAT_FACTOR 0.4
#define POWER_ARMOR_MAX_REDUCTION 20
#define POWER_ARMOR_WEAR_RATE 0.5
#define POWER_ARMOR_MAX_INTEGRITY 95
#define POWER_ARMOR_BROKEN_FRACTION 0.5

// Body sections. Each one takes its plating from a jaeger plate slot, or is built in (Jaeger Mk.II).
#define POWER_ARMOR_TORSO "torso"
#define POWER_ARMOR_ARMS "arms"
#define POWER_ARMOR_LEGS "legs"
#define POWER_ARMOR_SECTIONS list(POWER_ARMOR_TORSO, POWER_ARMOR_ARMS, POWER_ARMOR_LEGS)

// Where someone is, relative to the way the wearer faces.
#define POWER_ARMOR_FROM_FRONT "front"
#define POWER_ARMOR_FROM_SIDE "side"
#define POWER_ARMOR_FROM_BACK "back"

// How hard something tries to knock a frame over. Sets the power, recovery time and shaking for staying up (see catch_strike()).
#define POWER_ARMOR_STRIKE_HUMAN 1
#define POWER_ARMOR_STRIKE_SMALL 2
#define POWER_ARMOR_STRIKE_MEDIUM 3
/// Too hard for the gyros.
#define POWER_ARMOR_STRIKE_BIG 4
/// Pellets and follow-through from the same attacker within this long count as one strike.
#define POWER_ARMOR_STRIKE_WINDOW (0.3 SECONDS)

/// Added to the chance for a shove to topple someone when their frame has no working gyros.
#define POWER_ARMOR_DEAD_SHOVE_BONUS 25
/// Trait source: held on the floor by a xeno's grip, or by one standing on top.
#define POWER_ARMOR_HELD_TRAIT "power_armor_held"
/// Seconds of struggling to break a xeno's drag while down, before weight and grip. Anyone else needs one.
#define POWER_ARMOR_DRAG_RESISTS 6
/// Seconds of struggling to break out of a Warrior's lunge, whatever the weight and grip.
#define POWER_ARMOR_LUNGE_RESISTS 5

/// Below this share of its integrity a section's plating starts misbehaving.
#define POWER_ARMOR_MODULE_DAMAGED 0.5
/// Leg plating below this fraction can cause a trip.
#define POWER_ARMOR_TRIP_START 0.75
/// Below this share of charge the low power alarm sounds.
#define POWER_ARMOR_LOW_POWER 0.2
/// The wearer is reported unresponsive after standing still this long.
#define POWER_ARMOR_IDLE_TIME 60 SECONDS
/// Fewer than this many loaded magazines/cells in the backpack is "low ammunition".
#define POWER_ARMOR_LOW_AMMO 2
/// Fewer than this many medical items in the backpack is "low medicine".
#define POWER_ARMOR_LOW_MEDS 2

// Alarm wires. Cutting one silences that alarm.
#define WIRE_PA_ANNOUNCEMENTS "Announcements"
#define WIRE_PA_AMMO "Ammunition Alarm"
#define WIRE_PA_MEDS "Medical Alarm"
#define WIRE_PA_POWER "Power Alarm"
#define WIRE_PA_HEALTH "Vitals Alarm"
#define WIRE_PA_IDLE "Motion Alarm"
#define WIRE_PA_POSTURE "Posture Alarm"
#define WIRE_PA_DIAGNOSTICS "Diagnostics Alarm"

/// Build with -DPOWER_ARMOR_TEST_FOCUS (and -DCIBUILDING) to run only the power armor unit tests.
#ifdef POWER_ARMOR_TEST_FOCUS
#define POWER_ARMOR_FOCUS TRUE
#else
#define POWER_ARMOR_FOCUS FALSE
#endif
