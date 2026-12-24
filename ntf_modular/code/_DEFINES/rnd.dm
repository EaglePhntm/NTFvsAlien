// R&D defines

/// Machines that can print a design
#define RND_BUILD_PROTOLATHE (1<<0)
#define RND_BUILD_IMPRINTER (1<<1)
#define RND_BUILD_MECHFAB (1<<2)

/// Material units in one sheet
#define RND_SHEET_UNITS 100

#define RND_MAT_METAL "metal"
#define RND_MAT_GLASS "glass"
#define RND_MAT_PLASTEEL "plasteel"
#define RND_MAT_PLASTIC "plastic"
#define RND_MAT_PHORON "phoron"
#define RND_MAT_SILVER "silver"
#define RND_MAT_GOLD "gold"
#define RND_MAT_URANIUM "uranium"
#define RND_MAT_DIAMOND "diamond"

/// Tech node states
#define RND_NODE_RESEARCHED "researched"
#define RND_NODE_AVAILABLE "available"
#define RND_NODE_LOCKED "locked"

/// Link range in tiles, needs line of sight
#define RND_LINK_RANGE 7
/// Points a faction's techweb starts with.
#define RND_STARTING_POINTS 1500
/// Points per second from the first server, extra servers give half
#define RND_SERVER_POINTS_PER_SECOND 2
/// Points for the first scan of an object type
#define RND_DISCOVERY_POINTS 20

/// Artifact kinds, these give insight toward hidden techs
#define RND_ARTIFACT_INTEL "intel"
#define RND_ARTIFACT_EXCAVATION "excavation"
#define RND_ARTIFACT_ALIEN "alien"
#define RND_ARTIFACT_SALVAGE "salvage"

/// Hidden techs picked each round
#define RND_HIDDEN_PER_ROUND 4
