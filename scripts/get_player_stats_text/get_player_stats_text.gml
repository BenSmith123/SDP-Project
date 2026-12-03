function get_player_stats_text()
{
	return @"
		Damage: "+string(round((store.game.attack/2) + store.game.accuracy)) +" ~ "+string(store.game.attack) +@"
		
		Attack: "+string(store.game.attack) +@"
		Accuracy: "+string(store.game.accuracy) +@"
		Defence: "+string(store.game.defence) +@"
		
		Health: "+string(store.game.max_hp) +@"
		
		Heal amount: "+string(store.game.heal_amount) +@"
		Heal time (sec): "+string(store.game.heal_time)
}