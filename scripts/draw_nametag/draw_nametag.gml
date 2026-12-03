/// @desc name on a dark pill, centred on the calling instance x (world space)
/// @param name {String}
/// @param y_pos {Real} top of the pill
/// @param colour {Constant.Color} text colour - default white
function draw_nametag(name, y_pos, colour = c_white)
{
	font_style_center_normal(font_body_xsmall)

	var width = round(string_width(name))
	var label_height = 22

	draw_sprite_stretched(spr_name_label, 0, x - width / 2 - 6, y_pos, width + 12, label_height)
	draw_text_outline(x, y_pos + label_height / 2, name, c_black, colour)
}
