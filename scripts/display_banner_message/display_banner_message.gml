/// @desc queue a message on the top-of-screen banner (obj_message_banner). "#" = newline
/// @param message {String}
function display_banner_message(message)
{
	if (!instance_exists(obj_message_banner))
	{
		instance_create(x, y, obj_message_banner)
	}

	obj_message_banner.message_que += 1
	obj_message_banner.text[obj_message_banner.message_que] = message
}


function level_up_display_message()
{
	if store.game.level == 5
	{
	    display_banner_message("Congratulations on reaching level 5#[+100 coins]")
	    store.game.coins += 100
		store.game.statistics.coins_collected += 100
	}

	if store.game.level == 6
	{
	    display_banner_message("Once you are level 10 you may#pick a class")
	}

	if store.game.level == 9
	{
	    display_banner_message("Next time you level up you may#pick a class")
	}

	if store.game.level == 20
	{
	    display_banner_message("Your stats will be assigned automatically.#You can still customize them")
	}
}
