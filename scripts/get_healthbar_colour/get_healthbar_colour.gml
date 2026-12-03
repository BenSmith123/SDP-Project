/// @desc legacy name for get_healthbar_colour_index - obj_hud (W3a) and deal_damage_to_mob still call it
/// @param hp {Real}
/// @param max_hp {Real}
/// @return {Real} HealthColour enum (same values as the sprite frame index)
function get_healthbar_colour(hp, max_hp)
{
	return get_healthbar_colour_index(hp, max_hp)
}
