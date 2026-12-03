/// @desc name on a dark pill, centred on the calling instance x (world space)
/// @param name {String}
/// @param y_pos {Real} top of the pill
/// @param bold {Bool} - default false
/// @param colour {Constant.Color} text colour - default white
function draw_nametag(name, y_pos, bold = false, colour = c_white)
{
	font_style_center_normal(bold ? font_arial_12_bold : font_arial_12)

	var width = round(string_width(name))
	var label_height = 20

	draw_sprite_stretched(spr_name_label, 0, x - width / 2 - 4, y_pos, width + 9, label_height)
	draw_text_outline(x, y_pos + label_height / 2, name, c_black, colour)
}
