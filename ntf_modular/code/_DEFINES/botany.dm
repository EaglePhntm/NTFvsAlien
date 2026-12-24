// Limits of what a plant can be bred to. A plant that starts out beyond one of these keeps what it has.
#define MAX_PLANT_YIELD 10
#define MAX_PLANT_LIFESPAN 100
#define MAX_PLANT_ENDURANCE 100
#define MIN_PLANT_ENDURANCE 10
#define MAX_PLANT_PRODUCTION 10
#define MAX_PLANT_POTENCY 100
#define MAX_PLANT_INSTABILITY 100
#define MAX_PLANT_WEEDRATE 10
#define MAX_PLANT_WEEDCHANCE 67

/// How much a plant can hold once somebody has been tinkering with it
#define PLANT_REAGENT_VOLUME 100
/// Plants that nobody has touched are not more unstable than this, so that ordinary farming stays predictable
#define MAX_STARTING_INSTABILITY 15
/// Plant health needed to cut genes out of it
#define GENE_SHEAR_MIN_HEALTH 15
/// Endurance needed to lock a mutation with a somatoray
#define FLORA_GUN_MIN_ENDURANCE 20

/// Can be cut out, by gene shears or the DNA manipulator
#define PLANT_GENE_REMOVABLE (1<<0)
/// Can show up by itself in very unstable plants
#define PLANT_GENE_MUTATABLE (1<<1)
/// Can be copied onto a disk
#define PLANT_GENE_EXTRACTABLE (1<<2)
/// What almost every trait has
#define PLANT_GENE_NORMAL (PLANT_GENE_REMOVABLE|PLANT_GENE_MUTATABLE|PLANT_GENE_EXTRACTABLE)

// Traits that share one of these don't fit on the same plant
#define GLOW_ID (1<<0)
#define PLANT_TYPE_ID (1<<1)
#define TEMP_CHANGE_ID (1<<2)
#define CONTENTS_CHANGE_ID (1<<3)
#define THROW_IMPACT_ID (1<<4)
#define REAGENT_TRANSFER_ID (1<<5)

// The stats of a plant, as they are called in the interfaces
#define PLANT_STAT_POTENCY "Potency"
#define PLANT_STAT_YIELD "Yield"
#define PLANT_STAT_PRODUCTION "Production speed"
#define PLANT_STAT_ENDURANCE "Endurance"
#define PLANT_STAT_LIFESPAN "Lifespan"
#define PLANT_STAT_WEED_RATE "Weed growth rate"
#define PLANT_STAT_WEED_CHANCE "Weed vulnerability"
#define PLANT_STAT_INSTABILITY "Instability"

// What a tray or a bed of soil is good at
/// Three grafts can be taken from a plant instead of one, and grafts grow roots
#define TRAY_GRAFTS (1<<0)
/// Mushrooms grow faster
#define TRAY_MUSHROOMS (1<<1)
/// Loses half as much water
#define TRAY_KEEPS_WATER (1<<2)
/// Loses half as many nutrients
#define TRAY_KEEPS_NUTRIENTS (1<<3)
/// Slowly makes its own nutrients
#define TRAY_SELF_FEEDING (1<<4)

/// Does something when it is used in hand
#define ATTACK_SELF_ID (1<<6)
/// Returned by such a plant, so that it doesn't get eaten as well
#define COMPONENT_PLANT_USED (1<<0)

// Plants that don't simply drop their products
/// Drops organs and limbs
#define HARVEST_ORGANS "organs"
/// Nothing but more seeds
#define HARVEST_SEEDS "seeds"
/// A walking plant that helps whoever grew it
#define HARVEST_SEEDLING "seedling"
/// A new body for whoever's blood is in the seeds
#define HARVEST_POD_PERSON "pod person"

/// How much more weeds semiaquatic plants attract in a tray
#define SEMIAQUATIC_WEED_MULTIPLIER 1.5
/// What a tray does to the yield of plants that need soil
#define SOIL_LOVER_YIELD_MULTIPLIER 0.7

/// The seed of the gatfruit shoots these
#define CALIBER_PEA "peas"

/// Flowers can be worn in your hair
#define FLOWER_WORN_ICONS list( \
	slot_head_str = 'ntf_modular/icons/mob/clothing/flowers.dmi', \
	slot_l_hand_str = 'ntf_modular/icons/mob/inhands/flowers_left.dmi', \
	slot_r_hand_str = 'ntf_modular/icons/mob/inhands/flowers_right.dmi', \
)
