
if (!fade_out)
{
	if (image_alpha < 1) { image_alpha += 0.08 }
}
else
{
	image_alpha -= 0.08
	if (message_que == 0 && image_alpha < 0)
	{
		instance_destroy()
		exit
	}
}

var alpha = clamp(image_alpha, 0, 1)

draw_sprite_ext(sprite_index, 0, screen_w / 2, 0, 3, 1, 0, c_white, alpha) // message background

font_style_center_normal(font_main_small)
draw_set_alpha(alpha)
draw_text_outline(screen_w / 2, 50, text[1]) // current message
