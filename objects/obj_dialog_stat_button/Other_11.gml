
if disabled { exit }

switch (kind)
{
	case "plus":   stats_allocate(stat_key, 1) break
	case "minus":  stats_allocate(stat_key, -1) break
	case "respec": stats_respec() break
}
