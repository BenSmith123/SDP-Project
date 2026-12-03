///@description - applies all the global stats to player obj if exists
function update_player_stats()
{
	if !instance_exists(obj_player) { exit }
	
	with (obj_player)
	{
		max_hp = store.game.max_hp

		attack = store.game.attack * (1 + store.game.equip_damage_multiplier)
		defence = store.game.defence

		accuracy = store.game.accuracy

		jump = store.game.jump
		walk_speed = store.game.walk_speed // horizontal movement speed of the character (pixels per sec)

		heal_time = store.game.heal_time // seconds
		heal_amount = store.game.heal_amount
	}

}


