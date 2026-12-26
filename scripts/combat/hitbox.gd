class_name Hitbox2D
extends Area2D
## Area de golpeo desacoplada. Detecta Hurtbox2D en la capa 10 (bit 512 = hurtboxes)
## tanto al entrar como de forma continua si el jugador permanece dentro de un peligro/laser.

signal landed_hit(hurtbox: Hurtbox2D)

const HURTBOX_LAYER: int = 512

@export var damage: int = 1
@export var team: String = "enemy"
@export var hit_type: String = "hazard"
@export var knockback_force: float = 280.0
@export var stun_duration: float = 0.0
@export var active: bool = true

func _ready() -> void:
	collision_layer = 0
	collision_mask = HURTBOX_LAYER
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)

func _physics_process(_delta: float) -> void:
	if not active:
		return
	# Detecta dano continuo (ej. quedarse dentro de un laser cuando se enciende o al acabar i-frames)
	for area in get_overlapping_areas():
		_try_hit(area)

func _on_area_entered(area: Area2D) -> void:
	if not active:
		return
	_try_hit(area)

func _try_hit(area: Area2D) -> void:
	if not (area is Hurtbox2D):
		return
	var hb := area as Hurtbox2D
	if hb.team == team:
		return
	# Los enemigos y peligros nunca deben activar interruptores del jugador
	if hb.team == "mechanism" and team in ["enemy", "hazard", "goalie"]:
		return
	# Las trampas y enemigos solo danan jugadores (no se danan entre si)
	if team in ["enemy", "hazard"] and hb.team == "enemy":
		return
	var dir: Vector2 = (hb.global_position - global_position).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.UP
	var kb := Vector2(signf(dir.x) if absf(dir.x) > 0.1 else 0.0, -0.55).normalized() * knockback_force
	var info := DamageInfo.create(damage, kb, team, hit_type, stun_duration, global_position)
	if hb.receive_damage(info):
		landed_hit.emit(hb)
