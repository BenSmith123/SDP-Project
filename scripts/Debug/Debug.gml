// debug draws - exempt from the outline rule. Default font (-1) so nothing here depends on the game fonts

function font_style_debug()
{
	draw_set_font(-1)
	draw_set_colour(c_white)
	draw_set_alpha(1)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
}

function font_style_debug_center()
{
	draw_set_font(-1)
	draw_set_colour(c_white)
	draw_set_alpha(1)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
}

/// @description GUI debug readout, bottom-left - drawn by obj_debug_overlay (Draw GUI)
function draw_debug_overlay()
{
	if !is_show_debug { exit }

	var cam = view_camera[0]
	var device_name = is_mobile() ? "Mobile" : "Desktop"

	var text = $"fps: {fps} (real {round(fps_real)})\n"
	text += $"instances: {instance_count}  mobs: {instance_number(ai_parent)}\n"
	text += $"room: {room_get_name(room)} {room_width}x{room_height}\n"
	text += $"view: {round(camera_get_view_x(cam))},{round(camera_get_view_y(cam))} {camera_get_view_width(cam)}x{camera_get_view_height(cam)}\n"
	text += $"mouse: {round(mouse_x)},{round(mouse_y)}\n"
	if instance_exists(obj_player)
	{
		text += $"player: {round(obj_player.x)},{round(obj_player.y)} hp {obj_player.hp} state {obj_player.state}\n"
	}
	text += $"build: v{global.build.game_version} #{global.build.game_build_id} {device_name}\n"
	text += "F1 = controls   1 = hide overlay"

	font_style_debug()
	var pad = 6
	var box_w = string_width(text) + pad * 2
	var box_h = string_height(text) + pad * 2
	var left = 10
	var top = display_get_gui_height() - 10 - box_h

	draw_set_alpha(0.6)
	draw_rectangle_colour(left, top, left + box_w, top + box_h, c_black, c_black, c_black, c_black, false)
	draw_set_alpha(1)
	if fps < 60 { draw_set_colour(c_red) }
	draw_text(left + pad, top + pad, text)
}

/// @description world-space offset of the calling instance from the cursor (call from a Draw event)
function draw_debug_relative_mouse_position()
{
	if !is_show_debug { exit }

	font_style_debug_center()
	draw_text(mouse_x, mouse_y - 40, round(x - mouse_x))
	draw_text(mouse_x, mouse_y - 20, round(y - mouse_y))
}
