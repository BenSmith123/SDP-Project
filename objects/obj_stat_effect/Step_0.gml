// the target took its stat_mods with it (death, room change) - nothing left to undo
if !instance_exists(effect_target) { instance_destroy() }
