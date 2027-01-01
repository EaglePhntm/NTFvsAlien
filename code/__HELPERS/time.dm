/proc/worldtime2text(time = world.time) // Shows current time starting at noon 12:00 (station time)
	return "[round(time / 36000) + 12]:[add_leading(num2text(time / 600 % 60), 2, "0")]"


/proc/time_stamp(format = "hh:mm:ss") // Shows current GMT time
	//The text only changes once per second, but a busy round asks for it hundreds of times in that second
	var/static/last_second
	var/static/list/stamps
	var/second = round(world.timeofday / 10)
	if(second != last_second)
		last_second = second
		stamps = list()
	. = stamps[format]
	if(!.)
		. = stamps[format] = time2text(world.timeofday, format)


/proc/duration2text(time = world.time) // Shows current time starting at 0:00
	return "[round(time / 36000)]:[add_leading(num2text(time / 600 % 60), 2, "0")]"


GLOBAL_VAR_INIT(midnight_rollovers, 0)
GLOBAL_VAR_INIT(rollovercheck_last_timeofday, 0)
/proc/update_midnight_rollover()
	if(world.timeofday < GLOB.rollovercheck_last_timeofday) //TIME IS GOING BACKWARDS!
		return GLOB.midnight_rollovers++
	return GLOB.midnight_rollovers


//Takes a value of time in deciseconds.
//Returns a text value of that number in hours, minutes, or seconds.
/proc/DisplayTimeText(time_value, round_seconds_to = 0.1)
	if(time_value < 0)
		time_value = -time_value
		. = "negative "
	else
		. = ""
	var/second = FLOOR(time_value * 0.1, round_seconds_to)
	if(!second)
		return "right now"
	if(second < 60)
		. += "[second] second[(second != 1)? "s":""]"
		return
	var/minute = FLOOR(second / 60, 1)
	second = FLOOR(MODULUS(second, 60), round_seconds_to)
	var/secondT
	if(second)
		secondT = " and [second] second[(second != 1)? "s":""]"
	if(minute < 60)
		. += "[minute] minute[(minute != 1)? "s":""][secondT]"
		return
	var/hour = FLOOR(minute / 60, 1)
	minute = MODULUS(minute, 60)
	var/minuteT
	if(minute)
		minuteT = " and [minute] minute[(minute != 1)? "s":""]"
	if(hour < 24)
		. += "[hour] hour[(hour != 1)? "s":""][minuteT][secondT]"
		return
	var/day = FLOOR(hour / 24, 1)
	hour = MODULUS(hour, 24)
	var/hourT
	if(hour)
		hourT = " and [hour] hour[(hour != 1)? "s":""]"
	. += "[day] day[(day != 1)? "s":""][hourT][minuteT][secondT]"
	return


/proc/gameTimestamp(format = "hh:mm:ss", wtime = world.time)
	return time2text(wtime, format)


/proc/stationTimestamp(format = "hh:mm:ss", wtime = world.time)
	return time2text(wtime + (12 * 36000), format, NO_TIMEZONE)


//returns timestamp in a sql and a not-quite-compliant ISO 8601 friendly format
/proc/SQLtime(timevar)
	return time2text(timevar || world.timeofday, "YYYY-MM-DD hh:mm:ss")

///returns the current IC station time in a world.time format
/proc/station_time(wtime = world.time)
	return (((wtime - SSticker.round_start_time) * SSticker.station_time_rate_multiplier)) % (24 HOURS)
