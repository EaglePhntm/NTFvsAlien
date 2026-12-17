// Reaper: a tier two support caste that evolves from Drone, ported from CMU14 (the CM14 SS14 server),
// which got it from RMC14's Reaper strain and CMSS13 PR #6610. It runs on flesh resin, its own
// resource next to plasma.

// *** Flesh resin *** //
#define REAPER_FLESH_MAX 1000
/// Passive gain per second, but only up to REAPER_FLESH_PASSIVE_CAP.
#define REAPER_FLESH_PASSIVE_GAIN 2
#define REAPER_FLESH_PASSIVE_CAP 300
/// Gain for a slash that lands on a living, non-xeno target.
#define REAPER_FLESH_MELEE_GAIN 5

// *** Flesh Harvest *** //
#define REAPER_HARVEST_GAIN 150
#define REAPER_HARVEST_DELAY (4 SECONDS)
#define REAPER_HARVEST_PLASMA 50
#define REAPER_HARVEST_COOLDOWN (5 SECONDS)
/// Trait on a corpse a Reaper already harvested.
#define TRAIT_REAPER_HARVESTED "reaper_harvested"

// *** Rapture *** //
#define REAPER_RAPTURE_GAIN 60
#define REAPER_RAPTURE_RANGE 3
#define REAPER_RAPTURE_BRUTE 20
/// CMU's 15 Cellular damage; NTF has clone damage for that.
#define REAPER_RAPTURE_CLONE 15
/// adjust_slowdown() amount; about 3 seconds of slowdown on a human.
#define REAPER_RAPTURE_SLOWDOWN 3
#define REAPER_RAPTURE_COOLDOWN (15 SECONDS)

// *** Flesh Bloom *** //
#define REAPER_BLOOM_COST 100
#define REAPER_BLOOM_RANGE 7
#define REAPER_BLOOM_DELAY (2.3 SECONDS)
#define REAPER_BLOOM_DURATION (8 SECONDS)
#define REAPER_BLOOM_DAMAGE 8
#define REAPER_BLOOM_PENETRATION 10
/// Per tile, per second: heals this much brute and this much burn.
#define REAPER_BLOOM_HEAL 8
/// adjust_slowdown() amount per pulse; about 1.5 seconds.
#define REAPER_BLOOM_SLOWDOWN 1.5
#define REAPER_BLOOM_COOLDOWN (25 SECONDS)

// *** Carrion Mantle *** //
#define REAPER_MANTLE_COST 100
#define REAPER_MANTLE_RANGE 5
#define REAPER_MANTLE_DURATION (8 SECONDS)
#define REAPER_MANTLE_SHIELD 200
/// The shield loses this much a second.
#define REAPER_MANTLE_SHIELD_DECAY 25
#define REAPER_MANTLE_ARMOR 15
/// Added to movement delay: about a 10% slowdown.
#define REAPER_MANTLE_SLOWDOWN 0.3
#define REAPER_MANTLE_COOLDOWN (30 SECONDS)
#define MOVESPEED_ID_REAPER_MANTLE "reaper_carrion_mantle"

// *** Red Gas *** //
/// Flesh spent per gas tile, not per cast.
#define REAPER_GAS_COST 20
#define REAPER_GAS_RANGE 7
#define REAPER_GAS_STEP (0.2 SECONDS)
#define REAPER_GAS_DURATION (6 SECONDS)
#define REAPER_GAS_DAMAGE 5
#define REAPER_GAS_PENETRATION 10
#define REAPER_GAS_COOLDOWN (25 SECONDS)
/// How solid the cloud looks; it never blocks sight.
#define REAPER_GAS_ALPHA 150

// *** Reanimate Xeno (CMU's own addition) *** //
#define REAPER_REVIVE_COST 500
#define REAPER_REVIVE_CHARGE (1 MINUTES)
/// The channel has to start within this long of the xeno's death.
#define REAPER_REVIVE_MAX_DEATH_AGE (15 MINUTES)
/// Shared by every Reaper in the hive.
#define REAPER_REVIVE_COOLDOWN (1 MINUTES)
/// Trait on a corpse a Reaper is reviving, so a second Reaper can't spend flesh on it too.
#define TRAIT_REAPER_REVIVING "reaper_reviving"

// *** Keybindings *** //
#define COMSIG_XENOABILITY_REAPER_FLESH_HARVEST "xenoability_reaper_flesh_harvest"
#define COMSIG_XENOABILITY_REAPER_RAPTURE "xenoability_reaper_rapture"
#define COMSIG_XENOABILITY_REAPER_FLESH_BLOOM "xenoability_reaper_flesh_bloom"
#define COMSIG_XENOABILITY_REAPER_CARRION_MANTLE "xenoability_reaper_carrion_mantle"
#define COMSIG_XENOABILITY_REAPER_RED_GAS "xenoability_reaper_red_gas"
#define COMSIG_XENOABILITY_REAPER_REVIVE "xenoability_reaper_revive"
