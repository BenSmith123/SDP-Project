
function bank_deposit()
{
	if (store.game.coins == 0) { exit }
	
	store.game.coins_stored += store.game.coins
	log_player_message($"Deposited ${number_format_commas(store.game.coins)}")
	store.game.coins = 0
}

function bank_withdraw()
{
	if (store.game.coins_stored == 0) { exit }
	
	store.game.coins += store.game.coins_stored
	log_player_message($"Withdrew ${number_format_commas(store.game.coins_stored)}")
	store.game.coins_stored = 0
}
