// player stat model (design doc 7a). Every key in tuning.stats.keys resolves to
//   final = (base + level growth + allocated x per_point + sum(mod.add)) x product(mod.mult)
// sources: base (tuning.stats.base, hp grows hp_per_level a level), allocated (store.stats.allocated,
// free respec), gear (the equipped items - derived from the store on every recompute, never stored),
// temp (timed mods on the player, scripts/StatusEffect). obj_player owns the live copy
// (stat_mods + recompute_stats, Create); the pure functions here also serve the stat screen
// before a player exists. A mod is { id, key, add, mult }

function stats_keys()
{
	return global.tuning.stats.keys
}

/// @returns {Struct} zero points on every key - the store default
function stats_empty_allocation()
{
	var allocated = {}
	var keys = stats_keys()
	for (var i = 0; i < array_length(keys); i++) { allocated[$ keys[i]] = 0 }
	return allocated
}

/// @param id_name {String} source of the mod - a timed effect refreshes by id, gear mods all share "gear"
function stats_mod(id_name, key, add = 0, mult = 1)
{
	return { id: id_name, key: key, add: add, mult: mult }
}

/// mods from the equipped items. Reads SDP's current item structs (damage_multiplier, plus an
/// optional stat_mods array of { key, add, mult }) - phase 2's Item rebuild swaps this body
function stats_gear_mods()
{
	var mods = []
	var equips = [store.game.equip_item_id_primary, store.game.equip_item_id_secondary]

	for (var i = 0; i < array_length(equips); i++)
	{
		if (equips[i] < 0) { continue }
		var item = get_item(equips[i])
		if is_undefined(item) { continue }

		if struct_exists(item, "damage_multiplier") && item.damage_multiplier != 0
		{
			array_push(mods, stats_mod("gear", "damage", 0, 1 + item.damage_multiplier))
		}

		if struct_exists(item, "stat_mods")
		{
			for (var j = 0; j < array_length(item.stat_mods); j++)
			{
				var stat_mod = item.stat_mods[j]
				array_push(mods, stats_mod("gear", stat_mod.key, stat_mod[$ "add"] ?? 0, stat_mod[$ "mult"] ?? 1))
			}
		}
	}

	return mods
}

/// value before points: tuning base plus the per-level growth
function stats_base(key, level)
{
	var tune = global.tuning.stats
	var value = tune.base[$ key]
	if (key == "hp") { value += (level - 1) * tune.hp_per_level }
	return value
}

function stats_apply_mods(value, key, mods)
{
	var add = 0
	var mult = 1
	for (var i = 0; i < array_length(mods); i++)
	{
		var stat_mod = mods[i]
		if (stat_mod.key != key) { continue }
		add += stat_mod.add
		mult *= stat_mod.mult
	}
	return (value + add) * mult
}

/// every source for one key - the stat screen shows these
/// @returns {Struct} { base, alloc, gear, temp, final }
function stats_breakdown(key, allocated, level, temp_mods = [])
{
	var base = stats_base(key, level)
	var alloc = allocated[$ key] * global.tuning.stats.per_point[$ key]
	var flat = base + alloc
	var with_gear = stats_apply_mods(flat, key, stats_gear_mods())
	var total = stats_apply_mods(with_gear, key, temp_mods)
	return { base: base, alloc: alloc, gear: with_gear - flat, temp: total - with_gear, final: total }
}

/// @returns {Struct} final value per key
function stats_compute(allocated, level, temp_mods = [])
{
	var result = {}
	var keys = stats_keys()
	for (var i = 0; i < array_length(keys); i++)
	{
		result[$ keys[i]] = stats_breakdown(keys[i], allocated, level, temp_mods).final
	}
	return result
}

/// the live values: the player's cached copy when it exists, else computed from the store
function get_player_stats()
{
	if instance_exists(obj_player) { return obj_player.stats_final }
	return stats_compute(store.stats.allocated, store.game.level)
}

/// temp mods on the live player (the stat screen's temp column), none without a player
function stats_player_temp_mods()
{
	return instance_exists(obj_player) ? obj_player.stat_mods : []
}

function stats_player_recompute()
{
	with (obj_player) { recompute_stats() }
}

/// move points between the pool and a key (negative amount refunds)
/// @returns {Bool} false when nothing moved
function stats_allocate(key, amount = 1)
{
	var allocated = store.stats.allocated
	if (amount > 0) { amount = min(amount, store.stats.points_unspent) }
	else { amount = max(amount, -allocated[$ key]) }
	if (amount == 0) { return false }

	allocated[$ key] += amount
	store.stats.points_unspent -= amount
	stats_player_recompute()
	return true
}

/// free respec - every allocated point back to the pool
function stats_respec()
{
	var allocated = store.stats.allocated
	var keys = stats_keys()
	for (var i = 0; i < array_length(keys); i++)
	{
		store.stats.points_unspent += allocated[$ keys[i]]
		allocated[$ keys[i]] = 0
	}
	stats_player_recompute()
}

function stats_points_allocated()
{
	var allocated = store.stats.allocated
	var keys = stats_keys()
	var total = 0
	for (var i = 0; i < array_length(keys); i++) { total += allocated[$ keys[i]] }
	return total
}

function stats_grant_level_points()
{
	store.stats.points_unspent += global.tuning.stats.points_per_level
}

// DISPLAY

function stats_label(key)
{
	switch (key)
	{
		case "hp":               return "Health"
		case "damage":           return "Damage"
		case "attack_speed":     return "Attack speed"
		case "defence":          return "Defence"
		case "crit":             return "Crit chance"
		case "jump":             return "Jump"
		case "move_speed":       return "Move speed"
		case "projectile_speed": return "Projectile speed"
		case "knockback":        return "Knockback"
		case "pickup_range":     return "Pickup range"
	}
	return key
}

/// a value in the key's unit, for the stat screen
function stats_format(key, value)
{
	switch (key)
	{
		case "attack_speed":
		case "projectile_speed":
		case "knockback":
		case "crit":
			return string(round(value * 100)) + "%"
		case "jump":
		case "move_speed":
			return value == round(value) ? string(round(value)) : string_format(value, 0, 1)
		case "pickup_range":
			return string(round(value)) + "px"
	}
	return string(round(value))
}

/// the per-point gain in the key's unit, e.g. "+5" / "+3%"
function stats_format_per_point(key)
{
	return "+" + stats_format(key, global.tuning.stats.per_point[$ key])
}
