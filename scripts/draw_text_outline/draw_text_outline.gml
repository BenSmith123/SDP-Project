// outlined text - the default for every text draw (ported from Deployables).
// Callers set the baseline with a font_style_* helper first; these only touch colour.

// shared text prep for every outline helper: "#" still becomes a newline (the
// legacy GM convention these helpers have always followed) but an escaped
// "\#" survives as a literal hash - string_hash_to_newline alone is a blind
// replace and offers no way to actually draw a # (e.g. "RANK \#7 ONLINE")
function outline_text_prepare(_text)
{
	var text = string(_text)
	text = string_replace_all(text, "\\#", chr(1)) // stash escaped hashes out of the way
	text = string_hash_to_newline(text)
	return string_replace_all(text, chr(1), "#")
}

function draw_text_outline(x, y, _text, outline_color = c_black, text_color = c_white, outline_size = 1)
{
	draw_set_color(outline_color)

	var text = outline_text_prepare(_text)

	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text(x + ox, y + oy, text) }
		}
	}
	draw_set_color(text_color)
	draw_text(x, y, text)
}

// outlined text drawn scaled/rotated (draw_text_transformed under the hood) -
// scales around the current alignment anchor, so centre-aligned text pulses
// in place for grow/shrink effects
function draw_text_outline_transformed(x, y, _text, xscale, yscale, angle = 0, outline_color = c_black, text_color = c_white, outline_size = 1)
{
	draw_set_color(outline_color)

	var text = outline_text_prepare(_text)

	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text_transformed(x + ox, y + oy, text, xscale, yscale, angle) }
		}
	}
	draw_set_color(text_color)
	draw_text_transformed(x, y, text, xscale, yscale, angle)
}

// outlined text with a vertical gradient from colour_top down to colour_bottom
// alpha: draw_text_color takes an absolute alpha (it ignores draw_set_alpha),
// so a fading caller passes it here too or the fill stays solid under a
// fading outline
function draw_text_outline_colour(x, y, _text, colour_top, colour_bottom, outline_color = c_black, outline_size = 1, alpha = 1)
{
	draw_set_color(outline_color)

	var text = outline_text_prepare(_text)

	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text(x + ox, y + oy, text) }
		}
	}

	draw_text_color(x, y, text, colour_top, colour_top, colour_bottom, colour_bottom, alpha)
}

// gradient + scaled/rotated combined - outlined text with a vertical gradient
// drawn through draw_text_transformed_color, scaling around the current
// alignment anchor (for pulsing headline text)
function draw_text_outline_colour_transformed(x, y, _text, colour_top, colour_bottom, xscale, yscale, angle = 0, outline_color = c_black, outline_size = 1)
{
	draw_set_color(outline_color)

	var text = outline_text_prepare(_text)

	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text_transformed(x + ox, y + oy, text, xscale, yscale, angle) }
		}
	}

	draw_text_transformed_color(x, y, text, xscale, yscale, angle, colour_top, colour_top, colour_bottom, colour_bottom, 1)
}

// just the outline pass - for baking layered outlines (generate_text_digit_sprite)
function draw_text_outline_background(x, y, _text, outline_color = c_black, outline_size = 1)
{
	draw_set_color(outline_color)

	var text = outline_text_prepare(_text)

	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text(x + ox, y + oy, text) }
		}
	}
}

// wrapped text (draw_text_ext) with an outline
function draw_text_outline_ext(x, y, _text, sep = -1, w = -1, outline_color = c_black, text_color = c_white, outline_size = 1)
{
	var text = outline_text_prepare(_text)
	draw_set_color(outline_color)
	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text_ext(x + ox, y + oy, text, sep, w) }
		}
	}
	draw_set_color(text_color)
	draw_text_ext(x, y, text, sep, w)
}

// wrapped AND scaled/rotated (draw_text_ext_transformed) - speech bubble pop-ins
function draw_text_outline_ext_transformed(x, y, _text, sep, w, xscale, yscale, angle = 0, outline_color = c_black, text_color = c_white, outline_size = 1)
{
	var text = outline_text_prepare(_text)
	draw_set_color(outline_color)
	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text_ext_transformed(x + ox, y + oy, text, sep, w, xscale, yscale, angle) }
		}
	}
	draw_set_color(text_color)
	draw_text_ext_transformed(x, y, text, sep, w, xscale, yscale, angle)
}

// uniformly scaled outlined text with a white -> grey fill, faded by the calling instance image_alpha
function draw_text_outline_scaled(x, y, _text, scale = 2, outline_size = 1)
{
	draw_set_colour(c_black)

	var text = outline_text_prepare(_text)

	for (var ox = -outline_size; ox <= outline_size; ox++)
	{
		for (var oy = -outline_size; oy <= outline_size; oy++)
		{
			if (ox != 0 || oy != 0) { draw_text_transformed(x + ox, y + oy, text, scale, scale, 0) }
		}
	}

	draw_text_transformed_colour(x, y, text, scale, scale, 0, c_white, c_white, c_gray, c_gray, image_alpha)
}
