
// NB: keep ALL depths (and the room layer depths that interleave with them:
// Instances -5000, Blocks 0, backgrounds 100..500) within roughly +/-16000.
// Beyond that the DirectX11 (Windows) depth clip culls the instances - Deployables
// lost its whole GUI/HUD/menu stack when these were scaled to -20000.
// Values are SDP's original ObjectDepth ones so the draw order is unchanged.
enum Depth
{
	Controller = -10100, // debug text
	PauseMenu = -10060,
	OverlayScreen = -10050, // map transition, player dead, banners
	HUDItem = -10010,
	HUD = -10000,
	DamageText = -6000,
	Clouds = -5900,
	Effect = -5800,
	Projectile = -5500,
	Player = -5000,
	LevelUpEffect = -4900, // sparks behind player only
	Coin = -4600,
	Item = -4500,
	SpeechBubble = -4310,
	NPC = -4300,
	Ladder = -4010,
	Mob = -4000,
	Block = 0
}
