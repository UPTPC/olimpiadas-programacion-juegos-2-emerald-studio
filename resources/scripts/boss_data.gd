class_name BossData
extends Resource
## Configuracion de un Jefe Portero con 3 fases y variantes por mundo.

@export var boss_id: String = "boss_citadel"
@export var display_name: String = "Guardian de la Ciudadela"
@export var max_hp: int = 9
@export var phase_2_threshold: float = 0.66
@export var phase_3_threshold: float = 0.33
@export var move_speed_p1: float = 230.0
@export var move_speed_p2: float = 310.0
@export var move_speed_p3: float = 390.0
@export var jump_velocity: float = -560.0
@export var counter_chance_p1: float = 0.35
@export var counter_chance_p2: float = 0.60
@export var counter_chance_p3: float = 0.80
@export var shield_cooldown_p2: float = 4.5
@export var slam_cooldown_p3: float = 3.8
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)
@export var orb_burst_count_p3: int = 3
