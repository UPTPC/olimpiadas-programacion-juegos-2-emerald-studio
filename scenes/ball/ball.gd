class_name BallActor
extends CharacterBody2D
## Balon central de Goalie Simulator - Smaragdus.
## Triple funcion: ataque, activacion de mecanismos y movilidad (Ball Hop / Recall).

signal shot_launched(shot_type: String, owner_team: String)
signal bounced(pos: Vector2, normal: Vector2)
signal recalled

@export var shot_params: ShotParams
@export var radius: float = 13.0
@export var default_bounces_per_shot: int = 5

var is_held: bool = false
var holder: Node2D = null
var is_recalling: bool = false
var recall_target: Node2D = null
var owner_player: Node2D = null
var bounces_left: int = 0
var was_ejected_by_hit: bool = false

var shot_type: String = "normal"   # "normal", "charged", "curve", "counter", "ejected"
var owner_team: String = "shooter" # "shooter", "goalie", "neutral"
var hostile_to_team: String = ""   # "" cuando no dana jugadores
var damage: int = 1
var spin_dir: float = 1.0
var trail_points: PackedVector2Array = PackedVector2Array()
var glow_color: Color = Color(0.17, 0.90, 0.61, 1.0)
var power_ratio: float = 0.0
var safe_origin: Vector2 = Vector2.ZERO
var _ignore_pickup_timer: float = 0.0
var _pulse: float = 0.0

func _ready() -> void:
	add_to_group("ball")
	if shot_params == null:
		shot_params = load("res://resources/default_shot_params.tres") as ShotParams
	safe_origin = global_position

func attach_to(actor: Node2D) -> void:
	is_held = true
	is_recalling = false
	holder = actor
	owner_player = actor
	recall_target = null
	velocity = Vector2.ZERO
	hostile_to_team = ""
	bounces_left = 0
	was_ejected_by_hit = false
	power_ratio = 0.0
	trail_points.clear()

func detach() -> void:
	is_held = false
	holder = null

func eject_from_hit(direction: Vector2, speed: float = 680.0) -> void:
	## Proyeccion del balon cuando el jugador recibe un impacto enemigo/proyectil.
	var dir := direction.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2(-1.0, -0.5).normalized()
	else:
		dir = Vector2(dir.x, minf(dir.y, -0.35)).normalized()
	is_held = false
	is_recalling = false
	holder = null
	recall_target = null
	shot_type = "ejected"
	owner_team = "neutral"
	hostile_to_team = ""
	was_ejected_by_hit = true
	bounces_left = 3
	power_ratio = 0.6
	glow_color = Color(1.0, 0.42, 0.25, 1.0)
	velocity = dir * speed
	_ignore_pickup_timer = 0.35
	GameFeel.spawn_ring(get_parent(), global_position, glow_color, 48.0, 0.22)
	GameFeel.spawn_burst(get_parent(), global_position, glow_color, 12, 240.0, 3.6)

func launch(direction: Vector2, charge_ratio: float, kind: String, team_name: String) -> void:
	var dir := direction.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT
	is_held = false
	is_recalling = false
	holder = null
	shot_type = kind
	owner_team = team_name
	power_ratio = clampf(charge_ratio, 0.0, 1.0)
	bounces_left = default_bounces_per_shot
	was_ejected_by_hit = false
	_ignore_pickup_timer = 0.14
	spin_dir = -signf(dir.x) if absf(dir.x) > 0.1 else 1.0

	match kind:
		"charged":
			var spd: float = lerpf(shot_params.min_shot_speed, shot_params.max_shot_speed, power_ratio)
			velocity = dir * spd
			damage = 2 if power_ratio < 0.9 else 3
			glow_color = Color(0.96, 0.84, 0.44, 1.0)
			hostile_to_team = "goalie" if team_name == "shooter" else "shooter"
		"curve":
			velocity = dir * shot_params.curve_shot_speed
			damage = 2
			glow_color = Color(0.32, 0.88, 1.0, 1.0)
			hostile_to_team = "goalie" if team_name == "shooter" else "shooter"
		"counter":
			velocity = dir * shot_params.counter_shot_speed
			damage = 2
			glow_color = Color(0.95, 0.32, 0.42, 1.0)
			hostile_to_team = "shooter"
		_:
			var spd_n: float = lerpf(shot_params.min_shot_speed, shot_params.max_shot_speed * 0.82, power_ratio)
			velocity = dir * spd_n
			damage = 1
			glow_color = Color(0.17, 0.90, 0.61, 1.0)
			hostile_to_team = "goalie" if team_name == "shooter" else "shooter"

	shot_launched.emit(shot_type, owner_team)
	GameFeel.spawn_burst(get_parent(), global_position, glow_color, 10, 220.0, 3.2)

func deflect_as_counter(new_dir: Vector2, speed_bonus: float = 1.05) -> void:
	is_held = false
	is_recalling = false
	holder = null
	shot_type = "counter"
	owner_team = "goalie"
	hostile_to_team = "shooter"
	damage = 1
	power_ratio = 1.0
	glow_color = Color(0.95, 0.32, 0.42, 1.0)
	velocity = new_dir.normalized() * (shot_params.counter_shot_speed * speed_bonus)
	_ignore_pickup_timer = 0.14
	GameFeel.spawn_ring(get_parent(), global_position, glow_color, 52.0, 0.22)
	GameFeel.spawn_burst(get_parent(), global_position, glow_color, 14, 280.0, 4.0)

func start_recall(target: Node2D) -> void:
	if target == null:
		return
	is_held = false
	holder = null
	is_recalling = true
	recall_target = target
	hostile_to_team = ""
	was_ejected_by_hit = false
	shot_type = "normal"
	glow_color = Color(0.17, 0.90, 0.61, 1.0)
	recalled.emit()

func apply_bounce_impulse(impulse: Vector2) -> void:
	is_held = false
	is_recalling = false
	holder = null
	velocity = impulse
	hostile_to_team = ""

func reset_to(pos: Vector2) -> void:
	is_held = false
	is_recalling = false
	holder = null
	velocity = Vector2.ZERO
	hostile_to_team = ""
	bounces_left = 0
	was_ejected_by_hit = false
	shot_type = "normal"
	glow_color = Color(0.17, 0.90, 0.61, 1.0)
	trail_points.clear()
	global_position = pos
	safe_origin = pos

func _physics_process(delta: float) -> void:
	_pulse += delta * 7.5
	_ignore_pickup_timer = maxf(0.0, _ignore_pickup_timer - delta)

	if is_held and is_instance_valid(holder):
		var face: float = 1.0
		if "facing" in holder:
			face = float(holder.get("facing"))
		global_position = holder.global_position + Vector2(face * 24.0, -4.0)
		velocity = Vector2.ZERO
		queue_redraw()
		return

	if is_recalling and is_instance_valid(recall_target):
		var target_pos: Vector2 = recall_target.global_position + Vector2(0, -6.0)
		var to_target: Vector2 = target_pos - global_position
		if to_target.length() < 34.0:
			attach_to(recall_target)
			return
		global_position += to_target.normalized() * shot_params.recall_speed * delta
		_push_trail()
		queue_redraw()
		return

	# Gravedad adaptable y efecto Magnus en tiros con curva
	var grav_scale: float = 1.0
	if shot_type == "charged":
		grav_scale = shot_params.charged_gravity_scale
	elif shot_type == "curve":
		grav_scale = shot_params.curve_gravity_scale
		velocity.y += sin(_pulse) * shot_params.curve_magnus_accel * delta * spin_dir
	elif shot_type == "counter":
		grav_scale = 0.25

	velocity.y += shot_params.ball_gravity * grav_scale * delta
	if velocity.length() > shot_params.max_speed:
		velocity = velocity.normalized() * shot_params.max_speed

	var motion: Vector2 = velocity * delta
	var collision := move_and_collide(motion)
	if collision != null:
		var normal: Vector2 = collision.get_normal()
		var collider: Object = collision.get_collider()
		if collider is Node and (collider as Node).is_in_group("bounce_pad"):
			velocity = (velocity.bounce(normal).normalized() * maxf(velocity.length(), 720.0))
			velocity.y = minf(velocity.y, -620.0)
		else:
			velocity = velocity.bounce(normal) * shot_params.bounce_restitution
			if absf(normal.y) > 0.7 and absf(velocity.y) < 110.0:
				velocity.y = 0.0
				velocity.x *= shot_params.floor_friction
		if velocity.length() > 140.0:
			AudioManager.play_sfx("bounce", 0.08, -4.0)
			GameFeel.spawn_burst(get_parent(), collision.get_position(), glow_color, 5, 130.0, 2.5)
			bounced.emit(collision.get_position(), normal)
		if bounces_left > 0:
			bounces_left -= 1
			if bounces_left <= 0:
				hostile_to_team = ""
				if shot_type != "ejected":
					shot_type = "normal"
					glow_color = Color(0.17, 0.90, 0.61, 1.0)
		if velocity.length() < 260.0 and shot_type != "normal" and shot_type != "ejected":
			shot_type = "normal"
			hostile_to_team = ""
			glow_color = Color(0.17, 0.90, 0.61, 1.0)

	# Verificar impacto con jugadores / enemigos / interruptores
	_check_proximity_hits()

	# Anti-softlock: si cae fuera del mundo vuelve al origen seguro
	if global_position.y > 1400.0 or global_position.x < -600.0 or global_position.x > 4600.0:
		reset_to(safe_origin)

	_push_trail()
	queue_redraw()

func _check_proximity_hits() -> void:
	if _ignore_pickup_timer > 0.0 or velocity.length() < 180.0:
		return
	var space := get_world_2d().direct_space_state
	var params := PhysicsShapeQueryParameters2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius + 6.0
	params.shape = shape
	params.transform = Transform2D(0.0, global_position)
	params.collide_with_areas = true
	params.collide_with_bodies = false
	params.collision_mask = 0xFFFFFFFF
	var hits := space.intersect_shape(params, 8)
	for hit in hits:
		var area: Object = hit.get("collider")
		if area is Hurtbox2D:
			var hb := area as Hurtbox2D
			if hostile_to_team.is_empty():
				continue
			if hb.team == owner_team:
				continue
			if hb.team != hostile_to_team and hb.team != "enemy":
				continue
			var kb := Vector2(signf(velocity.x) if absf(velocity.x) > 10.0 else 1.0, -0.45).normalized() * (280.0 + power_ratio * 180.0)
			var stun: float = 0.65 if shot_type in ["charged", "counter"] else 0.0
			var info := DamageInfo.create(damage, kb, owner_team, shot_type, stun, global_position)
			if hb.receive_damage(info):
				velocity = -velocity * 0.55
				velocity.y = minf(velocity.y, -210.0)
				_ignore_pickup_timer = 0.2
				hostile_to_team = ""
				GameFeel.spawn_burst(get_parent(), global_position, glow_color, 12, 240.0, 3.6)
				return

func _push_trail() -> void:
	trail_points.append(global_position)
	if trail_points.size() > 14:
		trail_points.remove_at(0)

func _draw() -> void:
	# Estela en espacio local
	if trail_points.size() >= 2 and not is_held:
		for i in range(1, trail_points.size()):
			var u: float = float(i) / float(trail_points.size())
			var p0: Vector2 = to_local(trail_points[i - 1])
			var p1: Vector2 = to_local(trail_points[i])
			var c: Color = glow_color
			c.a = u * (0.65 if shot_type != "normal" else 0.35)
			draw_line(p0, p1, c, radius * 1.45 * u, true)

	# Halo exterior
	var halo_c: Color = glow_color
	halo_c.a = 0.28 + 0.12 * sin(_pulse)
	draw_circle(Vector2.ZERO, radius + 5.0 + power_ratio * 4.0, halo_c)

	# Esfera principal
	draw_circle(Vector2.ZERO, radius, Color(0.08, 0.12, 0.11, 1.0))
	draw_arc(Vector2.ZERO, radius - 1.0, 0.0, TAU, 24, glow_color, 2.8, true)

	# Nucleo geometrico tipo gema Smaragdus
	var rot: float = velocity.x * 0.008 + _pulse * 0.25
	var pts := PackedVector2Array()
	for i in range(4):
		var a: float = rot + float(i) * PI * 0.5
		pts.append(Vector2(cos(a), sin(a)) * (radius * 0.62))
	draw_colored_polygon(pts, glow_color.lerp(Color.WHITE, 0.35))
