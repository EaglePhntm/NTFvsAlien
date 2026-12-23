// Restore adult artillery ammunition compatibility removed from the base machinery.

/obj/machinery/deployable/mortar
	allowed_shells = list(
		/obj/item/mortal_shell/he,
		/obj/item/mortal_shell/incendiary,
		/obj/item/mortal_shell/smoke,
		/obj/item/mortal_shell/flare,
		/obj/item/mortal_shell/plasmaloss,
		/obj/item/mortal_shell/smoke/satrapine,
		/obj/item/mortal_shell/smoke/aphrotox,
		/obj/item/mortal_shell/smoke/neuro,
		/obj/item/mortal_shell/smoke/sleep,
		/obj/item/mortal_shell/razorburn,
		/obj/item/mortal_shell/metalfoam,
	)

/obj/machinery/deployable/mortar/howitzer
	allowed_shells = list(
		/obj/item/mortal_shell/howitzer,
		/obj/item/mortal_shell/howitzer/white_phos,
		/obj/item/mortal_shell/howitzer/he,
		/obj/item/mortal_shell/howitzer/incendiary,
		/obj/item/mortal_shell/howitzer/plasmaloss,
		/obj/item/mortal_shell/flare,
		/obj/item/mortal_shell/smoke,
		/obj/item/mortal_shell/smoke/satrapine,
		/obj/item/mortal_shell/smoke/aphrotox,
		/obj/item/mortal_shell/smoke/neuro,
		/obj/item/mortal_shell/smoke/sleep,
		/obj/item/mortal_shell/razorburn,
		/obj/item/mortal_shell/metalfoam,
	)

/obj/machinery/deployable/mortar/mlrs
	allowed_shells = list(
		/obj/item/mortal_shell/rocket/mlrs,
		/obj/item/mortal_shell/rocket/mlrs/gas,
		/obj/item/mortal_shell/rocket/mlrs/incendiary,
		/obj/item/mortal_shell/rocket/mlrs/cloak,
		/obj/item/mortal_shell/rocket/mlrs/aphro,
		/obj/item/mortal_shell/rocket/mlrs/neuro,
		/obj/item/mortal_shell/rocket/mlrs/sleep,
		/obj/item/mortal_shell/rocket/mlrs/minelayer,
	)

/obj/structure/closet/crate/mortar_ammo/full/PopulateContents()
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/incendiary(src)
	new /obj/item/mortal_shell/incendiary(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/smoke(src)
	new /obj/item/mortal_shell/smoke(src)
	new /obj/item/mortal_shell/smoke/sleep(src)
	new /obj/item/mortal_shell/smoke/sleep(src)
	new /obj/item/mortal_shell/smoke/satrapine(src)
	new /obj/item/mortal_shell/smoke/satrapine(src)
	new /obj/item/mortal_shell/smoke/aphrotox(src)
	new /obj/item/mortal_shell/smoke/aphrotox(src)
	new /obj/item/mortal_shell/smoke/neuro(src)
	new /obj/item/mortal_shell/smoke/neuro(src)
	new /obj/item/mortal_shell/plasmaloss(src)
	new /obj/item/mortal_shell/plasmaloss(src)
	new /obj/item/mortal_shell/razorburn(src)
	new /obj/item/mortal_shell/razorburn(src)
	new /obj/item/mortal_shell/metalfoam(src)
	new /obj/item/mortal_shell/metalfoam(src)

/obj/structure/closet/crate/mortar_ammo/mortar_kit/PopulateContents()
	new /obj/item/storage/holster/backholster/mortar/full(src)
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/he(src)
	new /obj/item/mortal_shell/incendiary(src)
	new /obj/item/mortal_shell/incendiary(src)
	new /obj/item/mortal_shell/incendiary(src)
	new /obj/item/mortal_shell/incendiary(src)
	new /obj/item/mortal_shell/plasmaloss(src)
	new /obj/item/mortal_shell/plasmaloss(src)
	new /obj/item/mortal_shell/plasmaloss(src)
	new /obj/item/mortal_shell/plasmaloss(src)
	new /obj/item/mortal_shell/plasmaloss(src)
	new /obj/item/mortal_shell/smoke(src)
	new /obj/item/mortal_shell/smoke(src)
	new /obj/item/mortal_shell/smoke(src)
	new /obj/item/mortal_shell/smoke(src)
	new /obj/item/mortal_shell/smoke(src)
	new /obj/item/mortal_shell/smoke/sleep(src)
	new /obj/item/mortal_shell/smoke/sleep(src)
	new /obj/item/mortal_shell/smoke/sleep(src)
	new /obj/item/mortal_shell/smoke/sleep(src)
	new /obj/item/mortal_shell/smoke/sleep(src)
	new /obj/item/mortal_shell/smoke/satrapine(src)
	new /obj/item/mortal_shell/smoke/satrapine(src)
	new /obj/item/mortal_shell/smoke/aphrotox(src)
	new /obj/item/mortal_shell/smoke/aphrotox(src)
	new /obj/item/mortal_shell/smoke/aphrotox(src)
	new /obj/item/mortal_shell/smoke/aphrotox(src)
	new /obj/item/mortal_shell/smoke/aphrotox(src)
	new /obj/item/mortal_shell/smoke/neuro(src)
	new /obj/item/mortal_shell/smoke/neuro(src)
	new /obj/item/mortal_shell/smoke/neuro(src)
	new /obj/item/mortal_shell/smoke/neuro(src)
	new /obj/item/mortal_shell/smoke/neuro(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/flare(src)
	new /obj/item/mortal_shell/razorburn(src)
	new /obj/item/mortal_shell/razorburn(src)
	new /obj/item/mortal_shell/metalfoam(src)
	new /obj/item/mortal_shell/metalfoam(src)
	new /obj/item/encryptionkey/engi(src)
	new /obj/item/encryptionkey/engi(src)
	new /obj/item/binoculars/tactical/range(src)
	new /obj/item/encryptionkey/cas(src)
	new /obj/item/encryptionkey/cas(src)
	new /obj/item/encryptionkey/cas(src)
	new /obj/item/hud_tablet/artillery(src)
