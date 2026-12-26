class_name DamageInfo
extends RefCounted
## Datos estructurados de impacto entre actores, balon, enemigos y trampas.

var amount: int = 1
var knockback: Vector2 = Vector2.ZERO
var source_team: String = "neutral" # "shooter", "goalie", "enemy", "hazard"
var hit_type: String = "normal"     # "normal", "charged", "curve", "counter", "hazard", "slam"
var stun_duration: float = 0.0
var impact_pos: Vector2 = Vector2.ZERO

static func create(amt: int, kb: Vector2, team: String, h_type: String = "normal", stun: float = 0.0, pos: Vector2 = Vector2.ZERO) -> DamageInfo:
	var d := DamageInfo.new()
	d.amount = amt
	d.knockback = kb
	d.source_team = team
	d.hit_type = h_type
	d.stun_duration = stun
	d.impact_pos = pos
	return d
