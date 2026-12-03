
font_style_right_normal(font_body_small)
draw_set_alpha(image_alpha)

var display_text = repeat_count > 1
	? $"{text} (x{repeat_count})"
	: text

draw_text_outline(screen_w - 12, y_start_pos, display_text)
