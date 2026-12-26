#ifndef NUMINA_DISABLED
/// Include mortal Paths, character preferences and admin controls in this build.
#define NUMINA_ENABLED

/// Saved class ID for True Faith.
#define NUMINA_FAITH "numina_faith"
/// Saved class ID for Psychic Phenomena.
#define NUMINA_PSYCHIC "numina_psychic"
/// Saved class ID for Hedge Magic.
#define NUMINA_HEDGE "numina_hedge"
/// Highest rank a character can learn in one Path.
#define NUMINA_MAX_RANK 5
/// Pool ID for the dots shared by Psychic Phenomena and Hedge Magic.
#define NUMINA_POOL_COMMON "common"
/// Pool ID for True Faith dots.
#define NUMINA_POOL_FAITH "faith"
/// Dots in the shared pool until an admin sets another number.
#define NUMINA_DEFAULT_DOTS 5
/// Dots in the True Faith pool until an admin sets another number.
#define NUMINA_DEFAULT_FAITH_DOTS 1
/// Time between attempts to restore one point of Willpower.
#define NUMINA_RECOVERY_INTERVAL (1 HOURS)
/// Account permission for Psychic Phenomena.
#define WHITELIST_NUMINA_PSYCHIC "numina_psychic"
/// Account permission for Hedge Magic.
#define WHITELIST_NUMINA_HEDGE "numina_hedge"
/// Account permission for True Faith.
#define WHITELIST_TRUE_FAITH "true_faith"

#endif
