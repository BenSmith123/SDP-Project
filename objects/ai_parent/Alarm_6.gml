///@description fade in

if image_alpha == 1 { exit }

image_alpha += global.tuning.mob.fade_in_alpha_per_step
alarm[6] = 1