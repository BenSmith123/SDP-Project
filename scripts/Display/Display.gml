// LANDSCAPE ONLY. The short (vertical) edge is a fixed virtual size and the
// width follows the window / device aspect, so every platform frames the world
// the same way: 1280x720 on the default desktop window, wider on phones
#macro base_virtual_height 720

function initialise_game_display()
{
	var present_w = display_get_width()
	var present_h = display_get_height()

	if (is_desktop())
	{
		window_set_fullscreen(global.desktop_fullscreen)
		if (!global.desktop_fullscreen)
		{
			// window_get_width() lags a resize in the same step - use the requested size
			present_w = global.desktop_default_width
			present_h = global.desktop_default_height
			window_set_size(present_w, present_h)
			window_center()
		}
	}

	// long/short edge rather than width/height so a mobile surface that has not
	// rotated yet still gives the landscape size
	var long_edge = max(present_w, present_h)
	var short_edge = max(1, min(present_w, present_h))

	global._screen_h = base_virtual_height
	global._screen_w = round(screen_h * (long_edge / short_edge))

	surface_resize(application_surface, screen_w, screen_h)
	display_set_gui_size(screen_w, screen_h)
}


function initialise_views()
{
	var cam = view_get_camera(0)
	if (cam == -1)
	{
		cam = camera_create_view(0, 0, screen_w, screen_h)
		view_set_camera(0, cam)
	}

	view_enabled = true // rooms are authored with views off
	view_set_visible(0, true)
	view_set_xport(0, 0)
	view_set_yport(0, 0)
	view_set_wport(0, screen_w)
	view_set_hport(0, screen_h)

	if (!variable_global_exists("shake_trauma")) { global.shake_trauma = 0 }

	if (global.debug.show_full_view) { camera_apply_full_view(cam) exit }

	if (instance_exists(obj_player)) { player_camera_snap() exit }

	camera_apply_view_size(cam)
	camera_set_view_pos(cam, camera_clamp_axis(0, room_width - view_w), camera_clamp_axis(0, room_height - view_h))
	cache_view_bounds()
}


// projects a world position into GUI-layer coordinates, returning a {x, y} struct.
// use in Draw GUI so the drawing stays a fixed pixel size regardless of camera zoom
function world_to_gui(world_x, world_y)
{
	var cam = view_get_camera(0)

	var gui_x = (world_x - camera_get_view_x(cam)) / camera_get_view_width(cam) * display_get_gui_width()
	var gui_y = (world_y - camera_get_view_y(cam)) / camera_get_view_height(cam) * display_get_gui_height()

	return { x: round(gui_x), y: round(gui_y) }
}


// snapshot the camera rect into globals for is_in_view(). Called wherever the
// camera moves (player_camera, initialise_views) so Step and Draw callers both
// read the current frame
function cache_view_bounds()
{
	var cam = view_get_camera(0)
	if (cam == -1) { exit }
	global.view_left = camera_get_view_x(cam)
	global.view_top = camera_get_view_y(cam)
	global.view_right = global.view_left + camera_get_view_width(cam)
	global.view_bottom = global.view_top + camera_get_view_height(cam)
}


// true if the calling instance is within the camera view (plus a margin) -
// use to skip drawing off-screen instances. Reads the cached rect, no camera getters
function is_in_view(margin = 64)
{
	return x > global.view_left - margin
		&& y > global.view_top - margin
		&& x < global.view_right + margin
		&& y < global.view_bottom + margin
}
