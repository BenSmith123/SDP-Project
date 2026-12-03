function vibrate()
{
	if !is_mobile() { exit }
	Vibrate(10, 255) // tested on iphone 14 - params are ignored
}