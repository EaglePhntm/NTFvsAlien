// Areas for the generated colony map "Sector Alpha" (_maps/sector_alpha.json).
// Generated rooms are appended by gen_sector_alpha.py from tools/sector_alpha_areas_base.dm.
// The map itself is written by NTF_patches/sector_alpha_map/tools/gen_sector_alpha.py.

/area/sector_alpha
	name = "Sector Alpha"
	icon_state = "green"
	always_unpowered = TRUE
	outside = TRUE
	ceiling = CEILING_NONE
	minimap_color = MINIMAP_AREA_JUNGLE
	ambience = list('sound/ambience/jungle_amb1.ogg')

// ---- Open ground ----
/area/sector_alpha/plains
	name = "Central Plains"
/area/sector_alpha/plains/west
	name = "Western Plains"
/area/sector_alpha/plains/east
	name = "Eastern Plains"
/area/sector_alpha/plains/south
	name = "Southern Plains"
/area/sector_alpha/plains/north
	name = "Northern Meadows"

/area/sector_alpha/river
	name = "Riverbanks"
	icon_state = "blue"
/area/sector_alpha/river/north
	name = "Northern River"
/area/sector_alpha/river/east
	name = "Eastern River"
/area/sector_alpha/river/south
	name = "Southern Creek"

/area/sector_alpha/mountain
	name = "Highlands"
	icon_state = "cave"
	ceiling = CEILING_DEEP_UNDERGROUND
	outside = FALSE
	minimap_color = MINIMAP_AREA_CAVES

/area/sector_alpha/road
	name = "Colony Road"
	icon_state = "yellow"

/area/sector_alpha/farmland_west
	name = "Hollis Farm"
	icon_state = "hydro"
	minimap_color = MINIMAP_AREA_LIVING
/area/sector_alpha/farmland_east
	name = "Ridge Farm"
	icon_state = "hydro"
	minimap_color = MINIMAP_AREA_LIVING

/area/sector_alpha/old_town
	name = "Abandoned Town"
	icon_state = "red"
	minimap_color = MINIMAP_AREA_COLONY
/area/sector_alpha/contested
	name = "Contested Town"
	icon_state = "red"
	minimap_color = MINIMAP_AREA_SEC
/area/sector_alpha/north_town
	name = "Kessler"
	icon_state = "red"
	outside = FALSE
	ceiling = CEILING_UNDERGROUND
	minimap_color = MINIMAP_AREA_COLONY
	ambience = list('sound/ambience/ambicave.ogg')
/area/sector_alpha/hive
	name = "Infested Caves"
	icon_state = "purple"
	outside = FALSE
	ceiling = CEILING_UNDERGROUND
	minimap_color = MINIMAP_AREA_RESEARCH_CAVE
	ambience = list('sound/ambience/ambicave.ogg')
/area/sector_alpha/caves
	name = "Highland Caves"
	icon_state = "cave"
	outside = FALSE
	ceiling = CEILING_UNDERGROUND
	minimap_color = MINIMAP_AREA_CAVES
	ambience = list('sound/ambience/ambicave.ogg')
/area/sector_alpha/poi
	name = "Wilderness Site"
	icon_state = "green"
/area/sector_alpha/colony_grounds
	name = "Colony Grounds"
	minimap_color = MINIMAP_AREA_COLONY
/area/sector_alpha/outpost_yard
	name = "Border Base"
	icon_state = "security"
	minimap_color = MINIMAP_AREA_SEC
/area/sector_alpha/border_glacis
	name = "Border Base Perimeter"
	icon_state = "security"
	minimap_color = MINIMAP_AREA_SEC
/area/sector_alpha/border_crossing
	name = "Border Crossing"
	icon_state = "security"
	minimap_color = MINIMAP_AREA_SEC
/area/sector_alpha/border_strip
	name = "Border Patrol Strip"
	icon_state = "security"
	minimap_color = MINIMAP_AREA_SEC

// The other side of the border: sealed off by unmeltable walls, an indestructible gate and a cliff.
// Nobody can land, drop or fire support into it; it is there to be looked at through the border glass.
/area/sector_alpha/border_far
	name = "Across the Border"
	icon_state = "red"
	ceiling = CEILING_DEEP_UNDERGROUND_METAL
	minimap_color = MINIMAP_AREA_CAVES
/area/sector_alpha/border_far/building
	outside = FALSE
	requires_power = FALSE
	always_unpowered = FALSE

/area/sector_alpha/industrial_yard
	name = "Industrial District"
	icon_state = "engine"
	minimap_color = MINIMAP_AREA_ENGI

// ---- Interiors ----
/area/sector_alpha/indoors
	name = "Building"
	icon_state = "blue"
	outside = FALSE
	ceiling = CEILING_METAL
	always_unpowered = FALSE
	minimap_color = MINIMAP_AREA_COLONY
	ambience = list('sound/ambience/ambigen1.ogg')

/area/sector_alpha/indoors/colony
	name = "Colony Hub"
/area/sector_alpha/indoors/colony/hall
	name = "Colony Central Hall"
	minimap_color = MINIMAP_AREA_COMMAND
/area/sector_alpha/indoors/colony/generator
	name = "Colony Generator Room"
	icon_state = "engine"
	minimap_color = MINIMAP_AREA_ENGI
/area/sector_alpha/indoors/colony/corridor
	name = "Colony Walkways"
	ceiling = CEILING_GLASS
/area/sector_alpha/indoors/colony/dorms
	name = "Colony Dormitories"
	minimap_color = MINIMAP_AREA_LIVING
/area/sector_alpha/indoors/colony/medbay
	name = "Colony Medbay"
	icon_state = "medbay"
	minimap_color = MINIMAP_AREA_MEDBAY
/area/sector_alpha/indoors/colony/canteen
	name = "Colony Canteen"
	icon_state = "kitchen"
	minimap_color = MINIMAP_AREA_LIVING
/area/sector_alpha/indoors/colony/security
	name = "Colony Marshals' Office"
	icon_state = "security"
	minimap_color = MINIMAP_AREA_SEC
/area/sector_alpha/indoors/colony/research
	name = "Colony Research Pod"
	icon_state = "research"
	minimap_color = MINIMAP_AREA_RESEARCH
/area/sector_alpha/indoors/colony/engineering
	name = "Colony Engineering Pod"
	icon_state = "engine"
	minimap_color = MINIMAP_AREA_ENGI
/area/sector_alpha/indoors/colony/hydroponics
	name = "Colony Hydroponics Pod"
	icon_state = "hydro"
	minimap_color = MINIMAP_AREA_LIVING
/area/sector_alpha/indoors/colony/chapel
	name = "Colony Chapel and Bar"
	icon_state = "chapel"
	minimap_color = MINIMAP_AREA_LIVING

/area/sector_alpha/indoors/outpost
	name = "Border Base"
	icon_state = "security"
	minimap_color = MINIMAP_AREA_SEC
/area/sector_alpha/indoors/outpost/command
	name = "Militia Command Post"
	minimap_color = MINIMAP_AREA_COMMAND
/area/sector_alpha/indoors/outpost/armory
	name = "Militia Armory"
/area/sector_alpha/indoors/outpost/garage
	name = "Militia Motor Pool"
	minimap_color = MINIMAP_AREA_REQ

/area/sector_alpha/indoors/industrial
	name = "Manufacturing Plant"
	icon_state = "engine"
	minimap_color = MINIMAP_AREA_ENGI
/area/sector_alpha/indoors/industrial/warehouse
	name = "Industrial Warehouse"
	minimap_color = MINIMAP_AREA_REQ
/area/sector_alpha/indoors/industrial/power
	name = "Geothermal Plant"

/area/sector_alpha/indoors/farm
	name = "Farmhouse"
	icon_state = "hydro"
	minimap_color = MINIMAP_AREA_LIVING
/area/sector_alpha/indoors/farm/greenhouse
	name = "Greenhouse"
	ceiling = CEILING_GLASS

// Ruins start with drained APCs and holed roofs.
/area/sector_alpha/indoors/ruins
	name = "Ruined Building"
	icon_state = "red"
	ceiling = CEILING_GLASS
/area/sector_alpha/indoors/ruins/contested
	name = "Contested Town Building"
	ceiling = CEILING_METAL
/area/sector_alpha/indoors/ruins/comms
	name = "Contested Town Comms Center"
	ceiling = CEILING_METAL
	minimap_color = MINIMAP_AREA_COMMAND

// ---- Generated by gen_sector_alpha.py: one area per room type in each complex ----
/area/sector_alpha/caves/knoll
	name = "Knoll Hollow"
/area/sector_alpha/caves/mine
	name = "Old Mine"
/area/sector_alpha/caves/ridge
	name = "Ridge Caves"
/area/sector_alpha/caves/smugglers
	name = "Smugglers' Cave"
/area/sector_alpha/farmland_east/fallow
	name = "Ridge Farm Fallow Field"
/area/sector_alpha/farmland_east/maize
	name = "Ridge Farm Maize Field"
/area/sector_alpha/farmland_east/orchard
	name = "Ridge Farm Orchard"
/area/sector_alpha/farmland_east/pasture
	name = "Ridge Farm Pasture"
/area/sector_alpha/farmland_east/veg
	name = "Ridge Farm Vegetable Beds"
/area/sector_alpha/farmland_east/yard
	name = "Ridge Farm Farmyard"
/area/sector_alpha/farmland_west/fallow
	name = "Hollis Farm Fallow Field"
/area/sector_alpha/farmland_west/flowers
	name = "Hollis Farm Sunflower Field"
/area/sector_alpha/farmland_west/maize
	name = "Hollis Farm Maize Field"
/area/sector_alpha/farmland_west/orchard
	name = "Hollis Farm Orchard"
/area/sector_alpha/farmland_west/veg
	name = "Hollis Farm Vegetable Beds"
/area/sector_alpha/farmland_west/wheat
	name = "Hollis Farm Wheat Field"
/area/sector_alpha/farmland_west/yard
	name = "Hollis Farm Farmyard"
/area/sector_alpha/indoors/checkpoint
	name = "Checkpoint Booth"
/area/sector_alpha/indoors/diner/dining
	name = "Waypoint Diner"
/area/sector_alpha/indoors/diner/kitchen
	name = "Diner Kitchen"
/area/sector_alpha/indoors/diner/restroom
	name = "Diner Restrooms"
/area/sector_alpha/indoors/farm/a/barn
	name = "Hollis Farm Barn"
/area/sector_alpha/indoors/farm/a/bathroom
	name = "Hollis Farm Farmhouse Bathroom"
/area/sector_alpha/indoors/farm/a/bedroom
	name = "Hollis Farm Farmhouse Bedroom"
/area/sector_alpha/indoors/farm/a/bedroom_2
	name = "Hollis Farm Farmhouse Back Bedroom"
/area/sector_alpha/indoors/farm/a/greenhouse
	name = "Hollis Farm Greenhouse"
/area/sector_alpha/indoors/farm/a/kitchen
	name = "Hollis Farm Farmhouse Kitchen"
/area/sector_alpha/indoors/farm/a/living
	name = "Hollis Farm Farmhouse Living Room"
/area/sector_alpha/indoors/farm/a/shed
	name = "Hollis Farm Tool Shed"
/area/sector_alpha/indoors/farm/a/silo
	name = "Hollis Farm Grain Silo"
/area/sector_alpha/indoors/farm/b/barn
	name = "Ridge Farm Barn"
/area/sector_alpha/indoors/farm/b/bathroom
	name = "Ridge Farm Farmhouse Bathroom"
/area/sector_alpha/indoors/farm/b/bedroom
	name = "Ridge Farm Farmhouse Bedroom"
/area/sector_alpha/indoors/farm/b/bedroom_2
	name = "Ridge Farm Farmhouse Back Bedroom"
/area/sector_alpha/indoors/farm/b/greenhouse
	name = "Ridge Farm Greenhouse"
/area/sector_alpha/indoors/farm/b/kitchen
	name = "Ridge Farm Farmhouse Kitchen"
/area/sector_alpha/indoors/farm/b/living
	name = "Ridge Farm Farmhouse Living Room"
/area/sector_alpha/indoors/farm/b/shed
	name = "Ridge Farm Tool Shed"
/area/sector_alpha/indoors/farm/b/silo
	name = "Ridge Farm Grain Silo"
/area/sector_alpha/indoors/filtration/control
	name = "Filtration Control"
/area/sector_alpha/indoors/filtration/pumps
	name = "Filtration Pump Hall"
/area/sector_alpha/indoors/industrial/control
	name = "Plant Control Room"
/area/sector_alpha/indoors/industrial/dock
	name = "Plant Loading Dock"
/area/sector_alpha/indoors/industrial/foreman
	name = "Foreman's Office"
/area/sector_alpha/indoors/industrial/gatehouse
	name = "Industrial Gatehouses"
/area/sector_alpha/indoors/industrial/lockers
	name = "Plant Locker Room"
/area/sector_alpha/indoors/industrial/mine_office
	name = "Mine Office"
/area/sector_alpha/indoors/industrial/processing
	name = "Ore Processing Plant"
/area/sector_alpha/indoors/industrial/switchgear
	name = "Plant Switchgear"
/area/sector_alpha/indoors/industrial/warehouse_a
	name = "Warehouse A"
/area/sector_alpha/indoors/industrial/warehouse_a_office
	name = "Warehouse A Office"
/area/sector_alpha/indoors/industrial/warehouse_b
	name = "Warehouse B"
/area/sector_alpha/indoors/industrial/warehouse_b_office
	name = "Warehouse B Office"
/area/sector_alpha/indoors/industrial_quarters/cafeteria
	name = "Workers' Block Cafeteria"
/area/sector_alpha/indoors/industrial_quarters/clinic
	name = "Workers' Block Clinic"
/area/sector_alpha/indoors/industrial_quarters/dorms
	name = "Workers' Block Dormitory"
/area/sector_alpha/indoors/industrial_quarters/dorms_2
	name = "Workers' Block Dormitory 2"
/area/sector_alpha/indoors/industrial_quarters/hall
	name = "Workers' Block Main Hall"
/area/sector_alpha/indoors/lodge/bunks
	name = "Lodge Bunkroom"
/area/sector_alpha/indoors/lodge/main
	name = "Hunting Lodge"
/area/sector_alpha/indoors/lodge/outhouse
	name = "Lodge Outhouse"
/area/sector_alpha/indoors/lodge/store
	name = "Lodge Store"
/area/sector_alpha/indoors/outpost/bastion_1
	name = "Border Bastion 1"
/area/sector_alpha/indoors/outpost/bastion_2
	name = "Border Bastion 2"
/area/sector_alpha/indoors/outpost/bastion_3
	name = "Border Bastion 3"
/area/sector_alpha/indoors/outpost/bastion_4
	name = "Border Bastion 4"
/area/sector_alpha/indoors/outpost/bastion_5
	name = "Border Bastion 5"
/area/sector_alpha/indoors/outpost/booth
	name = "Crossing Booths"
/area/sector_alpha/indoors/outpost/cells
	name = "Border Holding Cells"
/area/sector_alpha/indoors/outpost/customs
	name = "Customs Hall"
/area/sector_alpha/indoors/outpost/customs_office
	name = "Customs Office"
/area/sector_alpha/indoors/outpost/gate_tower_e
	name = "Border Gate East Tower"
/area/sector_alpha/indoors/outpost/gate_tower_w
	name = "Border Gate West Tower"
/area/sector_alpha/indoors/outpost/tower_ne
	name = "Border Base NE Tower"
/area/sector_alpha/indoors/outpost/tower_nw
	name = "Border Base NW Tower"
/area/sector_alpha/indoors/outpost_hq/barracks
	name = "Border HQ Barracks"
/area/sector_alpha/indoors/outpost_hq/barracks_2
	name = "Border HQ Barracks 2"
/area/sector_alpha/indoors/outpost_hq/clinic
	name = "Border HQ Clinic"
/area/sector_alpha/indoors/outpost_hq/command
	name = "Border HQ Command Office"
/area/sector_alpha/indoors/outpost_hq/hall
	name = "Border HQ Main Hall"
/area/sector_alpha/indoors/relay
	name = "Relay Equipment Hut"
/area/sector_alpha/indoors/ruins/contested/barracks
	name = "Comms Town Barracks"
/area/sector_alpha/indoors/ruins/contested/bathroom
	name = "Comms Town Washroom"
/area/sector_alpha/indoors/ruins/contested/cafeteria
	name = "Comms Town Cafeteria"
/area/sector_alpha/indoors/ruins/contested/clinic
	name = "Comms Town Clinic"
/area/sector_alpha/indoors/ruins/contested/comms
	name = "Comms Town Comms Core"
/area/sector_alpha/indoors/ruins/contested/generator
	name = "Comms Town Generator Room"
/area/sector_alpha/indoors/ruins/contested/hall
	name = "Comms Town Main Hall"
/area/sector_alpha/indoors/ruins/contested/kitchen
	name = "Comms Town Kitchen"
/area/sector_alpha/indoors/ruins/contested/lab
	name = "Comms Town Laboratory"
/area/sector_alpha/indoors/ruins/contested/lab_2
	name = "Comms Town Laboratory 2"
/area/sector_alpha/indoors/ruins/contested/marshal
	name = "Comms Town Marshal's Office"
/area/sector_alpha/indoors/ruins/contested/office
	name = "Comms Town Offices"
/area/sector_alpha/indoors/ruins/contested/office_2
	name = "Comms Town Offices 2"
/area/sector_alpha/indoors/ruins/contested/office_3
	name = "Comms Town Offices 3"
/area/sector_alpha/indoors/ruins/contested/server
	name = "Comms Town Server Room"
/area/sector_alpha/indoors/ruins/contested/storage
	name = "Comms Town Storage"
/area/sector_alpha/indoors/ruins/contested/storage_2
	name = "Comms Town Storage 2"
/area/sector_alpha/indoors/ruins/contested/storage_3
	name = "Comms Town Storage 3"
/area/sector_alpha/indoors/ruins/contested/storage_4
	name = "Comms Town Storage 4"
/area/sector_alpha/indoors/ruins/contested/workshop
	name = "Comms Town Workshop"
/area/sector_alpha/indoors/ruins/kessler/bar
	name = "Kessler Saloon"
/area/sector_alpha/indoors/ruins/kessler/bathroom
	name = "Kessler Washroom"
/area/sector_alpha/indoors/ruins/kessler/chapel
	name = "Kessler Chapel"
/area/sector_alpha/indoors/ruins/kessler/clinic
	name = "Kessler Clinic"
/area/sector_alpha/indoors/ruins/kessler/command
	name = "Kessler Town Hall"
/area/sector_alpha/indoors/ruins/kessler/depot
	name = "Kessler Depot"
/area/sector_alpha/indoors/ruins/kessler/dispatch
	name = "Kessler Dispatch Office"
/area/sector_alpha/indoors/ruins/kessler/dorms
	name = "Kessler Lodgings"
/area/sector_alpha/indoors/ruins/kessler/dorms_2
	name = "Kessler Lodgings 2"
/area/sector_alpha/indoors/ruins/kessler/dorms_3
	name = "Kessler Lodgings 3"
/area/sector_alpha/indoors/ruins/kessler/equipment
	name = "Kessler Equipment Shed"
/area/sector_alpha/indoors/ruins/kessler/home_1
	name = "Kessler Home 1"
/area/sector_alpha/indoors/ruins/kessler/home_2
	name = "Kessler Home 2"
/area/sector_alpha/indoors/ruins/kessler/home_3
	name = "Kessler Home 3"
/area/sector_alpha/indoors/ruins/kessler/kitchen
	name = "Kessler Canteen Kitchen"
/area/sector_alpha/indoors/ruins/kessler/lab
	name = "Kessler Assay Office"
/area/sector_alpha/indoors/ruins/kessler/laundry
	name = "Kessler Laundry"
/area/sector_alpha/indoors/ruins/kessler/lockers
	name = "Kessler Miners' Lockers"
/area/sector_alpha/indoors/ruins/kessler/marshal
	name = "Kessler Marshal's Office"
/area/sector_alpha/indoors/ruins/kessler/mine_office
	name = "Kessler Mine Office"
/area/sector_alpha/indoors/ruins/kessler/minehead
	name = "Kessler Minehead"
/area/sector_alpha/indoors/ruins/kessler/radio
	name = "Kessler Radio Room"
/area/sector_alpha/indoors/ruins/kessler/server
	name = "Kessler Records Room"
/area/sector_alpha/indoors/ruins/kessler/storage
	name = "Kessler Store Room"
/area/sector_alpha/indoors/ruins/kessler/storage_2
	name = "Kessler Store Room 2"
/area/sector_alpha/indoors/ruins/kessler/store
	name = "Kessler General Store"
/area/sector_alpha/indoors/ruins/kessler/survey_camp
	name = "Kessler Survey Camp"
/area/sector_alpha/indoors/ruins/kessler/workshop
	name = "Kessler Fabrication Shop"
/area/sector_alpha/indoors/ruins/oldtown/bar
	name = "Old Town Bar"
/area/sector_alpha/indoors/ruins/oldtown/bathroom
	name = "Old Town Washroom"
/area/sector_alpha/indoors/ruins/oldtown/chapel
	name = "Old Town Chapel"
/area/sector_alpha/indoors/ruins/oldtown/clinic
	name = "Old Town Clinic"
/area/sector_alpha/indoors/ruins/oldtown/dorms
	name = "Old Town Dormitory"
/area/sector_alpha/indoors/ruins/oldtown/dorms_2
	name = "Old Town Dormitory 2"
/area/sector_alpha/indoors/ruins/oldtown/generator
	name = "Old Town Generator Room"
/area/sector_alpha/indoors/ruins/oldtown/hall
	name = "Old Town Main Hall"
/area/sector_alpha/indoors/ruins/oldtown/kitchen
	name = "Old Town Kitchen"
/area/sector_alpha/indoors/ruins/oldtown/laundry
	name = "Old Town Laundry"
/area/sector_alpha/indoors/ruins/oldtown/marshal
	name = "Old Town Marshal's Office"
/area/sector_alpha/indoors/ruins/oldtown/office
	name = "Old Town Offices"
/area/sector_alpha/indoors/ruins/oldtown/storage
	name = "Old Town Storage"
/area/sector_alpha/indoors/ruins/oldtown/storage_2
	name = "Old Town Storage 2"
/area/sector_alpha/indoors/ruins/oldtown/storage_3
	name = "Old Town Storage 3"
/area/sector_alpha/indoors/ruins/oldtown/store
	name = "Old Town General Store"
/area/sector_alpha/indoors/ruins/oldtown/workshop
	name = "Old Town Workshop"
/area/sector_alpha/indoors/ruins/oldtown_outbuildings
	name = "Old Town Outbuildings"
/area/sector_alpha/indoors/ruins/pumphouse
	name = "North Pump House"
/area/sector_alpha/indoors/ruins/survey/bunks
	name = "Survey Bunk Module"
/area/sector_alpha/indoors/ruins/survey/lab
	name = "Survey Lab Module"
/area/sector_alpha/indoors/ruins/survey/store
	name = "Survey Store"
/area/sector_alpha/industrial_yard/containers
	name = "Container Yard"
/area/sector_alpha/industrial_yard/fuel
	name = "Fuel Farm"
/area/sector_alpha/industrial_yard/rail
	name = "Rail Yard"
/area/sector_alpha/industrial_yard/transformer
	name = "Transformer Yard"
/area/sector_alpha/outpost_yard/lz
	name = "Recon Landing Field"
/area/sector_alpha/poi/cemetery
	name = "Colony Cemetery"
/area/sector_alpha/poi/checkpoint
	name = "Road Checkpoint"
/area/sector_alpha/poi/crash_site
	name = "Crash Site"
/area/sector_alpha/poi/diner
	name = "Waypoint Diner Forecourt"
/area/sector_alpha/poi/filtration
	name = "Filtration Works"
/area/sector_alpha/poi/lodge
	name = "Hunting Lodge Clearing"
/area/sector_alpha/poi/pumps
	name = "North Pump Station"
/area/sector_alpha/poi/relay
	name = "Radio Relay"
/area/sector_alpha/poi/survey
	name = "Survey Outpost"
