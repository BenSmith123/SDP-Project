
// plain black Arial, no outline - the bubble is light so the outline only muddied it
font_style_normal(font_arial_12)
draw_set_colour(c_black)

var bubble_text = outline_text_prepare(text)
var text_width = string_width_ext(bubble_text, line_height, text_max_width)
var text_height = string_height_ext(bubble_text, line_height, text_max_width)
var half_width = round(text_width / 2)

y = ystart - text_height - padding

draw_sprite_stretched(sprite_index, 0, x - half_width, y, text_width + padding, text_height + padding + 4)

draw_text_ext(x - half_width + 6, y + 4, bubble_text, line_height, text_max_width)
