
if no_reward { exit }

store.game.coins += 1
store.game.statistics.coins_collected += 1
part_particles_create(global.fx,x,y,global.pfx.coin_pickup,1)
	