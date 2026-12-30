// Adult content defines. Kept out of the non-adult base.
#define COCK_STORAGE_SHEATH "sheath"
#define COCK_STORAGE_SLIT "slit"
#define COCK_STATE_STORED "stored"
#define COCK_STATE_FLACCID "flaccid"
#define COCK_STATE_PARTIAL "partial"
#define COCK_STATE_ERECT "erect"

#define COLOR_TOXIN_APHROTOXIN "#fa06e6"
#define BOILER_GLOB_APHRO "aphro_glob"
#define BOILER_GLOB_APHRO_LANCE "aphro_glob_lance"
#define BOILER_GLOB_APHRO_FAST "aphro_glob_fast"
#define VREF_MUTABLE_APHROGLOB_COUNTER "VREF_ARPHOGLOB_COUNTER"
#define TRAP_SMOKE_APHRO "aphrotoxin gas"
#define SMOKE_XENO_APHROTOXIN (1<<1)
#define DEFILER_NEUROTOXIN "Neurotoxin"
#define DEFILER_HEMODILE "Hemodile"
#define DEFILER_TRANSVITOX "Transvitox"
#define DEFILER_OZELOMELYN "Ozelomelyn"
#define DEFILER_APHROTOXIN "Aphrotoxin"
#define PANTHER_HEMODILE "Hemodile"
#define PANTHER_TRANSVITOX "Transvitox"
#define PANTHER_OZELOMELYN "Ozelomelyn"
#define PANTHER_SANGUINAL "Sanguinal"
#define PANTHER_APHROTOXIN "Aphrotoxin"
#define APHROTOXIN_HUGGER "aphrotoxin hugger"

#define COMSIG_XENOABILITY_IMPREGNATE "xenoability_impregnate"
#define TRAIT_LATCHING_HUGGERS_ONLY "latching_huggers_only"

#define SKILL_SEX "sex"
#define SKILL_SEX_DEFAULT 0
#define SKILL_SEX_TRAINED 1
#define SKILL_SEX_EXPERT 2
#define SKILL_SEX_MASTER 3

#define MAX_LARVA_PREGNANCIES_DEFAULT 3
GLOBAL_VAR_INIT(max_larva_count_per_mob, MAX_LARVA_PREGNANCIES_DEFAULT)
#define span_love(str) ("<span class='love'>" + str + "</span>")
#define span_lovebold(str) ("<span class='lovebold'>" + str + "</span>")
#define span_loveextreme(str) ("<span class='love_extreme'>" + str + "</span>")
#define GENITAL_LAYER 34

#define RES_HUMANCUM "humancum"
#define RES_XENOCUM "xenocum"

// Adult voice sound banks. These are direct file lists so the base get_sfx()
// does not need to know about any adult voice IDs.
#define NTF_NSFW_CHOKE_SOUNDS list('modular_ntf_nsfw/sound/vo/female/gen/choke (1).ogg','modular_ntf_nsfw/sound/vo/female/gen/choke (2).ogg','modular_ntf_nsfw/sound/vo/female/gen/choke (3).ogg')
#define NTF_NSFW_GROAN_SOUNDS list('modular_ntf_nsfw/sound/vo/female/gen/groan (1).ogg','modular_ntf_nsfw/sound/vo/female/gen/groan (2).ogg','modular_ntf_nsfw/sound/vo/female/gen/groan (3).ogg','modular_ntf_nsfw/sound/vo/female/gen/groan (4).ogg','modular_ntf_nsfw/sound/vo/female/gen/groan (5).ogg')
#define NTF_NSFW_SEXYMOANLIGHT_SOUNDS list('modular_ntf_nsfw/sound/vo/female/gen/se/sexlight (1).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sexlight (2).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sexlight (3).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sexlight (4).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sexlight (5).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sexlight (6).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sexlight (7).ogg')
#define NTF_NSFW_SEXYMOANHVY_SOUNDS list('modular_ntf_nsfw/sound/vo/female/gen/se/sex (1).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sex (2).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sex (3).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sex (4).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sex (5).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sex (6).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sex (7).ogg','modular_ntf_nsfw/sound/vo/female/gen/se/sex (8).ogg')
#define NTF_NSFW_MALE_PREBURST_SOUNDS list('modular_ntf_nsfw/sound/voice/human/male/preburst1.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst2.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst3.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst4.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst5.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst6.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst7.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst8.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst9.ogg','modular_ntf_nsfw/sound/voice/human/male/preburst10.ogg')
#define NTF_NSFW_FEMALE_PREBURST_SOUNDS list('modular_ntf_nsfw/sound/voice/human/female/preburst1.ogg','modular_ntf_nsfw/sound/voice/human/female/preburst2.ogg','modular_ntf_nsfw/sound/voice/human/female/preburst3.ogg')

#define IMPREGNATION_TIME 10 SECONDS

// Adult-only job constants moved out of the base job defines.
#define JOB_DISPLAY_ORDER_SQUAD_SLUT 28
#define SQUAD_SLUT "Squad Slut"
#define SOM_SQUAD_SLUT "SOM Squad Slut"

#define TRAIT_SEXCON_EXEMPT "trait_sexcon_exempt"
