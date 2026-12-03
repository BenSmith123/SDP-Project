// keep image_xscale / yscale in step with the click collision
image_xscale = round(width / sprite_get_width(sprite_index))
image_yscale = round(height / sprite_get_height(sprite_index))

image_index = disabled

draw_self()

font_style_debug_center()
draw_text(x, y, string_hash_to_newline(text))
