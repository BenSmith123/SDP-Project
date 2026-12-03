// draw-state baselines - every text block starts with one of these and overrides
// only what differs. Nothing resets draw state after drawing.

///@param {Asset.GMFont} font - optional
function font_style_normal(font = font_main_normal)
{
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	draw_set_font(font)
}

///@param {Asset.GMFont} font - optional
function font_style_center_normal(font = font_main_normal)
{
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_set_font(font)
}

///@param {Asset.GMFont} font - optional
function font_style_right_normal(font = font_main_normal)
{
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_right)
	draw_set_valign(fa_top)
	draw_set_font(font)
}


// LEGACY (Arial) - still called by the HUD, dialog, shop and debug draws that W3a,
// phase 2 and W2e restyle. Delete each one with its last caller.

function scr_text_1()
{
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_set_font(font_arial_12)
}

function scr_text_2()
{
	draw_set_color(c_white)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_set_font(font_arial_20_bold)
}

function scr_text_3()
{
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_left)
	draw_set_valign(fa_middle)
	draw_set_font(font_arial_12_bold)
}

function scr_text_4()
{
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_set_font(font_arial_11_bold)
}

function scr_text_6()
{
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	draw_set_font(font_arial_12)
}
