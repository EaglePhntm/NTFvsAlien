/// The highest maximum humanity any character can reach, with no cybernetics installed.
#define HUMANITY_CAP 80

/// Below this, subtle symptoms begin.
#define HUMANITY_THRESHOLD_FRAYED 29
/// Below this, the character is told to act unempathic.
#define HUMANITY_THRESHOLD_COLD 10
/// At or below this, the character becomes a Cyberpsycho.
#define HUMANITY_THRESHOLD_PSYCHO 0

/// Humanity bands, healthiest first.
#define HUMANITY_STATE_STABLE 1
#define HUMANITY_STATE_FRAYED 2
#define HUMANITY_STATE_COLD 3
#define HUMANITY_STATE_PSYCHO 4

/// Humanity restored per slowprocess fire once the character counts as idle.
#define HUMANITY_IDLE_REGEN 0.1
/// How long without losing humanity before idle regeneration starts.
#define HUMANITY_IDLE_DELAY (90 SECONDS)

/// Movespeed modifier identifier carried by a Cyberpsycho.
#define HUMANITY_PSYCHO_SPEED_ID "cyberpsycho_speed"
/// How much faster a Cyberpsycho moves. Negative is faster.
#define HUMANITY_PSYCHO_SPEED_MOD -0.15

/// Humanity restored per tick while nutrition is rising, from eating or drinking.
#define HUMANITY_REGEN_FED 0.25
/// Humanity restored per tick while asleep.
#define HUMANITY_REGEN_SLEEP 0.4

/// Humanity lost when a limb comes off.
#define HUMANITY_LOSS_LIMB 6
/// Humanity lost on dying.
#define HUMANITY_LOSS_OWN_DEATH 12
/// Humanity lost from watching someone on your side die.
#define HUMANITY_LOSS_ALLY_DEATH 4
/// How close a death has to be to be witnessed.
#define HUMANITY_ALLY_DEATH_RANGE 7

/// Humanity lost from seeing someone blown apart.
#define HUMANITY_LOSS_SEE_GIB 6
/// Humanity lost from seeing a larva burst out of someone.
#define HUMANITY_LOSS_SEE_BURST 6
/// Humanity lost from seeing someone lose a limb.
#define HUMANITY_LOSS_SEE_LIMB 4
/// How close one of those has to be to be witnessed.
#define HUMANITY_HORROR_RANGE 7
/// After one of those, how long until another can cost anything.
#define HUMANITY_HORROR_COOLDOWN (30 SECONDS)
/// Dying of a horror this soon after it isn't charged as an ally's death too. Bursts take a moment to kill.
#define HUMANITY_HORROR_DEATH_GRACE (10 SECONDS)

/// Humanity lost from standing near fresh blood.
#define HUMANITY_LOSS_BLOOD 0.5
/// How close the blood has to be.
#define HUMANITY_BLOOD_RANGE 2
/// How often fresh blood can cost anything.
#define HUMANITY_BLOOD_COOLDOWN (60 SECONDS)
/// How long blood stays fresh enough to bother anyone.
#define HUMANITY_BLOOD_FRESH_TIME (2 MINUTES)
/// How long until someone is told again that the blood is getting to them.
#define HUMANITY_BLOOD_MESSAGE_COOLDOWN (5 MINUTES)

/// Chance per tick of a visible symptom while frayed.
#define HUMANITY_SYMPTOM_CHANCE_FRAYED 8
/// Chance per tick of a visible symptom once cold or worse.
#define HUMANITY_SYMPTOM_CHANCE_COLD 15

/// Where humanity carries over between rounds.
#define HUMANITY_RECORD_FILE "data/humanity.json"
/// How often a changed record is written back out.
#define HUMANITY_SAVE_INTERVAL (60 SECONDS)
/// Dice rolled for the humanity everyone gains on joining a round, and for chem therapy.
#define HUMANITY_THERAPY_DICE 4
#define HUMANITY_THERAPY_SIDES 6

/// What one course of chemical therapy takes out of the medical department.
#define HUMANITY_THERAPY_COST 500
/// How long a patient is under for.
#define HUMANITY_THERAPY_DURATION (60 SECONDS)
/// In-game days between courses for the same patient.
#define HUMANITY_THERAPY_COOLDOWN_DAYS 7
