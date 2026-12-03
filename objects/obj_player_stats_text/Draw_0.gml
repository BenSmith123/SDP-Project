
scr_text_1()

draw_set_halign(fa_center)

	//Level "+string(store.game.level) +@"
	//Experience: "+string(store.game.experience) +string("/")+string(store.game.max_exp) +@"
	//HP: " +string(store.game.max_hp) +@"
	
var text = get_player_stats_text()

draw_text(x,y,text)
