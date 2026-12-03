
event_inherited()

label = "Secondary"

// no secondary equip
if store.game.equip_item_id_secondary == -1
{
	disabled = true
	exit
}

item_details = get_item(store.game.equip_item_id_secondary)

