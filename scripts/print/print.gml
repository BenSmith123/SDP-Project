/// @desc show_debug_message of every argument joined - dev/local builds only
function print()
{
	if !is_local { exit }

	var str = ""
	for (var i = 0; i < argument_count; i++)
	{
		str += string(argument[i])
	}

	show_debug_message(str)
}
