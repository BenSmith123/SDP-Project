function get_game_controls_text()
{
	return @"
	------------------ CONTROLS ------------------

	Movement = WASD or arrow keys
	Attack = Spacebar
	E = talk to NPC
	I = open inventory
	P = pause

	F1 = show all controls
	F9 = full screen
	Escape = close dialog
	"
}

function get_game_debug_controls_text()
{
	return @"

	--- DEBUG (dev builds) ---

	1 = toggle debug overlay
	2 = teleport player to cursor
	3 = give exp (to next level)
	4 = spawn mob at cursor
	5 = give 1000 coins
	6 = kill all mobs
	7 = mob overlay: main variables
	8 = mob overlay: detect distance
	0 = hard reset (delete save)

	R = reload map
	M = toggle mobile/desktop
	T = slow-mo
	K = next skin

	F2 = full room view
	F10 = previous map
	F11 = next map
	F12 = reboot game (keep save)
	Escape = save and quit
	"
}
