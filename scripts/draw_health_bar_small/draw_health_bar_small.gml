/// @desc small bar above the calling instance (world space, call from a Draw event). Hidden at full health
/// @param hp {Real}
/// @param max_hp {Real}
/// @param y_offset {Real} extra lift above bbox_top (a mob's hover_height)
function draw_health_bar_small(hp, max_hp, bar_max_width = 40, bar_height = 3, y_offset = 0)
{
	if (hp >= max_hp) { exit }

	var bar_width = clamp(hp / max_hp, 0, 1) * bar_max_width
	var bar_index = get_healthbar_colour_index(hp, max_hp)

	var bar_x = round(x - bar_max_width / 2)
	var bar_y = round(bbox_top - 14 - y_offset)

	draw_sprite_stretched_ext(spr_health_bar_small, 3, bar_x, bar_y, bar_max_width, bar_height, c_white, 1) // dark back
	draw_sprite_stretched_ext(spr_health_bar_small, bar_index, bar_x, bar_y, bar_width, bar_height, c_white, 1)
}
