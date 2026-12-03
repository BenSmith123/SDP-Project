// shorthand vars
#macro screen_w global._screen_w
#macro screen_h global._screen_h
#macro view_w global._view_w
#macro view_h global._view_h
#macro store global._store // persisted game state - scripts/Store


// @description initialise session globals (not stored)
function initialise_globals()
{
	load_game_tuning() // first - everything below may read it

	// SYSTEM
	global.device_type = os_type == os_windows || os_type == os_macosx
		?  DeviceType.Desktop
		:  DeviceType.Mobile

	global.device_os = get_device_os()

	set_environment_config()

	global.error = "" // shown on the debug overlay

	// STORE + SAVE FILE - before the display, which reads the saved fullscreen / zoom settings
	var save_file_id = "v001" // change this to force reset a users game save on install
	global.save_file_name = "save_" + save_file_id
	global.skip_save = false // reset_game sets it so the restart doesn't write the state being wiped

	initialise_store()
	load_game()
	store_mirror_seed() // W2a mirror - remove in W3

	// DISPLAY
	// default window resolution without fullscreen
	global.desktop_default_width = 1280
	global.desktop_default_height = 720

	global._screen_w = 0
	global._screen_h = 0
	initialise_game_display()
	// camera view width/height (same as screen but can differ with zoom)
	global._view_w = screen_w
	global._view_h = screen_h

	global.dialog_y_pos = (screen_h / 4) - 80 // position for all dialogs to be displayed

	// IN-GAME
	global.all_items_array = initialise_items()

	// set where the player first spawns in the room
	global.player_start_x = 0
	global.player_start_y = 0
	global.session_first_spawn = true // spawn player where session ended
	global.player_is_respawning = false // used to place player at a spawn position after dying
	global.respawn_map_name = "room_village"
	global.came_from_left_map = true // determine what side of the map to place character on room start
	global.inventory_size_max = global.tuning.inventory.max_size

	global.last_log_message_obj = noone // tracking duplicate messages to stack
}
