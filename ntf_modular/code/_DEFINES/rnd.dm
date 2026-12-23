// Research and development: shared defines. Kept in _DEFINES so every module can use them: a list key whose
// define comes later in the include order compiles without an error, as the define's own name.

/// Machines that can print a design (a design can set several).
#define RND_BUILD_PROTOLATHE (1<<0)
#define RND_BUILD_IMPRINTER (1<<1)
#define RND_BUILD_MECHFAB (1<<2)

/// Material units in one sheet. Design costs are in units, so 50 is half a sheet.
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

/// States of a tech node for one techweb.
#define RND_NODE_RESEARCHED "researched"
#define RND_NODE_AVAILABLE "available"
#define RND_NODE_LOCKED "locked"

/// How far (in tiles, with a clear line of sight) a console or server reaches the lathes it links to.
#define RND_LINK_RANGE 7
/// Points a faction's techweb starts with.
#define RND_STARTING_POINTS 1500
/// Points per second the first working server makes. Each further server adds half as much.
#define RND_SERVER_POINTS_PER_SECOND 2
/// Points for scanning a kind of object no one in the faction has scanned before.
#define RND_DISCOVERY_POINTS 20

/// Kinds of artifact the destructive analyzer turns into insight toward hidden techs.
#define RND_ARTIFACT_INTEL "intel"
#define RND_ARTIFACT_EXCAVATION "excavation"
#define RND_ARTIFACT_ALIEN "alien"
#define RND_ARTIFACT_SALVAGE "salvage"

/// How many of the hidden techs are rolled into the tree each round.
#define RND_HIDDEN_PER_ROUND 4
