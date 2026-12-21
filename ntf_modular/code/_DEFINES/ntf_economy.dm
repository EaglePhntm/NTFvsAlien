// NTF modular faction/department economy.
// Each faction has isolated command/department funds; no cross-faction sharing.

#define COMMAND_FUND_KEY "Command Fund"
#define REQUISITIONS_FUND_KEY "Requisitions"

#define COMMAND_STARTING_FUNDS 25000
#define DEPARTMENT_STARTING_FUNDS 8000
#define DEFAULT_WAGE 450
#define WAGE_PAY_INTERVAL 30 MINUTES

// Extra ATM screens. Core ATM screens use 0-3.
#define FUND_TRANSFER 4
#define FUND_WITHDRAW 5

GLOBAL_LIST_EMPTY(command_funds)		// faction -> command funds money account
GLOBAL_LIST_EMPTY(department_funds)		// faction -> list(department -> money account)
GLOBAL_LIST_EMPTY(job_wages)			// job type -> wage override (0 revokes)
GLOBAL_VAR_INIT(wages_enabled, TRUE)
GLOBAL_LIST_EMPTY(faction_wages_enabled)	// faction -> optional payroll override
GLOBAL_LIST_EMPTY(wage_faction_text_overrides)	// display-only text token -> replacement; empty by default
GLOBAL_LIST_EMPTY(ntf_account_ownership)	// account number (text) -> faction
GLOBAL_LIST_EMPTY(ntf_account_labels)		// account number (text) -> display label

// Jobs that receive a department fund bank card. Extend this list for new heads.
GLOBAL_LIST_INIT(ntf_department_head_roles, list(
	/datum/job/terragov/medical/professor = "Medical",
	/datum/job/som/medical/professor = "Medical",
	/datum/job/terragov/medical/researcher = "Research",
	/datum/job/terragov/requisitions/officer = "Requisitions",
	/datum/job/som/requisitions/officer = "Requisitions",
	/datum/job/terragov/command/staffofficer = "Service",
	/datum/job/som/command/staffofficer = "Service",
	/datum/job/icc/department_head = "Service",
	/datum/job/clf/messiah = "Service",
	/datum/job/som/command/chiefmp = "Security",
	/datum/job/terragov/engineering/chief = "Requisitions",
	/datum/job/som/engineering/chief = "Requisitions",
))

// Canonical departments per faction. No shared funds between factions.
GLOBAL_LIST_INIT(department_names, list(
	"Medical",
	"Research",
	"Requisitions",
	"Service",
	"Security",
	"Auxiliary",
))

// Access groups allowed to withdraw from a department fund.
// IDs must have matching department access and may only withdraw from their own faction fund.
GLOBAL_LIST_INIT(department_access, list(
	"Medical" = list(ACCESS_MARINE_MEDBAY, ACCESS_MARINE_CMO, ACCESS_MARINE_CHEMISTRY, ACCESS_SOM_MEDICAL, ACCESS_CIVILIAN_MEDICAL),
	"Research" = list(ACCESS_MARINE_RESEARCH, ACCESS_MARINE_CMO, ACCESS_SOM_MEDICAL, ACCESS_CIVILIAN_RESEARCH),
	"Requisitions" = list(ACCESS_MARINE_CARGO, ACCESS_MARINE_RO, ACCESS_MARINE_LOGISTICS, ACCESS_SOM_REQUESITIONS, ACCESS_CLF_CARGO, ACCESS_ICC_CARGO, ACCESS_VSD_CARGO),
	"Service" = list(ACCESS_MARINE_LOGISTICS, ACCESS_MARINE_CARGO, ACCESS_MARINE_RO, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_LOGISTICS, ACCESS_SOM_DEFAULT),
	"Security" = list(ACCESS_MARINE_BRIG, ACCESS_MARINE_ARMORY, ACCESS_MARINE_WO, ACCESS_SOM_SECURITY, ACCESS_ICC_SECURITY, ACCESS_CIVILIAN_SECURITY),
	"Auxiliary" = list(ACCESS_MARINE_PILOT, ACCESS_MARINE_DROPSHIP, ACCESS_MARINE_TADPOLE, ACCESS_MARINE_MECH, ACCESS_MARINE_ARMORED, ACCESS_SOM_TADPOLE, ACCESS_SOM_MECHBAY, ACCESS_CLF_TADPOLE, ACCESS_ICC_TADPOLE, ACCESS_VSD_TADPOLE),
))

// For command-core allocations / command oversight.
GLOBAL_LIST_INIT(command_access, list(
	ACCESS_MARINE_BRIDGE,
	ACCESS_MARINE_CAPTAIN,
	ACCESS_MARINE_COMMANDER,
	ACCESS_SOM_COMMAND,
	ACCESS_SOM_ADMIRAL,
	ACCESS_NT_CORPORATE,
))
