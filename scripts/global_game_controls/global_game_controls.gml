/// @description global keyboard controls - ran by obj_controller every step (all builds).
///   Dev-only hotkeys live in debug_controls
function global_game_controls()
{
	// close an open dialog first; quitting stays dev-only until the input layer lands
	if keyboard_check_pressed(vk_escape)
	{
		if instance_exists(parent_dialog) { instance_destroy(parent_dialog) }
		else if is_developer_mode
		{
			save_game()
			game_end()
		}
	}

	if keyboard_check_pressed(vk_f1)
	{
		show_message_async(get_game_controls_text() + (is_developer_mode ? get_game_debug_controls_text() : ""))
	}

	if keyboard_check_pressed(vk_f9)
	{
		store.settings.fullscreen = !store.settings.fullscreen
		store_mirror_sync() // W2a mirror - Display still reads global.desktop_fullscreen until W3 drops the mirrors
		initialise_game_display()
		initialise_views()
	}

	debug_controls()
}
