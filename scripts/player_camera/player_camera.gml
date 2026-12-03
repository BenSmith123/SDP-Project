// the camera follows obj_player with smoothing, clamps to the room, scrolls the
// Parallax1/2 layers and applies screen shake. Numbers live in global.tuning.camera


// event-driven screen shake: events add trauma (0..1, capped), the camera offsets
// by shake_max_px * trauma each step and trauma decays - big moments kick, small
// ones nudge. Call from heavy hits / boss spawns / the player being hit, not per kill
function camera_add_shake(amount)
{
	if (!screen_shake_enabled()) exit
	if (!variable_global_exists("shake_trauma")) { global.shake_trauma = 0 }
	global.shake_trauma = min(1, global.shake_trauma + amount)
}

// W2b placeholder - W2a store: read store.settings.visual.screen_shake once it lands
function screen_shake_enabled()
{
	if (!variable_global_exists("_screen_shake_enabled")) { global._screen_shake_enabled = true }
	return global._screen_shake_enabled
}


// DEBUG zoom multiplier (>1 = zoomed in, <1 = zoomed out). Returns the new zoom.
// Takes effect immediately since player_camera() reapplies the view size each step
function camera_adjust_zoom(delta)
{
	global.debug.zoom = clamp(camera_debug_zoom() + delta, 0.25, 3)
	return global.debug.zoom
}

function camera_debug_zoom()
{
	return global.debug[$ "zoom"] ?? 1 // W2e owns global.debug - the key is created by camera_adjust_zoom
}

// effective zoom: the zoom_view setting (mobile default, shows less world) times the debug zoom
function camera_zoom()
{
	var view_zoom = global.zoom_view ? 1 / global.tuning.camera.zoom_view_scale : 1
	return view_zoom * camera_debug_zoom()
}

// view size from the virtual screen and the zoom - view_w / view_h track the live camera
function camera_apply_view_size(cam)
{
	var cam_zoom = camera_zoom()
	global._view_w = round(screen_w / cam_zoom)
	global._view_h = round(screen_h / cam_zoom)
	camera_set_view_size(cam, view_w, view_h)
}

// debug: the whole room squashed into the screen
function camera_apply_full_view(cam)
{
	global._view_w = room_width
	global._view_h = room_height
	camera_set_view_size(cam, room_width, room_height)
	camera_set_view_pos(cam, 0, 0)
	cache_view_bounds()
}

// keep a view edge inside the room; rooms smaller than the view are centred
function camera_clamp_axis(value, max_value)
{
	if (max_value < 0) { return round(max_value / 2) }
	return clamp(value, 0, max_value)
}

// the zoomed view sits higher so half the screen is not floor
function camera_max_y()
{
	var tune = global.tuning.camera
	return room_height - view_h - (global.zoom_view ? tune.zoom_view_y_offset : 0)
}

function camera_scroll_parallax(cam_x)
{
	var tune = global.tuning.camera

	// minus half the view keeps the background roughly where it was placed in the room editor
	var scroll_x = cam_x - view_w / 2

	if (layer_exists("Parallax1")) { layer_x("Parallax1", scroll_x * tune.parallax_far) }
	if (layer_exists("Parallax2")) { layer_x("Parallax2", scroll_x * tune.parallax_near) }
}


// instantly centres the camera on the player (no smoothing) - room start, fullscreen toggle
function player_camera_snap()
{
	if (!instance_exists(obj_player)) exit

	var cam = view_get_camera(0)
	camera_apply_view_size(cam)

	var view_x = camera_clamp_axis(round(obj_player.x - view_w / 2), room_width - view_w)
	var view_y = camera_clamp_axis(round(obj_player.y - view_h / 2), camera_max_y())

	camera_set_view_pos(cam, view_x, view_y)
	camera_scroll_parallax(view_x)
	cache_view_bounds()
}


function player_camera()
{
	var cam = view_get_camera(0)

	if (global.debug.show_full_view) { camera_apply_full_view(cam) exit }

	// the camera would drift out of the room while the window is not focused
	if (!window_has_focus()) exit

	if (!instance_exists(obj_player)) exit

	camera_apply_view_size(cam)

	var tune = global.tuning.camera
	var cur_x = camera_get_view_x(cam)
	var cur_y = camera_get_view_y(cam)

	// smooth follow
	var view_x = round(cur_x + ((obj_player.x - view_w / 2 - cur_x) * tune.follow_smooth))
	var view_y = round(cur_y + ((obj_player.y - view_h / 2 - cur_y) * tune.follow_smooth))

	view_x = camera_clamp_axis(view_x, room_width - view_w)
	view_y = camera_clamp_axis(view_y, camera_max_y())

	camera_scroll_parallax(view_x)

	// shake AFTER the follow/clamp so the offset never feeds back into the smoothed
	// position (the one-frame residue in cur_x/cur_y is negligible wobble). Divided
	// by the zoom so the kick feels the same at any zoom level
	if (global.shake_trauma > 0)
	{
		var magnitude = (tune.shake_max_px / camera_zoom()) * global.shake_trauma
		view_x += random_range(-magnitude, magnitude)
		view_y += random_range(-magnitude, magnitude)
		global.shake_trauma = max(0, global.shake_trauma - tune.shake_decay)
	}

	camera_set_view_pos(cam, view_x, view_y)
	cache_view_bounds()
}
