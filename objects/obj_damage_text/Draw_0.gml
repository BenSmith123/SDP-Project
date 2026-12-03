
if (merge_steps_left > 0) { merge_steps_left-- }

// pop in, hold, then fade while drifting up
if (image_xscale < 1)
{
	image_xscale += 0.2
	image_yscale += 0.2
}
else
{
	image_alpha -= 0.06
}

y -= 1

if (image_alpha <= 0)
{
	instance_destroy()
	exit
}

var text_colour = is_critical ? #f5b295 : c_white
for (var i = 0; i < num_of_digits; i++)
{
	draw_sprite_ext(digit_sprite, digits[i], x + i * space_between_digits, y, image_xscale, image_yscale, image_angle, text_colour, image_alpha)
}
