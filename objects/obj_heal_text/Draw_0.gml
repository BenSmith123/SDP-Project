
if (!instance_exists(target))
{
	instance_destroy()
	exit // the draw below would deref the dead target
}

rise -= 0.3
image_alpha -= 0.04

if (image_alpha <= 0)
{
	instance_destroy()
	exit
}

var alpha = min(image_alpha, 1)

font_style_center_normal(font_body_small)
draw_set_alpha(alpha)
draw_text_outline_colour(target.x, target.bbox_top - 24 + rise, $"+{heal_amount}", colour_top, colour_bottom, c_black, 1, alpha)
