///@description idle

var tune = global.tuning.mob

if !is_on_ground
{
	// try again sooner if jumping or whatever
	alarm[1] = get_seconds(tune.idle_retry_airborne)
	exit
}

alarm[1] = irandom_range_frames(tune.idle_interval_min, tune.idle_interval_max) // reset idle

if !aggressive && !has_been_attacked
{
	stay = true
	alarm[5] = irandom_range(get_seconds(tune.idle_stay_min), get_seconds(tune.idle_stay_max))
}