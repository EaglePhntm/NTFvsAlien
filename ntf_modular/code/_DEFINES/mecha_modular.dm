// Modular exosuits. See ntf_modular/code/game/modules/vehicles/mecha/modular

// Hardpoints. Each mech part provides some of these.
#define HARDPOINT_LEFT_HAND "left hand"
#define HARDPOINT_RIGHT_HAND "right hand"
#define HARDPOINT_LEFT_SHOULDER "left shoulder"
#define HARDPOINT_RIGHT_SHOULDER "right shoulder"
#define HARDPOINT_BACK "back"
#define HARDPOINT_HEAD "head"

// Sides of an exosuit, for single arms and legs.
#define MECH_SIDE_LEFT "left"
#define MECH_SIDE_RIGHT "right"

/// Time to bolt a piece of equipment onto a modular exosuit by hand.
#define MECH_MOUNT_TIME (2 SECONDS)
/// Time to lock or unlock a modular exosuit's maintenance panel with a screwdriver.
#define MECH_MAINT_LOCK_TIME (2 SECONDS)

/// Hits on a wrecked arm, leg or head add up; at this fraction of its max damage it's blown off.
#define MECH_LIMB_SEVER_FRACTION 0.5

// Which arm a modular exosuit punches with (its melee setting).
#define MECH_MELEE_BUTTON "by mouse button"
#define MECH_MELEE_LEFT "left arm only"
#define MECH_MELEE_RIGHT "right arm only"
#define MECH_MELEE_STRONGEST "strongest arm"
#define MECH_MELEE_ALTERNATE "take turns"
#define MECH_MELEE_MODES list(MECH_MELEE_BUTTON, MECH_MELEE_LEFT, MECH_MELEE_RIGHT, MECH_MELEE_STRONGEST, MECH_MELEE_ALTERNATE)

/// Every hardpoint, in HUD display order.
#define ALL_MECH_HARDPOINTS list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER, HARDPOINT_BACK, HARDPOINT_HEAD)

// Software classes, provided by exosystem boards in the sensors' control module.
/// Plasma torch, clamp, drill.
#define MECH_SOFTWARE_UTILITY "utility equipment"
/// Sleeper, mender.
#define MECH_SOFTWARE_MEDICAL "medical support systems"
/// Ballistic and energy weapons.
#define MECH_SOFTWARE_WEAPONS "standard weapon systems"
/// RCD.
#define MECH_SOFTWARE_ENGINEERING "advanced engineering systems"

// Mech part damage states.
#define MECH_PART_UNDAMAGED 1
#define MECH_PART_DAMAGED 2
#define MECH_PART_DAMAGED_BAD 3
#define MECH_PART_WRECKED 4

// Mech power states.
#define MECH_POWER_OFF 0
#define MECH_POWER_TRANSITION 1
#define MECH_POWER_ON 2

/// Multiplier applied to part move/turn delays (which are in deciseconds) to get the mech's delays.
#define MODULAR_MECH_SPEED_MULT 1.5

/// Default paint for exosuit parts.
#define MECH_COLOR_GUNMETAL "#545c68"

/// Fraction of the parts' power_use drained per second while an exosuit is powered on.
#define MODULAR_MECH_IDLE_DRAIN_MULT 0.05

// Drill head hardness. Must match DRILL_BASIC / DRILL_HARDENED in code/modules/vehicles/mecha/equipment/tools/mining_tools.dm.
#define MECH_DRILL_BASIC 1
#define MECH_DRILL_HARDENED 2

// Sides a modular exosuit can topple onto, relative to the way it faces.
#define MECH_FLIP_FRONT "front"
#define MECH_FLIP_BACK "back"
#define MECH_FLIP_LEFT "left side"
#define MECH_FLIP_RIGHT "right side"

/// Highest chance (percent) that an exosuit's stability stops it toppling.
#define MECH_MAX_STABILITY 95
/// Stability gained or lost per point of difference between leg footprint and chassis width.
#define MECH_STABILITY_PER_WIDTH 15

/// Furthest a shoulder weapon can be traversed either side of straight ahead, in degrees.
/// Wider than NTF's normal firing cone: shoulder weapons skip that check (see _core_hooks.dm).
#define MECH_SHOULDER_AIM_MAX 80

// Which side of an exosuit a hit comes from (see /obj/item/mech_part/chassis/proc/get_hit_side()).
#define MECH_HIT_FRONT 1
#define MECH_HIT_SIDE 2
#define MECH_HIT_REAR 3

/// Share of a shot's penetrating damage that reaches the pilot, as on NTF's own mechs.
#define MECH_PENETRATION_TRANSFER 0.9
/// Share of an overwhelming blow or blast's penetrating damage that reaches the pilot: the hull
/// bending in on them, or the exosuit being thrown about. Half a shot's.
#define MECH_CRUSH_TRANSFER 0.45
/// Melee blows and blasts have no penetration of their own to speak of: this much of their damage
/// counts as penetration (on top of any they have), so only overwhelming ones get through.
#define MECH_CRUSH_FORCE_PENETRATION 0.5
/// Traverse step sizes for shoulder weapons, finest first, in degrees.
#define MECH_SHOULDER_AIM_STEPS list(1, 2, 5, 10, 20)
/// Traverse step a new exosuit starts with.
#define MECH_SHOULDER_AIM_DEFAULT_STEP 5

// Ammo for the modular exosuit firearms (equipment/ballistics.dm).
#define MECHA_AMMO_57 "PDW round"
#define MECHA_AMMO_556 "rifle round"
#define MECHA_AMMO_762 "machine gun round"
#define MECHA_AMMO_50BMG "anti-materiel round"
#define MECHA_AMMO_40MM "exosuit grenade"

/// Build with -DMODULAR_MECH_TEST_FOCUS (and -DCIBUILDING) to run only the modular exosuit unit tests.
#ifdef MODULAR_MECH_TEST_FOCUS
#define MODULAR_MECH_FOCUS TRUE
#else
#define MODULAR_MECH_FOCUS FALSE
#endif
