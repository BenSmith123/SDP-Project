/// @description the touch debug menu (obj_button_open_debug) - same actions as the debug_controls hotkeys
function create_mobile_debug_controls()
{
	// already open: close it
	if instance_exists(obj_button_mobile_debug) { debug_close_menu(); exit }

	var close_button = instance_create(screen_w * 0.75, screen_h * 0.75, obj_dialog_close_button)
	close_button.obj_to_destroy_on_close = obj_button_mobile_debug
	close_button.persistent = true

	var debug_buttons =
	[
		// column 1 - debug
		{ text: "Reboot game#(keep progress)", action: function() { game_restart() } },
		{ text: "Reset game#(lose progress)", action: function() { reset_game() } },
		{ text: "Display info", action: function() { debug_show_screen_info() } },
		{
			text: "Reset display",
			action: function()
			{
				initialise_game_display()
				initialise_views()
			}
		},
		{ text: "Performance test UI", action: function() { show_debug_overlay(!is_debug_overlay_open()); debug_close_menu() } },
		{ text: "Debugging mode", action: function() { debug_toggle_show_debug() } },
		{ text: "Next skin", action: function() { skin_next() } },
		{ text: "Toggle full view", action: function() { debug_toggle_full_view() } },

		// column 2 - world
		{ text: "< Previous Map", action: function() { move_to_map(true) } },
		{ text: "Next Map >", action: function() { move_to_map() } },
		{
			text: "Spawn mob",
			action: function()
			{
				if !instance_exists(obj_player) { exit }
				debug_spawn_mob(obj_player.x + 200, obj_player.y - 60)
			}
		},
		{
			text: "Spawn boss",
			action: function()
			{
				if !instance_exists(obj_player) { exit }
				debug_spawn_boss(obj_player.x + 200, obj_player.y - 60)
				debug_close_menu()
			}
		},
		{ text: "Kill all mobs", action: function() { debug_kill_all_mobs() } },
		{ text: "Zoom -", action: function() { print("cam zoom ", camera_adjust_zoom(-0.25)) } },
		{ text: "Zoom +", action: function() { print("cam zoom ", camera_adjust_zoom(0.25)) } },
		{ text: "Slow-mo", action: function() { debug_toggle_slowmo() }, disabled: !is_developer_mode },

		// column 3 - player (dev builds only)
		{ text: "Level up", action: function() { debug_level_up() }, disabled: !is_developer_mode },
		{ text: "Give EXP#(to next level)", action: function() { debug_give_exp() }, disabled: !is_developer_mode },
		{ text: "Give 1000 coins", action: function() { debug_give_coins(1000) }, disabled: !is_developer_mode },
		{ text: "Give 5 stat points", action: function() { debug_give_stat_points(5) }, disabled: !is_developer_mode },
		{ text: "Give every equip", action: function() { debug_give_all_equips() }, disabled: !is_developer_mode },
		{ text: "Random inventory", action: function() { debug_random_inventory() }, disabled: !is_developer_mode },
		{ text: "CRASH GAME", action: function() { debug_crash_game() }, disabled: !is_developer_mode },
	]

	var column_gap = screen_w / 5
	var start_y = 150
	var y_gap = 64
	var buttons_per_column = 8

	for (var i = 0; i < array_length(debug_buttons); i++)
	{
		var details = debug_buttons[i]
		var column = i div buttons_per_column
		var row = i mod buttons_per_column

		var button = instance_create_depth(column_gap * (column + 1), start_y + row * y_gap, 0, obj_button_mobile_debug)
		button.text = details.text
		// rebind to the button: a method only weakly holds its struct, and these structs die with this function
		button.action = method(button, details.action)
		if struct_exists(details, "disabled") { button.disabled = details.disabled }
	}
}

function debug_random_inventory()
{
	store.game.coins += 1_000_000
	var full_inventory = [[ItemId.BasicSword, 1], [ItemId.BasicBow, 1], [ItemId.BasicShuriken, 1], [0, 4], [1, 2], [2, 20], [3, 8], [4, 1], [5, 8], [6, 1], [7, 1], [8, 1], [9, 1]]
	var full = choose(true, false)
	store.game.inventory_array = full ? full_inventory : [[5, 4]]
	log_player_message(full ? "FULL INVENTORY" : "1 ITEM")
}

function debug_close_menu()
{
	instance_destroy(obj_button_mobile_debug)
	instance_destroy(obj_dialog_close_button)
}
