
if (store.game.level < 30) { exit }

store.stats.points_unspent += 100
level_up()

display_banner_message("HAVE FUN!")

instance_destroy()
