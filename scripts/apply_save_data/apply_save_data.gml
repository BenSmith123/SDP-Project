///@description - load: restores saved keys into the store, only writing keys the current store has (version safety)
function apply_save_data(data)
{
	migrate_save_data(data) // pre-W3b layouts (scripts/Store)

	var store_names = struct_get_names(data)

	for (var i = 0; i < array_length(store_names); i++)
	{
		var store_name = store_names[i]
		if !struct_exists(store, store_name) { continue }

		var saved   = data[$ store_name]
		var current = store[$ store_name]
		if !is_struct(saved) || !is_struct(current) { continue }

		var keys = struct_get_names(current)

		for (var j = 0; j < array_length(keys); j++)
		{
			var key = keys[j]
			if !struct_exists(saved, key) { continue }

			// a struct that defaults to empty is a dynamic map (game.quests: id -> state) - there are
			// no default keys to merge by, so take the saved one whole
			if (is_struct(current[$ key]) && is_struct(saved[$ key]) && struct_names_count(current[$ key]) == 0)
			{
				current[$ key] = saved[$ key]
			}
			// merge sub-structs key-by-key so a field added since the save was written keeps its
			// initialise_store default instead of being wiped by the older save's copy
			else if (is_struct(current[$ key]) && is_struct(saved[$ key]))
			{
				var sub_current = current[$ key]
				var sub_saved   = saved[$ key]
				var sub_keys    = struct_get_names(sub_current)

				for (var k = 0; k < array_length(sub_keys); k++)
				{
					if struct_exists(sub_saved, sub_keys[k])
					{
						sub_current[$ sub_keys[k]] = sub_saved[$ sub_keys[k]]
					}
				}
			}
			else
			{
				current[$ key] = saved[$ key]
			}
		}
	}
}
