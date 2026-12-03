// timed temporary stat mods - Deployables' timed-buff pattern on scripts/Stats. A source adds one
// mod to the target for N seconds and only its own contribution comes off at expiry, so overlapping
// effects stack and re-applying the same id refreshes the timer instead of stacking. obj_stat_effect
// carries the timer (no Step edits on the target) and dies with its target

/// @param target {Id.Instance} an instance with add_stat_mod / remove_stat_mod (obj_player)
/// @param id_name {String} effect id - re-applying it refreshes the duration
/// @param key {String} one of tuning.stats.keys
/// @param seconds {Real}
/// @returns {Id.Instance} the timer, noone without a target
function status_effect_apply(target, id_name, key, add, mult, seconds)
{
	if !instance_exists(target) { return noone }

	var effect = status_effect_find(target, id_name)
	if (effect == noone)
	{
		effect = instance_create_depth(0, 0, Depth.Controller, obj_stat_effect)
		effect.effect_target = target
		effect.effect_id = id_name
	}
	else
	{
		var old_mod = effect.effect_mod
		with (target) { remove_stat_mod(old_mod) }
	}

	var stat_mod = stats_mod(id_name, key, add, mult)
	with (target) { add_stat_mod(stat_mod) }
	effect.effect_mod = stat_mod
	effect.alarm[0] = seconds * room_speed
	return effect
}

/// @returns {Id.Instance} the running timer for id on target, or noone
function status_effect_find(target, id_name)
{
	var found = noone
	with (obj_stat_effect)
	{
		if (effect_target == target && effect_id == id_name) { found = id }
	}
	return found
}

/// called by the timer (obj_stat_effect Alarm 0) - takes its mod off the target and goes
function status_effect_end()
{
	var old_mod = effect_mod
	if instance_exists(effect_target)
	{
		with (effect_target) { remove_stat_mod(old_mod) }
	}
	instance_destroy()
}

/// end every timed effect on target now (respawn, debug)
function status_effect_clear(target)
{
	with (obj_stat_effect)
	{
		if (effect_target == target) { status_effect_end() }
	}
}
