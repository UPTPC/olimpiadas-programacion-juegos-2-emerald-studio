class_name ShotParams
extends Resource
## Parametros configurables del balon y de los tiros cargados/con efecto.

@export var min_shot_speed: float = 620.0
@export var max_shot_speed: float = 1180.0
@export var curve_shot_speed: float = 900.0
@export var counter_shot_speed: float = 980.0
@export var max_charge_time: float = 0.85
@export var ball_gravity: float = 680.0
@export var charged_gravity_scale: float = 0.38
@export var curve_gravity_scale: float = 0.22
@export var curve_magnus_accel: float = 420.0
@export var bounce_restitution: float = 0.84
@export var floor_friction: float = 0.92
@export var max_speed: float = 1350.0
@export var recall_speed: float = 1500.0
@export var recall_cooldown: float = 0.45
@export var ball_hop_velocity: float = -540.0
