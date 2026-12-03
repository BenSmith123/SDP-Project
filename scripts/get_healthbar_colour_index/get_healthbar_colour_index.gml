/// @desc spr_health_bar_small frame for this hp: 0 green, 1 orange, 2 red (= HealthColour)
/// @param hp {Real}
/// @param max_hp {Real}
/// @return {Real}
function get_healthbar_colour_index(hp, max_hp)
{
	if (hp <= max_hp * 0.2) { return 2 }
	if (hp <= max_hp * 0.5) { return 1 }
	return 0
}
