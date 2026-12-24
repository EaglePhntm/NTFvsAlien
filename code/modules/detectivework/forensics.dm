// Fingerprints, clothing fibres and blood that people leave on things by using them. Read with a forensic scanner.
// Separate from atom.fingerprints, which records ckeys for admins.

/// Makes everyone's fingerprints and DNA different each round.
GLOBAL_VAR_INIT(forensics_salt, rand(1, 1000000))

/atom
	/// Evidence left on this. Null until somebody leaves some.
	var/datum/forensics/forensics

/datum/forensics
	/// Fingerprints, by hash.
	var/list/prints
	/// Descriptions of clothing fibres.
	var/list/fibers
	/// Blood DNA hash => blood type.
	var/list/blood

/mob/living/carbon/human
	/// Set the first time it's needed. Use get_fingerprint().
	var/fingerprint_hash
	/// Set the first time it's needed. Use get_dna_hash().
	var/dna_hash

/// Their fingerprint, or null if their hands don't have any. Stays the same for a clone, and when they change name.
/mob/living/carbon/human/proc/get_fingerprint()
	if(isrobot(src))
		return null
	fingerprint_hash ||= md5("[real_name] fingerprint [GLOB.forensics_salt]")
	return fingerprint_hash

/// Their DNA as it shows up in blood, or null if they have none.
/mob/living/carbon/human/proc/get_dna_hash()
	if(isrobot(src) || (species.species_flags & NO_BLOOD))
		return null
	dna_hash ||= md5("[real_name] dna [GLOB.forensics_salt]")
	return dna_hash

/// Whether what they're wearing keeps their fingerprints off things.
/mob/living/carbon/human/proc/hides_fingerprints()
	var/obj/item/clothing/gloves/worn = gloves
	if(!worn)
		return FALSE
	return !istype(worn) || !worn.transfer_prints

/// The DNA in their blood, as list(hash = blood type).
/mob/living/proc/get_blood_dna()
	return null

/mob/living/carbon/human/get_blood_dna()
	var/hash = get_dna_hash()
	return hash ? list("[hash]" = blood_type || "unknown") : null

/mob/living/carbon/human/get_blood_data()
	. = ..()
	if(.)
		.["blood_DNA"] = get_dna_hash()

/// Adds blood DNA, as list(hash = blood type).
/atom/proc/add_blood_DNA(list/dna)
	if(!length(dna) || QDELETED(src))
		return
	forensics ||= new
	LAZYOR(forensics.blood, dna)
	for(var/hash in dna)
		forensics.blood[hash] = dna[hash]

/// Goes on the blood on the floor instead.
/turf/add_blood_DNA(list/dna)
	for(var/obj/effect/decal/cleanable/blood/stain in src)
		if(stain.type == /obj/effect/decal/cleanable/blood/splatter || istype(stain, /obj/effect/decal/cleanable/blood/drip))
			stain.add_blood_DNA(dna)

/atom/clean_blood()
	. = ..()
	if(forensics?.blood)
		forensics.blood = null
		return TRUE

/atom/wash()
	. = ..()
	if(forensics)
		forensics = null
		return TRUE

/atom/add_fingerprint(mob/M, type, special)
	. = ..()
	if(!ishuman(M))
		return
	switch(type)
		if("attack_tk", "attack_tk_grab")
			return
		if("bumpopen") // Vehicles do this for whoever is inside.
			if(!isturf(M.loc))
				return
		if("topic") // A button in a window, or a link in the chat.
			if(ismob(src) || !M.Adjacent(src))
				return
	// Collecting evidence shouldn't leave more of it.
	if(istype(special, /obj/item/evidencebag) || istype(special, /obj/item/detective_scanner))
		return
	leave_evidence(M)
	if(isitem(special))
		var/obj/item/tool = special
		tool.leave_evidence(M)

/obj/item/equipped(mob/user, slot)
	. = ..()
	if(ishandslot(slot) && ishuman(user))
		leave_evidence(user)

/// Leaves the fingerprints, fibres and blood of someone touching this.
/atom/proc/leave_evidence(mob/living/carbon/human/toucher)
	if(QDELETED(src) || src == toucher)
		return
	forensics ||= new
	forensics.add_fibers(toucher, isitem(src) ? 1.2 : 1)
	if(!ismob(src))
		smear_blood(toucher)
	var/print = toucher.get_fingerprint()
	if(!print)
		return
	if(!toucher.hides_fingerprints())
		LAZYOR(forensics.prints, print)
		return
	// Ends up on the inside of the gloves instead, so gloves that get thrown away still point to their owner.
	var/obj/item/worn = toucher.gloves
	worn.forensics ||= new
	LAZYOR(worn.forensics.prints, print)

/// Transfers blood from someone's hands or gloves.
/atom/proc/smear_blood(mob/living/carbon/human/toucher)
	var/obj/item/clothing/gloves/worn = toucher.gloves
	if(istype(worn))
		if(!worn.transfer_blood || !worn.forensics?.blood || worn == src)
			return
		worn.transfer_blood--
		if(!isturf(src))
			add_blood(worn.blood_color)
		add_blood_DNA(worn.forensics.blood)
	else if(toucher.bloody_hands && toucher.forensics?.blood)
		toucher.bloody_hands--
		if(!isturf(src))
			add_blood(toucher.blood_color)
		add_blood_DNA(toucher.forensics.blood)

/datum/forensics/proc/add_fibers(mob/living/carbon/human/toucher, multiplier)
	var/covered = NONE
	if(toucher.wear_suit)
		if(prob(10 * multiplier))
			LAZYOR(fibers, "Material from \a [toucher.wear_suit].")
		covered = toucher.wear_suit.armor_protection_flags
	// Wearing a suit means less of the uniform is exposed, even if it doesn't cover the chest.
	if(toucher.w_uniform && !(covered & CHEST) && prob((toucher.wear_suit ? 12 : 15) * multiplier))
		LAZYOR(fibers, "Fibers from \a [toucher.w_uniform].")
	if(toucher.gloves && !(covered & HANDS) && prob(20 * multiplier))
		LAZYOR(fibers, "Material from a pair of [toucher.gloves.name].")

/// Copies the evidence on this to something made out of it.
/atom/proc/transfer_evidence_to(atom/other)
	if(!forensics || QDELETED(other))
		return
	other.forensics ||= new
	if(forensics.prints)
		LAZYOR(other.forensics.prints, forensics.prints)
	if(forensics.fibers)
		LAZYOR(other.forensics.fibers, forensics.fibers)
	if(forensics.blood)
		other.add_blood_DNA(forensics.blood)

