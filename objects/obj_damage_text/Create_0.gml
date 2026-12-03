
depth = Depth.DamageText
image_alpha = 2

image_xscale = 0
image_yscale = 0

kind = "hit" // "hit" / "hurt" / "miss" - picks the baked digit set (get_damage_digit_sprite)
digit_sprite = get_damage_digit_sprite(kind)

// overlap the baked outline padding (2px outer + 2px inner outline + 1px, per
// side - see generate_text_digit_sprite) so digits sit at the natural advance;
// the black outer outlines merging between digits reads as one number
space_between_digits = sprite_get_width(digit_sprite) - 10

anchor_x = round(x) // centre - set_damage recentres around it as the digit count changes
x = anchor_x

digits = [0] // one entry per drawn digit, most significant first
num_of_digits = 1
total = 0
is_critical = false
merge_steps_left = 0 // while > 0 a fresh hit on the same target adds into this number instead of spawning another

set_damage = function(damage, critical, hit_kind = "hit")
{
	kind = hit_kind
	digit_sprite = get_damage_digit_sprite(kind)
	total = floor(damage) // only whole digits are drawn; reals like 12.5 stringify as "12.50" and create phantom leading zeros
	is_critical = critical
	merge_steps_left = 12

	digits = []
	num_of_digits = string_length(string(total))

	for (var i = num_of_digits; i != 0; i--)
	{
		array_push(digits, get_digit(total, i - 1))
	}

	// center the numbers based on the number of digits
	x = anchor_x - (space_between_digits / 2) * (num_of_digits - 1)
}

// merge a follow-up hit into the figure - re-pops so it still reads as a hit
add_damage = function(damage, critical)
{
	set_damage(total + damage, is_critical || critical, kind)
	image_xscale = min(image_xscale, 0.7)
	image_yscale = image_xscale
	image_alpha = 2
}

get_digit = function(num, n)
{
	return floor((num / power(10, n)) % 10)
}
