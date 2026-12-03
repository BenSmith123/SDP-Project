///@description wipes progress (game + stats), keeps meta + settings, and restarts
function reset_game()
{
	var meta = store.meta
	var settings = store.settings

	initialise_store()
	store.meta = meta
	store.settings = settings
	store_mirror_seed() // W2a mirror - remove in W3

	// write_save_file, not save_game - the live player's position must not survive the reset
	write_save_file()

	global.skip_save = true // the restart's room-end save would write the live state over the fresh file
	game_restart()
}
