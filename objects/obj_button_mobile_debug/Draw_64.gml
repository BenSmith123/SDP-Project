// exact scale (nine-slice) so the click mask matches the drawn button
image_xscale = width / sprite_get_width(sprite_index)
image_yscale = height / sprite_get_height(sprite_index)

draw_sprite_ext(sprite_index, disabled, x, y, image_xscale, image_yscale, 0, c_white, 1)

font_style_debug_center()
draw_text_outline(x, y, string_hash_to_newline(text), c_black, disabled ? c_silver : c_white)
