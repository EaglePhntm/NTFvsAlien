// Stolen en masse from N3X15 of /vg/station with much gratitude.

// The idea is to have 4 bits for coming and 4 for going.
#define TRACKS_COMING_NORTH 1
#define TRACKS_COMING_SOUTH 2
#define TRACKS_COMING_EAST 4
#define TRACKS_COMING_WEST 8
#define TRACKS_GOING_NORTH 16
#define TRACKS_GOING_SOUTH 32
#define TRACKS_GOING_EAST 64
#define TRACKS_GOING_WEST 128

/datum/fluidtrack
	var/direction = 0
	var/basecolor = "#A10808"

/datum/fluidtrack/New(direction, basecolor)
	src.direction = direction
	src.basecolor = basecolor

// Footprints, tire trails...
/obj/effect/decal/cleanable/blood/tracks
	amount = 0
	random_icon_states = null
	var/dirs=0
	icon = 'icons/effects/fluidtracks.dmi'
	icon_state = ""
	var/coming_state="blood1"
	var/going_state="blood2"
	/// The latest track for each direction bit, as "[bit]" = track.
	var/list/datum/fluidtrack/stack = list()

	/**
	* Add tracks to an existing trail.
	*
	* @param DNA bloodDNA to add to collection.
	* @param comingdir Direction tracks come from, or 0.
	* @param goingdir Direction tracks are going to (or 0).
	* @param bloodcolor Color of the blood when wet.
	*/
/obj/effect/decal/cleanable/blood/tracks/proc/AddTracks(list/DNA, comingdir, goingdir, bloodcolor="#A10808")
	// Shift our goingdir 4 spaces to the left so it's in the GOING bitblock.
	var/added = comingdir | (goingdir << 4)
	for(var/bit in GLOB.bitflags)
		if(bit > TRACKS_GOING_WEST)
			break
		if(added & bit)
			stack["[bit]"] = new /datum/fluidtrack(bit, bloodcolor)
	dirs |= added
	update_icon()

/obj/effect/decal/cleanable/blood/tracks/update_icon_state()
	. = ..()
	// Unlike a splatter, these have to line up with where somebody walked.
	color = null
	pixel_x = 0
	pixel_y = 0
	transform = null

/obj/effect/decal/cleanable/blood/tracks/update_overlays()
	. = ..()
	for(var/key in stack)
		var/datum/fluidtrack/track = stack[key]
		var/is_going = track.direction >= TRACKS_GOING_NORTH
		var/image/print = image(icon, icon_state = is_going ? going_state : coming_state, dir = is_going ? track.direction >> 4 : track.direction)
		print.color = track.basecolor
		. += print

/obj/effect/decal/cleanable/blood/tracks/footprints
	name = "wet footprints"
	desc = "Whoops..."
	coming_state = "human1"
	going_state = "human2"
	amount = 0

/obj/effect/decal/cleanable/blood/tracks/wheels
	name = "wet tracks"
	coming_state = "wheels"
	going_state = ""
	desc = "They look like tracks left by wheels."
	gender = PLURAL
	random_icon_states = null
	amount = 0
