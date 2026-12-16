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
/// Time to crowbar an unlocked cockpit open from outside and pull the pilots out (NTF's own time).
#define MECH_HATCH_PRY_TIME (2 SECONDS)
/// Time to crowbar a locked cockpit hatch open from outside and pull the pilots out.
#define MECH_LOCKED_HATCH_PRY_TIME (15 SECONDS)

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

/*
 * Towing winch (equipment/towing.dm). Forces are in NTF's move_force/move_resist units, where an
 * ordinary person or crate resists with 1000.
 */
/// An exosuit's mass per point of its parts' max_damage, in move_resist units.
#define MECH_TOW_MASS_PER_HEALTH 10
/// Mass each piece of mounted equipment adds, before MECH_TOW_MASS_PER_HEALTH.
#define MECH_TOW_EQUIPMENT_MASS 25
/// How hard the winch motor reels in.
#define MECH_TOW_WINCH_FORCE 20000
/// Tension the towline takes before it snaps.
#define MECH_TOW_LINE_STRENGTH 15000
/// Load of anything that isn't a modular exosuit but is a vehicle (mechs, power loaders...).
#define MECH_TOW_VEHICLE_LOAD 8000
/// Furthest the hook can be thrown, and the longest the line runs out to.
#define MECH_TOW_HOOK_RANGE 6
/// Time between winch reels, each one tile of line.
#define MECH_TOW_REEL_DELAY (1 SECONDS)
/// Power each reel of the winch uses.
#define MECH_TOW_REEL_POWER 30
/// Percent chance an exosuit dragged by its own towline falls over, unless its legs are made to anchor.
#define MECH_TOW_TOPPLE_CHANCE 70
/// Time for someone hooked to work the hook loose.
#define MECH_TOW_UNHOOK_TIME (3 SECONDS)
/// Towline modes.
#define MECH_TOW_MODE_TOW "tow"
#define MECH_TOW_MODE_WINCH "winch"
/// Free spool: the drum lets line out as the ends move apart (up to MECH_TOW_HOOK_RANGE), so it's never taut till then.
#define MECH_TOW_MODE_SLACK "slack"
/// Damage from a snapped line whipping across anyone standing along it.
#define MECH_TOW_WHIPLASH_DAMAGE 25
/// Time to cut through the line with wirecutters.
#define MECH_TOW_CUT_TIME (4 SECONDS)
/// Load of a wreck other than a modular exosuit's: a dead mech dragging on its side.
#define MECH_TOW_WRECK_LOAD 6000

/// Spotlight modes (equipment/spotlight.dm): lit all round, or a beam thrown ahead.
#define MECH_SPOTLIGHT_FLOOD "flood"
#define MECH_SPOTLIGHT_BEAM "beam"
/// Furthest ahead a spotlight beam lands, in tiles.
#define MECH_SPOTLIGHT_BEAM_REACH 3
/// A beam's light range and power at 100% brightness: tighter than the floodlight, but brighter.
#define MECH_SPOTLIGHT_BEAM_RANGE 4
#define MECH_SPOTLIGHT_BEAM_POWER 1.5

/// Gravitational catapult modes (equipment/foundation_equipment.dm).
#define MECH_CATAPULT_SINGLE "single"
#define MECH_CATAPULT_AREA "area"

/// Jumping and climbing (modular_jump.dm).
/// Mass, in get_tow_mass() units, of an exosuit light enough to jump at its legs' full agility.
#define MECH_JUMP_LIGHT_MASS 3500
/// Jump potential needed to actually clear anything. Below it a jump is a hop on the spot.
#define MECH_JUMP_MIN_POTENTIAL 1
/// Jump potential needed to clear an obstacle and land beyond it in one go.
#define MECH_JUMP_LONG_POTENTIAL 3
/// Jump potential at which clearing an obstacle carries no risk of a fall.
#define MECH_JUMP_SAFE_POTENTIAL 4
/// Chance to fall, in percent, per point of jump potential short of MECH_JUMP_SAFE_POTENTIAL.
#define MECH_JUMP_RISK_PER_POINT 12
/// Strongest window (by max integrity) a jumping exosuit crashes through: a reinforced one.
#define MECH_JUMP_WINDOW_BREAK_INTEGRITY 100
/// Chance to fall after slamming into something too strong to crash through mid-jump.
#define MECH_JUMP_SLAM_TOPPLE 60
/// Damage the exosuit takes slamming into something mid-jump.
#define MECH_JUMP_SLAM_DAMAGE 20
/// Time between jumps.
#define MECH_JUMP_COOLDOWN (2 SECONDS)
/// Time in the air per tile of a jump.
#define MECH_JUMP_STEP_TIME (0.25 SECONDS)
/// Time spider legs take to crawl over an obstacle.
#define MECH_CRAWL_TIME (1.5 SECONDS)
/// Time other legs take to clamber over an obstacle.
#define MECH_CLIMB_TIME (2.5 SECONDS)
/// Chance, in percent, that other legs fail to clamber over an obstacle.
#define MECH_CLIMB_FAIL_CHANCE 40
/// Chance to fall when clambering fails.
#define MECH_CLIMB_FAIL_TOPPLE 50
/// Chance to fall even when clambering works.
#define MECH_CLIMB_TOPPLE 15
/// Cooldown between jumps.
#define COOLDOWN_MECHA_JUMP "modular_mech_jump"
/// Source for the pass flags a jumping or climbing exosuit gets.
#define MECHA_JUMP_TRAIT "modular_mech_jump"
/// Steps in a row that count as a full run-up.
#define MECH_JUMP_MAX_MOMENTUM 3

/// Shots in a burst, for full-auto guns set to fire in bursts.
#define MECH_BURST_SHOTS 3

/// Fire armour on exosuit parts that don't set their own (as on NTF's greyscale mechs).
#define MECH_PART_FIRE_ARMOR 25
/// Acid armour on exosuit parts that don't set their own (as on NTF's greyscale mechs).
#define MECH_PART_ACID_ARMOR 30
/// Ground fire burns an exosuit's legs for this much of its burn level, once a second.
#define MECH_GROUND_FIRE_DAMAGE_MULT 0.3
/// Acid spray burns an exosuit's legs for this much of the spray's structure damage.
#define MECH_GROUND_ACID_DAMAGE_MULT 0.5
#define COOLDOWN_MECHA_GROUND_FIRE "modular_mech_ground_fire"
#define COOLDOWN_MECHA_GROUND_ACID "modular_mech_ground_acid"

