
// the generic button's draw minus its un-outlined text (fixed size, so no text-fit growth)
image_xscale = round(width / sprite_get_width(sprite_index))
image_yscale = round(height / sprite_get_height(sprite_index))

if disabled { image_index = 1 }

draw_sprite_ext(sprite_index, image_index, gui_x, gui_y, image_xscale, image_yscale, image_angle, image_blend, image_alpha)

font_style_center_normal(font)
draw_text_outline(gui_x, gui_y, text, c_black, disabled ? c_silver : c_white)
