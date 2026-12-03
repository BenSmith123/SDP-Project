// min half-size mobile display size - some Androids claim their resolution is
// lower than it is (doesn't count retina?)
#macro mobile_min_width 640
#macro mobile_min_height 480

function get_screen_width()
{
	var width_full = display_get_width()
	var width_half = round(width_full / 2)
	
	// half width on mobile devices (brings the view closer)
	return is_desktop()
		? width_full
		: width_half
}

function get_screen_height()
{	
	var height_full = display_get_height()
	var height_half = round(height_full / 2)
	
	return is_desktop()
		? height_full
		: height_half
}


function initialise_game_display()
{
	var use_default_resolution = is_desktop() && !global.desktop_fullscreen
	if use_default_resolution 
	{
		screen_w = global.desktop_default_width
		screen_h = global.desktop_default_height
		exit
	}
	
	var display_width = get_screen_width()
	var display_height = get_screen_height()

	// if either display width or height is very low res (zoomed in with huge mobile buttons)
	if display_width <= mobile_min_width || display_height <= mobile_min_height
	{
		screen_w = display_get_width()
		screen_h = display_get_height()
		exit
	}

	screen_w = get_screen_width()
	screen_h = get_screen_height()
}



function initialise_views()
{	
	var zoom_scale = global.tuning.camera.zoom_view_scale
	view_w = global.zoom_view ? round(screen_w * zoom_scale) : screen_w
	view_h = global.zoom_view ? round(screen_h * zoom_scale) : screen_h
	
	var w = view_w
	var h = view_h

	view_enabled = true
	__view_set( e__VW.Visible, 0, true )

	__view_set( e__VW.XPort, 0, 0 )
	__view_set( e__VW.YPort, 0, 0 )
	__view_set( e__VW.WPort, 0, w )
	__view_set( e__VW.HPort, 0, h )
	
	// prevent camera zooming to player
	if (instance_exists(obj_player))
	{
		// start the camera where the player is - avoid camera zooming to player
		__view_set( e__VW.XView, 0, get_cam_start_position_x())
		__view_set( e__VW.YView, 0, get_cam_start_position_y())
	}
	else
	{
		__view_set( e__VW.XView, 0, 0)
		__view_set( e__VW.YView, 0, 0)
	}
	
	__view_set( e__VW.WView, 0, w )
	__view_set( e__VW.HView, 0, h )
	

	// full screen & higher res on desktop
	if is_desktop()
	{
	    window_set_fullscreen(global.desktop_fullscreen)
	}
	
	window_set_size(w, h)

	surface_resize(application_surface, screen_w, screen_h)
}


function get_cam_start_position_x()
{
	var screen_center_x = view_w
	
	// if player x is too close to start of room
	if obj_player.x < screen_center_x { return 0 }
	
	// divide by 1.5 to get 3 quarters of screen before locking the view
	if obj_player.x > room_width - view_w/1.5 { return room_width - view_w }
	
	return obj_player.x - screen_center_x
}


function get_cam_start_position_y()
{
	var screen_center_y = view_h/2
	
	// if player x is too close to start of room
	if obj_player.y < screen_center_y { return 0 }
	
	// divide by 1.5 to get 3 quarters of screen before locking the view
	if obj_player.y > room_height - view_h/1.5 { return room_height - view_h }
	
	return obj_player.y - screen_center_y
}
