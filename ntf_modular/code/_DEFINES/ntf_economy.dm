// NTF modular faction/department economy.
// Each faction has isolated command/department funds; no cross-faction sharing.

#define COMMAND_DEPARTMENT "Command"
#define REQUISITIONS_FUND_KEY "Requisitions"
#define OPERATIONAL_BUDGET_KEY "Operational Budget"

// Requisition prices are inflated by this multiplier; faction budgets scale with it.
#define REQUISITION_COST_MULTIPLIER 2
// Tax on personal-account requisition purchases, deposited into the faction Command department fund.
#define PERSONAL_PURCHASE_TAX 0.2

#define COMMAND_STARTING_FUNDS (25000 * REQUISITION_COST_MULTIPLIER)
#define DEPARTMENT_STARTING_FUNDS (8000 * REQUISITION_COST_MULTIPLIER)
#define OPERATIONAL_BUDGET_START (50000 * REQUISITION_COST_MULTIPLIER)
#define OPERATIONAL_BUDGET_CAP (200000 * REQUISITION_COST_MULTIPLIER)
#define OPERATIONAL_DEPARTMENT_PAYOUT (200 * REQUISITION_COST_MULTIPLIER)
#define OPERATIONAL_COMMAND_TRANSFER_DEFAULT (1000 * REQUISITION_COST_MULTIPLIER)
#define OPERATIONAL_PROFIT_SHARE 0.5
#define OPERATIONAL_RECLONE_WEIGHT 0.5
#define LOAN_DAY_INTERVAL 1 DAYS
#define LOAN_PRINCIPAL_PERCENT 0.05
#define LOAN_INTEREST_PERCENT 0.02
#define DEFAULT_WAGE 225
#define WAGE_PAY_INTERVAL 15 MINUTES

// Extra ATM screens. Core ATM screens use 0-3.
#define FUND_TRANSFER 4
#define FUND_WITHDRAW 5

GLOBAL_LIST_EMPTY(department_funds)		// faction -> list(department -> money account)
GLOBAL_LIST_EMPTY(job_wages)			// job type -> wage override (0 revokes)
GLOBAL_VAR_INIT(wages_enabled, TRUE)
GLOBAL_LIST_EMPTY(faction_wages_enabled)	// faction -> optional payroll override
GLOBAL_LIST_EMPTY(wage_faction_text_overrides)	// display-only text token -> replacement; empty by default
GLOBAL_LIST_EMPTY(faction_account_ownership)	// account number (text) -> faction
GLOBAL_LIST_EMPTY(faction_account_labels)		// account number (text) -> display label
GLOBAL_LIST_EMPTY(operational_budgets)			// faction -> operational budget money account
GLOBAL_LIST_EMPTY(operational_command_transfers)	// faction -> per-cycle transfer to Command department fund
GLOBAL_LIST_EMPTY(operational_cycle_ledgers)	// faction -> cycle gains/spends/payroll/reclones/last_delta
GLOBAL_LIST_EMPTY(faction_loans)			// unique id -> /datum/faction_loan
GLOBAL_VAR_INIT(next_loan_id, 1)
GLOBAL_VAR_INIT(last_loan_day, 0)

// Canonical liaison roles. A faction gets an operational budget only if it has one of these.
GLOBAL_LIST_INIT(operational_liaison_roles, list(
	"/datum/job/terragov/civilian/liaison",
	"/datum/job/terragov/civilian/liaison_archercorp",
	"/datum/job/terragov/civilian/liaison_novamed",
	"/datum/job/terragov/civilian/liaison_transco",
	"/datum/job/vsd_squad/liaison_kurogane",
	"/datum/job/som/civilian/liaison_som",
	// "/datum/job/icc/liaison_cm",
	// "/datum/job/clf/liaison_clf",
	// "/datum/job/survivor/liaison",
))

// Canonical departments per faction. No shared funds between factions.
GLOBAL_LIST_INIT(department_names, list(
	COMMAND_DEPARTMENT,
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
	"Command" = list(ACCESS_MARINE_BRIDGE, ACCESS_MARINE_CAPTAIN, ACCESS_MARINE_COMMANDER, ACCESS_SOM_COMMAND, ACCESS_SOM_ADMIRAL, ACCESS_NT_CORPORATE),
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
