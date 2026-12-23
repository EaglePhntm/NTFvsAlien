// Restore the original adult descriptions to the base security bedroll types.
// The quik-clap subtypes below are used by the bednade and security vendor.
/obj/structure/bed/bedroll/sec
	desc = "Corpsec Standard issue bedroll for when you need to deliver surprise buttsex to criminals."

/obj/item/roller/bedroll/sec
	desc = "Corpsec Standard issue bedroll to deliver express hole-gaping punishments with comfort of a bed for the slut/stud-curity."

/obj/structure/bed/bedroll/sec/quik_clap
	name = "deployed quik-clap bedroll"
	desc = "Corpsec Standard issue bedroll for when you need to deliver surprise buttsex to criminals."
	foldabletype = /obj/item/roller/bedroll/sec/quik_clap

/obj/item/roller/bedroll/sec/quik_clap
	name = "folded quik-clap bedroll"
	desc = "Corpsec Standard issue bedroll to deliver express hole-gaping punishments with comfort of a bed for the slut/stud-curity."
	rollertype = /obj/structure/bed/bedroll/sec/quik_clap