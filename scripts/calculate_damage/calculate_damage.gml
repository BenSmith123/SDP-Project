// a hit rolls between half the attack (plus accuracy) and the full attack, minus the target's
// defence. Mobs call this directly (mob attack / accuracy vs player.defence); player hits go
// through roll_player_damage so the crit stat applies

function calculate_damage(attack = 0, accuracy = 0, other_defence = 0)
{
	var attack_minimum = (attack / 2) + accuracy
	var attack_range = irandom_range(attack_minimum, attack)

	return round(attack_range - other_defence)
}


/// one hit from a damage/crit stat pair - the crit multiplies the post-defence roll
/// @returns {Struct} { damage, is_critical }
function roll_damage(damage, crit_chance, target_defence = 0)
{
	var is_critical = random(1) < crit_chance
	var rolled = calculate_damage(damage, 0, target_defence)
	if (is_critical) { rolled = round(rolled * global.tuning.stats.crit_multiplier) }

	return { damage: rolled, is_critical: is_critical }
}


/// one hit from the live player's stats (scripts/Stats) - deal_damage_to_mob callers pass the
/// result's damage and is_critical on to create_damage_text
/// @returns {Struct} { damage, is_critical } - zero without a player
function roll_player_damage(target_defence = 0)
{
	var player = instance_find(obj_player, 0)
	if (player == noone) { return { damage: 0, is_critical: false } }

	return roll_damage(player.damage, player.crit, target_defence)
}
