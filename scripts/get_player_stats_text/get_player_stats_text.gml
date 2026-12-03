/// @description short summary of the live stats (obj_player_stats_text) - the full breakdown is obj_dialog_stats
function get_player_stats_text()
{
	var current = get_player_stats()
	var damage_min = round(current.damage / 2)
	var tune = global.tuning.player

	return $"Damage: {damage_min} ~ {round(current.damage)} (crit {stats_format("crit", current.crit)})" +
		$"
Defence: {round(current.defence)}" +
		$"
Health: {round(current.hp)}" +
		$"
Speed: {stats_format("move_speed", current.move_speed)}  Jump: {stats_format("jump", current.jump)}" +
		$"
Heal: {tune.heal_amount} every {tune.heal_time}s"
}
