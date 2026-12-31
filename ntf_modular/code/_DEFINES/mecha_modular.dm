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
/// Time for a xeno to pull someone out of an open cockpit.
#define MECH_XENO_PULL_TIME (1 SECONDS)
/// Time for a xeno to force a shut hatch, and a locked one.
#define MECH_XENO_FORCE_TIME (3 SECONDS)
#define MECH_XENO_FORCE_LOCKED_TIME (6 SECONDS)
/// How long a hatch forced by a xeno stays jammed open.
#define MECH_XENO_JAM_TIME (10 SECONDS)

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
/// cockpit_side for a roof hatch, which can't be pinned.
#define MECH_HATCH_TOP "top"

/// Highest chance (percent) that an exosuit's stability stops it toppling.
#define MECH_MAX_STABILITY 95
/// Stability gained or lost per point of difference between leg footprint and chassis width.
#define MECH_STABILITY_PER_WIDTH 15

// Energy shield animations (equipment/shields.dm). Raise and drop times match shield.dmi.
#define MECH_ENERGY_FIELD_RAISE_TIME (0.6 SECONDS)
#define MECH_ENERGY_FIELD_DROP_TIME (0.7 SECONDS)
/// How long it flickers after a hit.
#define MECH_ENERGY_FIELD_DAMAGED_TIME (1.7 SECONDS)

// Getting out of an exosuit that's lying on its cockpit (modular_flip.dm).
/// Time each attempt to squeeze out takes.
#define MECH_PINNED_ESCAPE_TIME (5 SECONDS)
/// Percent chance each attempt works.
#define MECH_PINNED_ESCAPE_CHANCE 20

// Cockpits pinned underwater (modular_flooding.dm). Water levels are percentages of the cockpit.
/// Water per second through a shut hatch.
#define MECH_FLOOD_RATE_SHUT 1.5
/// Water per second through an open hatch or badly damaged chassis.
#define MECH_FLOOD_RATE_OPEN 5
/// Water drained per second once out of the water.
#define MECH_FLOOD_DRAIN_RATE 20
/// Water level where the electrics start failing.
#define MECH_FLOOD_ELECTRICS_LEVEL 25
/// Water level where the pilots start drowning.
#define MECH_FLOOD_DROWN_LEVEL 50
/// Oxygen damage per second while drowning.
#define MECH_FLOOD_OXYLOSS 2.5
/// Percent of the cell's capacity lost per second while powered on and fully flooded.
#define MECH_FLOOD_CELL_LEAK 1
/// Percent chance per second of shorting out while powered on and fully flooded.
#define MECH_FLOOD_SHORT_CHANCE 8
/// Time between flooding sounds.
#define MECH_FLOOD_SOUND_DELAY (3 SECONDS)
/// Range of the flooding sounds, in tiles. The people inside always hear them.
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

// Components in the chest (modular_components.dm).
/// Percent chance per second that nearly broken wiring cuts the power. Less the less damaged it is.
#define MECH_WIRING_FLICKER_CHANCE 15
/// Time per use of nanopaste on a component, and how much of it that repairs.
#define MECH_NANOPASTE_TIME (2 SECONDS)
#define MECH_NANOPASTE_REPAIR 0.34
/// Time and nanopaste to rebuild a chassis that's broken apart.
#define MECH_NANOPASTE_CHASSIS_TIME (8 SECONDS)
#define MECH_NANOPASTE_CHASSIS_COST 10
/// Time to pry a part, or the chassis, out of a wreck.
#define MECH_WRECK_PART_TIME (3 SECONDS)
#define MECH_WRECK_CHASSIS_TIME (6 SECONDS)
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
/// Mass per point of max_integrity for small vehicles, other mechs, and armoured vehicles (per tile covered).
#define MECH_TOW_VEHICLE_MASS_PER_HEALTH 10
#define MECH_TOW_MECHA_MASS_PER_HEALTH 18
#define MECH_TOW_ARMORED_MASS_PER_HEALTH 48
/// Extra mass for the RPL-Y cargo loader, which has little health.
#define MECH_TOW_CARGO_LOADER_COUNTERWEIGHT 8000
/// Furthest the hook can be thrown, and the longest the line runs out to.
#define MECH_TOW_HOOK_RANGE 6
/// Time between the winch's pulses.
#define MECH_TOW_REEL_DELAY (1 SECONDS)
/// Tension added by each pulse on a taut line.
#define MECH_TOW_PULSE_TENSION 3000
/// Share of the tension left on the line after something moves a tile.
#define MECH_TOW_TENSION_KEPT 0.5
/// Percent chance to shift a load that's only just too heavy. Falls off with pull / load to this power.
#define MECH_TOW_LUCK_CHANCE 40
#define MECH_TOW_LUCK_POWER 3
/// Percent chance a pulse against a load that's too heavy makes the exosuit's footing or the line give out.
#define MECH_TOW_GIVE_CHANCE 20
/// Chance to topple instead of slide when pulled harder than its footing. Goes from 0 at SLIDE_FOOTING
/// to MECH_TOW_TIP_CHANCE percent at TIP_FOOTING.
#define MECH_TOW_SLIDE_FOOTING 2500
#define MECH_TOW_TIP_FOOTING 7500
#define MECH_TOW_TIP_CHANCE 85
/// Time between heaves when walking against a load that's too heavy, and the percent chance for each to
/// topple the exosuit, before stability.
#define MECH_TOW_HEAVE_DELAY (1 SECONDS)
#define MECH_TOW_HEAVE_TOPPLE_CHANCE 5
/// Damage per second to a load that's stuck on something, and to the hook.
#define MECH_TOW_JAM_DAMAGE 20
/// Damage per second to a mob being pulled along by the head or body.
#define MECH_TOW_DRAG_DAMAGE 5
/// Thrown hooks come loose this many times faster on mobs.
#define MECH_TOW_THROWN_SLIP 2
/// Damage the hook takes before it tears off.
#define MECH_TOW_ATTACH_HEALTH 120
/// Damage on a hooked arm or leg before it tears off.
#define MECH_TOW_LIMB_TEAR 80
/// Time to attach the hook by hand.
#define MECH_TOW_ATTACH_TIME (1.5 SECONDS)
/// Power each pulse of the winch uses.
#define MECH_TOW_REEL_POWER 30
/// Percent chance per tile to topple while towed on ordinary legs, before stability. Locked legs use it
/// without stability.
#define MECH_TOWED_TOPPLE_CHANCE 25
/// The same for unlocked tracks, wheels and quadlegs.
#define MECH_TOWED_TOPPLE_CHANCE_BRACED 3
/// The same for ordinary legs with the power off, ignoring stability.
#define MECH_TOWED_STIFF_TOPPLE_CHANCE 60
/// Drag per unit of mass on unlocked tracks, wheels or quadlegs.
#define MECH_TOW_ROLLING_DRAG 0.8
/// Drag per unit of mass while toppled.
#define MECH_TOW_FLIPPED_DRAG 1.3
/// Multiplies the terrain topple chance while towed on ordinary legs.
#define MECH_TOWED_TERRAIN_MULT 3
/// Percent chance per tile to topple while winching itself forwards, before stability.
#define MECH_SELF_WINCH_TOPPLE_CHANCE 30
/// The same for tracks, wheels, quadlegs or no legs.
#define MECH_SELF_WINCH_TOPPLE_CHANCE_BRACED 6
/// Multiplier for those when winched backwards or sideways.
#define MECH_SELF_WINCH_TOPPLE_ASKEW 0.3
/// Footing multiplier for locked legs.
#define MECH_LEG_LOCK_FOOTING 3
/// Time each attempt to winch upright takes.
#define MECH_WINCH_RIGHT_TIME (4 SECONDS)
/// Percent chance each attempt works at MECH_WINCH_RIGHT_MASS. Halves when the mass doubles.
#define MECH_WINCH_RIGHT_CHANCE 40
#define MECH_WINCH_RIGHT_MASS 5000
/// Limits for that chance.
#define MECH_WINCH_RIGHT_CHANCE_MIN 5
#define MECH_WINCH_RIGHT_CHANCE_MAX 80
/// Max length of an exosuit's name when renamed by a player.
#define MECH_MAX_PLAYER_NAME 40
/// Time to resist out of the hook.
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
/// Towlines a winch holds, counting the one in use.
#define MECH_TOW_MAX_LINES 2
/// Damage a towline takes before it breaks.
#define MECH_TOW_LINE_HEALTH 75
/// Metal sheets and time to make a new towline.
#define MECH_TOW_LINE_METAL 10
#define MECH_TOW_RESTOCK_TIME (2 SECONDS)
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

/// Exosuit binoculars (equipment/binoculars.dm): how much wider the view gets, as a view radius, and how
/// many tiles ahead it's shifted.
#define MECH_BINOCULARS_RADIUS 4.5
#define MECH_BINOCULARS_OFFSET 8
/// Time the view takes to swing round.
#define MECH_BINOCULARS_SWING_TIME (0.3 SECONDS)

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

/*
 * Heavy things hitting an exosuit, and falling over forwards (modular_crush.dm). Weights are in the same
 * move_resist units as towing: a person is about 1000.
 */
/// Weight per point of max_integrity for ordinary objects (crates, machines, furniture).
#define PHYSICAL_WEIGHT_PER_INTEGRITY 10
/// Lightest and heaviest an ordinary object gets.
#define PHYSICAL_WEIGHT_MIN 100
#define PHYSICAL_WEIGHT_MAX 20000
/// A thrown thing has to weigh more than this share of the exosuit's mass to rock it at all.
#define MECH_IMPACT_MIN_RATIO 0.1
/// Percent chance to topple, before stability, per whole exosuit mass thrown at it past that.
#define MECH_IMPACT_TOPPLE_CHANCE 150
#define MECH_IMPACT_TOPPLE_MAX 90
/// Something heavy thrown at an exosuit does a point of damage per this much weight, up to the maximum.
#define MECH_IMPACT_WEIGHT_PER_DAMAGE 40
#define MECH_IMPACT_DAMAGE_MAX 120
/// Armour does less against that much weight, and against things flung by a towline.
#define MECH_IMPACT_PENETRATION 30
/// Percent chance that an exosuit falling on its front while walking lunges onto the tile ahead.
#define MECH_FORWARD_FALL_CHANCE 65
/// Damage to people under a falling exosuit of MECH_CRUSH_MASS, and to objects.
#define MECH_FALL_CRUSH_DAMAGE 60
#define MECH_FALL_CRUSH_OBJECT_DAMAGE 200
#define MECH_FALL_CRUSH_MASS 6000

/// Thrown by hurl(), with its throwing damage raised for the flight.
#define TRAIT_HURLED "hurled"
#define HURL_TRAIT "hurl"
/// Source of the pass flags and traits an exosuit gets while its jetpack holds it up.
#define MECHA_FLIGHT_TRAIT "modular_mech_flight"

/*
 * Towed loads pushing things, and pulling things loose (equipment/towing_force.dm).
 */
/// A towed load can always push aside things up to this share of its own weight, however hard it is to pull.
#define TOW_PUSH_SHARE 0.25
/// Each second, a load squeezing someone against something does a point of damage per this much weight.
#define TOW_SQUEEZE_WEIGHT_PER_DAMAGE 200
#define TOW_SQUEEZE_DAMAGE_MIN 5
#define TOW_SQUEEZE_DAMAGE_MAX 30
/// How well things hold on against the towline, in the same units as tension.
#define TOW_HOLD_WALL 10000
#define TOW_HOLD_DOOR 8000
#define TOW_HOLD_WINDOW 3000
#define TOW_HOLD_BOLTED 3500
/// Percent chance per pull that something comes loose when pulled exactly as hard as it holds.
#define TOW_WRENCH_CHANCE 20
/// Highest that chance gets.
#define TOW_WRENCH_CHANCE_MAX 80
/// Damage to a door or window for each pull, as a share of the tension.
#define TOW_WRENCH_DAMAGE_MULT 0.01
/// Share of its health something loses when it's torn off its bolts.
#define TOW_UNANCHOR_DAMAGE 0.15
/// Heaviest thing that flies at the exosuit when it comes loose, and the tension it takes.
#define TOW_FLING_WEIGHT 6500
#define TOW_FLING_TENSION 2000

/*
 * Crate racks and trailers.
 */
#define CRATE_RACK_CAPACITY 4
/// Percent chance per tile and per crate that a moving rack falls over.
#define CRATE_RACK_TIP_CHANCE 1.5
/// Brute damage to anyone a loaded rack falls on, plus this much per crate.
#define CRATE_RACK_CRUSH_DAMAGE 30
#define CRATE_RACK_CRUSH_PER_CRATE 10
/// Least damage an item spilled out of a crate does when it hits someone.
#define SPILLED_ITEM_DAMAGE 8
/// How many things one spill throws around. The rest just drop, to keep big crates cheap.
#define SPILL_MAX_THROWN 25
/// Percent chance for a spilled stack to split in two.
#define SPILL_SPLIT_CHANCE 50
/// Drag of a trailer on its wheels per unit of weight.
#define TRAILER_ROLLING_DRAG 0.4
/// Longest train of trailers.
#define TRAILER_MAX_CHAIN 6

/*
 * New equipment.
 */
/// Metal resin projector: sheets it holds, its reach in tiles, and the metal armour plating costs.
#define MECH_RESIN_MAX_METAL 200
#define MECH_RESIN_MAX_PLASTEEL 100
#define MECH_RESIN_RANGE 7
#define MECH_RESIN_PLATING_METAL 2
/// Time for an upgrade sprayed onto a standing barricade to set.
#define MECH_RESIN_UPGRADE_TIME (1.5 SECONDS)
/// Plasma gun modes.
#define MECH_PLASMA_RAPID "rapid"
#define MECH_PLASMA_BLAST "blast"
#define MECH_PLASMA_WINDUP "wind-up"
/// Cargo hold: how many things fit.
#define MECH_CARGO_HOLD_SLOTS 4
/// Dirt in one exosuit shovelful, a sandbag's worth each.
#define MECH_SHOVEL_LOAD 25
/// Jetpack fuel.
#define MECH_JETPACK_FUEL 300
/// Power link modes.
#define MECH_LINK_DRAW "draw power"
#define MECH_LINK_GIVE "give power"
