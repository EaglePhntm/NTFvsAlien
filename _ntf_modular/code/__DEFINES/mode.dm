///How many psy points are gave every 2 seconds by an embryo at low pop
#define EMBRYO_PSY_POINTS_REWARD_MAX 0.48
///How many psy points are gave every 2 seconds by an embyro at high pop
#define EMBRYO_PSY_POINTS_REWARD_MIN 0.16
///How much of the embryo reward is given immediately rather than on birth
#define EMBRYO_REWARD_IMMEDIATE_FRACTION 0.1
///How much of the embryo reward is given on birth rather than immediately
#define EMBRYO_REWARD_DELAYED_FRACTION (1 - EMBRYO_REWARD_IMMEDIATE_FRACTION)
///Multiplier for delayed embryo rewards
#define EMBRYO_REWARD_DELAYED_MULTIPLIER (EMBRYO_REWARD_DELAYED_FRACTION/EMBRYO_REWARD_IMMEDIATE_FRACTION)
///how many ambrosia per supply point from intel
#define INTEL_AMBROSIA_PER_SUPPLY_POINT (1/120)
#define MAX_FACEHUGGERS 8

///extra round type flags
#define MODE_2_CAMPAIGN_LITE_SUPPORT (1<<0)
///Only disables joining as an observer.
#define MODE_2_NO_GHOSTS (1<<1)
///makes it not possible to cap the alamo.
#define MODE_2_NO_ABDUCT (1<<2)

#define MODE_2_SURVIVAL (1<<3)
///disables leaving bodies etc, alot of things as a dead guy.
#define MODE_2_NO_GHOSTS_STRICT (1<<4)
#define MODE_2_SINGLE_USE_NUKE_DISK_GENERATOR (1<<5)
///This flag being present makes things such as larva bursting cloneloss and relevant limits NOT happen. It must not be used in PVP modes.
#define MODE_2_CHILL_RULES (1<<6)
#define MODE_2_MINER_RUSH_PROT (1<<7)
#define MODE_2_ALLOW_LOADOUTS (1<<8)
///Players who opted in can be picked as colony antagonists. See /datum/antag_roller.
#define MODE_2_ANTAGS (1<<9)
///People can leave the ground map by its edges, and travel to the outerlands and back.
#define MODE_2_OUTERLANDS_TRAVEL (1<<10)
#define MODE_2_DISALLOW_RECLONE (1<<11)
///Groups of new people fly in now and then, played by ghosts. See SSarrivals.
#define MODE_2_ARRIVALS (1<<12)
