class_name Hurtbox2D
extends Area2D
## Area receptora de dano con soporte de invulnerabilidad temporal (i-frames).
## Se ubica en la capa fisica dedicada 10 (bit 512 = hurtboxes).

signal damaged(info: DamageInfo)

const HURTBOX_LAYER: int = 512

@export var team: String = "shooter"
@export var invulnerable: bool = false

func _ready() -> void:
	collision_layer = HURTBOX_LAYER
	collision_mask = 0
	monitorable = true
	monitoring = false

func receive_damage(info: DamageInfo) -> bool:
	if invulnerable:
		return false
	if info.source_team == team:
		return false
	damaged.emit(info)
	return true
