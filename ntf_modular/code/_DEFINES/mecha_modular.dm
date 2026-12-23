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
#define MECH_SOFTWARE_WEAPONS "weapon systems"

// Mech part damage states.
#define MECH_PART_UNDAMAGED 1
#define MECH_PART_DAMAGED 2
#define MECH_PART_DAMAGED_BAD 3
#define MECH_PART_WRECKED 4

// Mech power states.
#define MECH_POWER_OFF 0
#define MECH_POWER_TRANSITION 1
#define MECH_POWER_ON 2

/// Default paint for exosuit parts.
#define MECH_COLOR_GUNMETAL "#545c68"

// Sides a modular exosuit can topple onto, relative to the way it faces.
#define MECH_FLIP_FRONT "front"
#define MECH_FLIP_BACK "back"
#define MECH_FLIP_LEFT "left side"
#define MECH_FLIP_RIGHT "right side"
/// A chassis's cockpit_side for a hatch in the roof: no side it can fall on pins that.
#define MECH_HATCH_TOP "top"

/// Highest chance (percent) that an exosuit's stability stops it toppling.
#define MECH_MAX_STABILITY 95
/// Stability gained or lost per point of difference between leg footprint and chassis width.
#define MECH_STABILITY_PER_WIDTH 15

// Energy shield field animations (equipment/shields.dm). The first and last match shield.dmi.
#define MECH_ENERGY_FIELD_RAISE_TIME (0.6 SECONDS)
#define MECH_ENERGY_FIELD_DROP_TIME (0.7 SECONDS)
/// How long it keeps flickering after a hit.
#define MECH_ENERGY_FIELD_DAMAGED_TIME (1.7 SECONDS)

// Getting out of an exosuit that's lying on its cockpit (modular_flip.dm).
/// Time each attempt to squeeze out takes.
#define MECH_PINNED_ESCAPE_TIME (5 SECONDS)
/// Percent chance each attempt works. At 20%, five attempts (25 seconds) on average.
#define MECH_PINNED_ESCAPE_CHANCE 20

// Cockpits pinned underwater (modular_flooding.dm). Water levels are percentages of the cockpit.
/// Water that seeps in each second past a shut hatch.
#define MECH_FLOOD_RATE_SHUT 1.5
/// Water that pours in each second through an open hatch or a badly damaged chassis.
#define MECH_FLOOD_RATE_OPEN 5
/// Water that drains out each second once the cockpit is clear of the water.
#define MECH_FLOOD_DRAIN_RATE 20
/// Water level at which the electrics start leaking charge and shorting out.
#define MECH_FLOOD_ELECTRICS_LEVEL 25
/// Water level at which it's over the pilot's head.
#define MECH_FLOOD_DROWN_LEVEL 50
/// Oxygen damage per second while drowning, on top of the suffocation from not breathing.
#define MECH_FLOOD_OXYLOSS 2.5
/// Percent of the cell's capacity that leaks away each second in a completely flooded, running exosuit.
#define MECH_FLOOD_CELL_LEAK 1
/// Percent chance each second that a completely flooded, running exosuit shorts out and shuts down.
#define MECH_FLOOD_SHORT_CHANCE 8
/// Time between the sounds of water getting into a cockpit, and of someone drowning in it.
#define MECH_FLOOD_SOUND_DELAY (3 SECONDS)
/// How far from the exosuit those sounds carry, in tiles: 1.5 is the eight tiles around it. The people inside always hear them.
#define MECH_FLOOD_SOUND_RANGE 1.5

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
/// Tension the towline takes before it snaps.
#define MECH_TOW_LINE_STRENGTH 15000
/// Mass of other vehicles per point of max_integrity: anything small on wheels, other mechs, and
/// armoured vehicles (per tile they cover, so a tank is far heavier than a tankette).
#define MECH_TOW_VEHICLE_MASS_PER_HEALTH 10
#define MECH_TOW_MECHA_MASS_PER_HEALTH 18
#define MECH_TOW_ARMORED_MASS_PER_HEALTH 48
/// Counterweight on the RPL-Y cargo loader, which has little health but is built like a forklift.
#define MECH_TOW_CARGO_LOADER_COUNTERWEIGHT 8000
/// Furthest the hook can be thrown, and the longest the line runs out to.
#define MECH_TOW_HOOK_RANGE 6
/// Time between the winch's pulses.
#define MECH_TOW_REEL_DELAY (1 SECONDS)
/// Tension each pulse winds onto a taut line. Once there's enough to shift one end, that end moves.
#define MECH_TOW_PULSE_TENSION 3000
/// Share of the tension left on the line after something moves a tile.
#define MECH_TOW_TENSION_KEPT 0.5
/// Percent chance a pulse, or a heave, shifts a load just too heavy for it. It falls off with this
/// power of how much too heavy: at 3, a load twice too heavy has an eighth of the chance.
#define MECH_TOW_LUCK_CHANCE 40
#define MECH_TOW_LUCK_POWER 3
/// Percent chance a pulse against a load that's too heavy is the one the exosuit's footing gives out on
/// (or, past MECH_TOW_LINE_STRENGTH, the line).
#define MECH_TOW_GIVE_CHANCE 20
/// Pulled harder than its footing holds, an exosuit slides or tips over. At or below the first footing it
/// always slides; from there the chance to tip climbs to MECH_TOW_TIP_CHANCE percent at the second.
#define MECH_TOW_SLIDE_FOOTING 2500
#define MECH_TOW_TIP_FOOTING 7500
#define MECH_TOW_TIP_CHANCE 85
/// Walking against a load that's too heavy, time between heaves, and the percent chance, before
/// stability, that each one topples the exosuit.
#define MECH_TOW_HEAVE_DELAY (1 SECONDS)
#define MECH_TOW_HEAVE_TOPPLE_CHANCE 5
/// A load pulled against something it can't get past takes this much damage a second, and so does what the
/// hook's fixed to (MECH_TOW_ATTACH_HEALTH). A person's arm or leg gives out first, at MECH_TOW_LIMB_TEAR.
#define MECH_TOW_JAM_DAMAGE 20
/// The same for being pulled along freely by the head or body. Arms and legs take that without harm.
#define MECH_TOW_DRAG_DAMAGE 5
/// A hook thrown at someone only catches on what they're wearing: it does no harm, but works loose this much faster.
#define MECH_TOW_THROWN_SLIP 2
#define MECH_TOW_ATTACH_HEALTH 120
#define MECH_TOW_LIMB_TEAR 80
/// Time for someone on foot to fix the hook onto something.
#define MECH_TOW_ATTACH_TIME (1.5 SECONDS)
/// Power each pulse of the winch uses.
#define MECH_TOW_REEL_POWER 30
/// Percent chance, before stability, that each tile an exosuit on ordinary legs, powered up, is towed
/// or winched along topples it. Locked tracks, wheels or quadlegs risk this much whatever their stability.
/// It can't trip while the winch is reeling it in and it's right next to the exosuit towing it.
#define MECH_TOWED_TOPPLE_CHANCE 25
/// The same for tracks, wheels and quadlegs left free, which just roll or scuttle along.
#define MECH_TOWED_TOPPLE_CHANCE_BRACED 3
/// Percent chance a tile, whatever its stability, for one towed on ordinary legs with its power off:
/// they're stiff, so it can't keep up.
#define MECH_TOWED_STIFF_TOPPLE_CHANCE 60
/// How hard anything on free tracks, wheels or quadlegs is to tow, per unit of mass. Locked, it digs in.
#define MECH_TOW_ROLLING_DRAG 0.8
/// How hard an exosuit lying on the ground is to drag, per unit of mass.
#define MECH_TOW_FLIPPED_DRAG 1.3
/// Bad footing (water, stairs, broken floor) adds its own chance this many times over for one on ordinary legs being towed.
#define MECH_TOWED_TERRAIN_MULT 3
/// Percent chance, before stability, that each tile an exosuit winches itself forwards topples it.
#define MECH_SELF_WINCH_TOPPLE_CHANCE 30
/// The same for low, wide bases: tracks, wheels, quadlegs, or no legs at all.
#define MECH_SELF_WINCH_TOPPLE_CHANCE_BRACED 6
/// Those chances are multiplied by this when it's winched backwards or sideways.
#define MECH_SELF_WINCH_TOPPLE_ASKEW 0.3
/// Locked tracks, wheels or quadlegs make the exosuit this many times harder to drag.
#define MECH_LEG_LOCK_FOOTING 3
/// Time each attempt by a toppled exosuit to winch itself upright takes.
#define MECH_WINCH_RIGHT_TIME (4 SECONDS)
/// Percent chance each attempt works for an exosuit of MECH_WINCH_RIGHT_MASS. Twice the mass, half the chance.
#define MECH_WINCH_RIGHT_CHANCE 40
#define MECH_WINCH_RIGHT_MASS 5000
/// The least and most that chance can be, however heavy or light the exosuit.
#define MECH_WINCH_RIGHT_CHANCE_MIN 5
#define MECH_WINCH_RIGHT_CHANCE_MAX 80
/// Longest name a player can give an exosuit, in characters.
#define MECH_MAX_PLAYER_NAME 40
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

#define POWER_USAGE_TINY 1
#define POWER_USAGE_LOW 3
#define POWER_USAGE_MED 8
#define POWER_USAGE_HIGH 16
