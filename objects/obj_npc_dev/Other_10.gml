
if (store.game.level < 30) { exit }

// store.game.level = 50
store.game.max_hp = 5000
store.game.attack = 1200
store.game.walk_speed = 6
store.game.jump = 14
			
level_up()
			
display_banner_message("HAVE FUN!")

instance_destroy()
