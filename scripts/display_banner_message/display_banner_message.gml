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

