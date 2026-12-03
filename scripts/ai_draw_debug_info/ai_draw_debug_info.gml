/// @description per-mob debug draw (world space) - called from ai_parent Draw.
///   show_main_variables / show_detect_distance are per-instance (ai_parent Create), toggled by keys 7 / 8
function ai_draw_debug_info()
{
	if !is_show_debug { exit }

	// collision mask
	draw_set_alpha(0.4)
	draw_rectangle_colour(bbox_left, bbox_top, bbox_right, bbox_bottom, c_green, c_green, c_green, c_green, false)
	draw_set_alpha(1)

	font_style_debug_center()
	draw_text(x, y + 100, $"state: {state}\nstay: {stay}\nstunned: {stunned}\nsprite: {sprite_get_name(sprite_index)}")

	if show_main_variables
	{
		draw_text(x, y - 100, $"attack: {attack}\ndefence: {defence}\nspeed x: {speed_in_direction}\nhp: {hp}")
	}

	if show_detect_distance
	{
		draw_text(x, y - 120, "detect distance")
		draw_text(x - detect_distance - sprite_width, y, "|")
		draw_text(x + detect_distance + sprite_width, y, "|")
		draw_text(x, y - detect_distance, "--")
		draw_text(x, y + detect_distance, "--")
		draw_text(x, y - 75, $"x: {round(x)} y: {round(y)}")
	}
}
