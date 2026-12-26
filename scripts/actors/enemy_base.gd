class_name EnemyBase
extends CharacterBody2D
## Base comun para los 3 enemigos menores: TurretBouncer, PatrolDrone y MobileShield.

@export var max_hp: int = 2
@export var accent_color: Color = Color(0.96, 0.28, 0.44, 1.0)

var hp: int = 2
var _flash: float = 0.0
var _t: float = 0.0

@onready var hurtbox: Hurtbox2D = $Hurtbox

func _ready() -> void:
	hp = max_hp
	if hurtbox != null:
		hurtbox.team = "enemy"
		hurtbox.damaged.connect(_on_damaged)

func _process(delta: float) -> void:
	_t += delta
	_flash = maxf(0.0, _flash - delta * 6.0)
	queue_redraw()

func _on_damaged(info: DamageInfo) -> void:
	hp -= info.amount
	_flash = 1.0
	AudioManager.play_sfx("hurt", 0.08, -3.0)
	GameFeel.spawn_burst(get_parent(), global_position, accent_color, 10, 220.0, 3.2)
	GameFeel.hitstop(get_tree(), 0.035)
	if hp <= 0:
		GameManager.register_enemy_defeated()
		AudioManager.play_sfx("enemy_down")
		GameFeel.spawn_ring(get_parent(), global_position, accent_color, 52.0, 0.25)
		queue_free()
