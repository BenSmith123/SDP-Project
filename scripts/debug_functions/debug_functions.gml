// dev-only actions shared by the hotkeys (debug_controls) and the mobile debug menu

function debug_toggle_show_debug()
{
	is_show_debug = !is_show_debug
	with (ai_parent) { show_main_variables = is_show_debug }
	print("debug overlay ", is_show_debug ? "ON" : "OFF")
}

function debug_teleport_player(target_x, target_y)
{
	if !instance_exists(obj_player) { exit }
	with (obj_player) { x = target_x; y = target_y }
	print($"teleported player to {round(target_x)},{round(target_y)}")
}

/// @description default amount is exactly what's left to the next level
function debug_give_exp(amount = undefined)
{
	if is_undefined(amount) { amount = max(1, store.game.max_exp - store.game.experience) }
	store.game.experience += amount
	store.game.statistics.total_experience += amount
	log_player_message($"+{amount} experience (debug)")
	if store.game.experience >= store.game.max_exp { level_up() }
	print($"gave {amount} exp -> level {store.game.level}, {store.game.experience}/{store.game.max_exp}")
}

function debug_give_coins(amount = 1000)
{
	store.game.coins += amount
	log_player_message($"+{amount} coins (debug)")
	print($"gave {amount} coins -> {store.game.coins}")
}

function debug_give_stat_points(amount = 5)
{
	store.stats.points_unspent += amount
	log_player_message($"+{amount} stat points (debug)")
	print($"gave {amount} stat points -> {store.stats.points_unspent} unspent")
}

/// @description one of each equipable item; inventory_add stops with "Inventory full!" when out of slots
function debug_give_all_equips()
{
	var items = global.all_items_array
	var added = 0
	for (var i = 0; i < array_length(items); i++)
	{
		if (items[i].type != ItemType.Equipable) { continue }
		if !inventory_add(items[i]) { break }
		added++
	}
	print($"gave {added} equip items")
}

function debug_level_up()
{
	level_up()
	print($"level up -> {store.game.level}")
}

/// @description cycles the small mob types so each gets a look
function debug_spawn_mob(spawn_x, spawn_y)
{
	var mobs = [obj_mob_drone, obj_mob_training_bot, obj_mob_training_bot_fly, obj_ai_3]
	global.debug.spawn_mob_index = (global.debug.spawn_mob_index + 1) mod array_length(mobs)
	var mob = instance_create_depth(spawn_x, spawn_y, Depth.Mob, mobs[global.debug.spawn_mob_index])
	print($"spawned {object_get_name(mob.object_index)} at {round(spawn_x)},{round(spawn_y)}")
	return mob
}

function debug_spawn_boss(spawn_x, spawn_y)
{
	var boss = instance_create_depth(spawn_x, spawn_y, Depth.Mob, choose(obj_mob_dragon, obj_ai_2, obj_mob_unknown))
	print($"spawned boss {object_get_name(boss.object_index)}")
	return boss
}

/// @description soft kill: Destroy skips exp / drops / kill count
function debug_kill_all_mobs()
{
	var count = instance_number(ai_parent)
	with (ai_parent)
	{
		soft_kill = true
		instance_destroy()
	}
	print($"killed {count} mobs")
}

function debug_reload_map()
{
	print($"reload map {room_get_name(room)}")
	room_restart()
}

/// @description whole room on screen - player_camera reapplies the view every step, so no restart
function debug_toggle_full_view()
{
	global.debug.show_full_view = !global.debug.show_full_view
	print("full view ", global.debug.show_full_view ? "ON" : "OFF")
}

/// @description emulate the other device class (touch controls, mobile view) - session only
function debug_toggle_device_type()
{
	global.device_type = is_desktop() ? DeviceType.Mobile : DeviceType.Desktop
	print("device type -> ", is_mobile() ? "Mobile" : "Desktop")
	initialise_game_display()
	room_restart()
}

function debug_toggle_slowmo()
{
	var is_slow = game_get_speed(gamespeed_fps) < 60
	game_set_speed(is_slow ? 60 : 5, gamespeed_fps)
	print("slow-mo ", is_slow ? "OFF" : "ON")
}

function debug_show_screen_info()
{
	var device_name = is_mobile() ? "Mobile" : "Desktop"

	var text = $"Device: {device_name} ({get_device_os_name()})\n"
	text += $"OS info: {os_get_info()}\n"
	text += $"Window: {window_get_width()}x{window_get_height()}\n"
	text += $"Display: {display_get_width()}x{display_get_height()}\n"
	text += $"Screen: {screen_w}x{screen_h}\n"
	text += $"GUI: {display_get_gui_width()}x{display_get_gui_height()}\n"
	text += $"Room: {room_width}x{room_height}\n"
	text += $"DPI: {display_get_dpi_x()}x{display_get_dpi_y()}"

	show_message_async(text)
}

/// @description force a real runtime error (unset variable read) so the crash path can be tested end to end
function debug_crash_game()
{
	print("forcing a crash for testing")
	var crash = debug_forced_crash_variable
	return crash
}
