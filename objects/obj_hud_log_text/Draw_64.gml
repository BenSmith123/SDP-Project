
scr_text_3()

draw_set_halign(fa_right)

var display_text = repeat_count > 1
	? $"{text} (x{repeat_count})"
	: text

draw_text_color(screen_w - 12, y_start_pos, display_text, c_white, c_white, c_white, c_white, image_alpha)
