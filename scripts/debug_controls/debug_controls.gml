	// camera zoom: - / = on the main row (189 / 187) or the numpad
	if keyboard_check_pressed(189) || keyboard_check_pressed(vk_subtract) { print("cam zoom ", camera_adjust_zoom(-0.25)) }
	if keyboard_check_pressed(187) || keyboard_check_pressed(vk_add) { print("cam zoom ", camera_adjust_zoom(0.25)) }/// @description dev-only hotkeys - ran by global_game_controls every step. Keep clear of the
///   player keys (WASD, arrows, space, E, F, I, P); the mobile debug menu uses the same functions
function debug_controls()
{
	if !is_developer_mode { exit }

	// persistent, draws the GUI readout when is_show_debug is on; game_restart drops it, so re-create lazily
	if !instance_exists(obj_debug_overlay) { instance_create_depth(0, 0, Depth.Controller, obj_debug_overlay) }

	if keyboard_check_pressed(ord("1")) { debug_toggle_show_debug() }
	if keyboard_check_pressed(ord("2")) { debug_teleport_player(mouse_x, mouse_y) }
	if keyboard_check_pressed(ord("3")) { debug_give_exp() }
	if keyboard_check_pressed(ord("4")) { debug_spawn_mob(mouse_x, mouse_y) }
	if keyboard_check_pressed(ord("5")) { debug_give_coins(1000) }
	if keyboard_check_pressed(ord("6")) { debug_kill_all_mobs() }

	// per-mob overlay extras (ai_draw_debug_info)
	if keyboard_check_pressed(ord("7")) { with (ai_parent) { show_main_variables = !show_main_variables } }
	if keyboard_check_pressed(ord("8")) { with (ai_parent) { show_detect_distance = !show_detect_distance } }

	if keyboard_check_pressed(ord("0")) { reset_game() }

	if keyboard_check_pressed(ord("R")) { debug_reload_map() }
	if keyboard_check_pressed(ord("M")) { debug_toggle_device_type() }
	if keyboard_check_pressed(ord("T")) { debug_toggle_slowmo() }

	// camera zoom - / = (189 / 187 are the main-row keys on Windows). Enable once W2b's camera_adjust_zoom lands
	// if keyboard_check_pressed(189) || keyboard_check_pressed(vk_subtract) { print("cam zoom ", camera_adjust_zoom(-0.25)) }
	// if keyboard_check_pressed(187) || keyboard_check_pressed(vk_add) { print("cam zoom ", camera_adjust_zoom(0.25)) }

	if keyboard_check_pressed(vk_f2) { debug_toggle_full_view() }
	if keyboard_check_pressed(vk_f10) { global.came_from_left_map = false; move_to_map(true) }
	if keyboard_check_pressed(vk_f11) { global.came_from_left_map = true; move_to_map() }
	if keyboard_check_pressed(vk_f12) { game_restart() }

	if keyboard_check_pressed(ord("X")) { debug_crash_game() } // TEMP - crash path test, remove
}
