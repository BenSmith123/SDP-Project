///@description game controls & save on os_pause

store_mirror_sync() // W2a mirror - remove in W3

// save once when tabbed out / backgrounded - os_is_paused() stays true for the whole pause,
// and a synchronous file write every frame tanks the framerate
var paused = os_is_paused()
if (paused && !was_paused) { save_game() }
was_paused = paused

global_game_controls()
