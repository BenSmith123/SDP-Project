///@description - save: the part of the store that is serialised (all of it - no transient block yet)
function build_save_data()
{
	return {
		game:     store.game,
		meta:     store.meta,
		settings: store.settings,
		stats:    store.stats
	}
}
