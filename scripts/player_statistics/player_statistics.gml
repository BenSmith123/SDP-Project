
/// @description - returns an array of labels/values of player statistics
// not to be confused with stat points like attack/hp etc.
// this way the labels/values can be left/right aligned opposite each other
function get_player_statistics_data()
{
	return
	[
		{ label: "Mobs killed", value: store.game.statistics.mob_kills },
		{ label: "Mobs killed (since last death)", value: store.game.statistics.mob_kills_current },
		{ label: "Deaths", value: store.game.statistics.player_deaths },
		{ label: "Total coins collected", value: $"${store.game.statistics.coins_collected}" },
		{ label: "Coins lost (from death)", value: $"${store.game.statistics.coins_lost}" },
		{ label: "Total EXP", value: store.game.statistics.total_experience },
		{ label: "EXP lost (from death)", value: store.game.statistics.experience_lost },
		{ label: "Items picked up", value: store.game.statistics.total_items_picked_up },
		{ label: "Legendary items found", value: store.game.statistics.legendary_items_found },
	]
}


function draw_player_statistics_data(x_left, x_right, yy)
{
	var player_statistics_data = get_player_statistics_data()

	var row_y = yy

	for (var i = 0; i < array_length(player_statistics_data); i++)
	{
		var label = player_statistics_data[i].label
		var value = player_statistics_data[i].value

		font_style_normal(font_body_xsmall)
		draw_text_outline(x_left, row_y, label)

		draw_set_halign(fa_right)
		draw_text_outline(x_right, row_y, string(value))

		row_y += 24
	}
}


// one-line summary for the statistics NPC's speech bubble
function get_player_statistics_string()
{
	return string_join("#",
		$"Mob kills: {store.game.statistics.mob_kills}",
		$"Times died: {store.game.statistics.player_deaths}")
}
