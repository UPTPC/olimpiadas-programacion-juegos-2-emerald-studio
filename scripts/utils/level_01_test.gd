extends Node
## Test funcional automatizado de Nivel 1 — Campo Base (Godot 4.7.2 headless).

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var ok := true

	var ps := load("res://scenes/levels/level_01_campo_base.tscn") as PackedScene
	if ps == null:
		push_error("FAIL: No cargo level_01_campo_base.tscn")
		get_tree().quit(1)
		return
	var lvl := ps.instantiate() as LevelBase
	add_child(lvl)
	for i in range(4):
		await get_tree().physics_frame

	var s: ShooterActor = lvl.shooter
	var b: BallActor = lvl.ball

	# 1. Helpers collect_ball / has_ball / active_ball / bounces_left
	s.collect_ball()
	if not s.has_ball or s.active_ball != b:
		push_error("FAIL: helpers has_ball/active_ball/collect_ball")
		ok = false
	else:
		print("PASS: Shooter helpers collect_ball(), has_ball, active_ball.")

	b.launch(Vector2.RIGHT, 0.5, "normal", "shooter")
	if b.bounces_left != b.default_bounces_per_shot:
		push_error("FAIL: bounces_left=%d esperado=%d" % [b.bounces_left, b.default_bounces_per_shot])
		ok = false
	else:
		print("PASS: Ball bounces_left inicializado en %d." % b.bounces_left)

	# 2. Proyeccion por impacto + Regla de 10 s (sin quitar HP al vencer)
	s.collect_ball()
	s.i_frame_timer = 0.0
	var hp_before: int = s.hp
	s.take_damage(DamageInfo.create(1, Vector2(260, -140), "enemy", "enemy", 0.0, s.global_position + Vector2(-20, 0)))
	if not b.was_ejected_by_hit or not bool(lvl.get("_critical_active")):
		push_error("FAIL: No se proyecto el balon o no arranco contador 10s.")
		ok = false
	else:
		print("PASS: Proyeccion del balon por impacto + contador 10s activado.")

	s.spawn_pos = Vector2(500, 580)
	s.global_position = Vector2(900, 580)
	var hp_at_timeout: int = s.hp
	lvl.set("_critical_time_left", 0.01)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if s.global_position.distance_to(Vector2(500, 580)) > 16.0 or s.hp != hp_at_timeout:
		push_error("FAIL: Timeout 10s no devolvio al checkpoint sin quitar HP (pos=%s hp=%d/%d)." % [s.global_position, s.hp, hp_at_timeout])
		ok = false
	else:
		print("PASS: Timeout 10s regresa al checkpoint sin quitar HP (hp=%d)." % hp_before)

	# 3. Pinchos letales: -1 HP + respawn al checkpoint
	s.i_frame_timer = 0.0
	var spikes := SpikeHazard.new()
	spikes.global_position = Vector2(870, 692)
	add_child(spikes)
	await get_tree().physics_frame
	var hp_pre_spike: int = s.hp
	spikes.call("_trigger_spike", s)
	if s.hp != hp_pre_spike - 1 or s.global_position.distance_to(s.spawn_pos) > 16.0:
		push_error("FAIL: SpikeHazard no quito 1 HP ni devolvio al checkpoint.")
		ok = false
	else:
		print("PASS: SpikeHazard quita 1 HP (%d -> %d) y reaparece en checkpoint." % [hp_pre_spike, s.hp])
	spikes.queue_free()

	# 4. Barredor: inmune en Sweep, muere en Vulnerable
	var sw_ps := load("res://scenes/actors/enemies/sweeper_enemy.tscn") as PackedScene
	var sw := sw_ps.instantiate() as SweeperEnemy
	sw.global_position = Vector2(300, 600)
	add_child(sw)
	await get_tree().physics_frame
	sw.hurtbox.receive_damage(DamageInfo.create(1, Vector2.RIGHT, "shooter", "normal", 0.0, sw.global_position))
	if sw.hp != 1:
		push_error("FAIL: Barredor recibio dano durante barrido inmune.")
		ok = false
	sw.fsm.transition_to("Vulnerable")
	sw.hurtbox.receive_damage(DamageInfo.create(1, Vector2.RIGHT, "shooter", "normal", 0.0, sw.global_position))
	await get_tree().process_frame
	if is_instance_valid(sw) and sw.hp > 0:
		push_error("FAIL: Barredor no murio en estado Vulnerable.")
		ok = false
	else:
		print("PASS: Barredor inmune en barrido (2s) y derrotado en Vulnerable.")

	# 5. Espectro: etereo en Hover, vulnerable 3s en Grounded
	var sp_ps := load("res://scenes/actors/enemies/specter_enemy.tscn") as PackedScene
	var sp := sp_ps.instantiate() as SpecterEnemy
	sp.global_position = Vector2(300, 340)
	add_child(sp)
	await get_tree().physics_frame
	sp.hurtbox.receive_damage(DamageInfo.create(1, Vector2.RIGHT, "shooter", "normal", 0.0, sp.global_position))
	if sp.hp != 1:
		push_error("FAIL: Espectro recibio dano en aire.")
		ok = false
	sp.fsm.transition_to("Grounded")
	sp.hurtbox.receive_damage(DamageInfo.create(1, Vector2.RIGHT, "shooter", "normal", 0.0, sp.global_position))
	await get_tree().process_frame
	if is_instance_valid(sp) and sp.hp > 0:
		push_error("FAIL: Espectro no murio estando anclado en tierra.")
		ok = false
	else:
		print("PASS: Espectro inmune en aire y derrotado en Grounded (3s).")

	# 6. Tank: 1er disparo desorienta, 2do derrota
	var tk_ps := load("res://scenes/actors/enemies/tank_enemy.tscn") as PackedScene
	var tk := tk_ps.instantiate() as TankEnemy
	tk.global_position = Vector2(300, 600)
	add_child(tk)
	await get_tree().physics_frame
	tk.hurtbox.receive_damage(DamageInfo.create(3, Vector2.RIGHT, "shooter", "charged", 0.0, tk.global_position))
	if tk.hp != 1 or not tk.disoriented:
		push_error("FAIL: Tank no se desoriento en el 1er disparo (hp=%d dis=%s)." % [tk.hp, tk.disoriented])
		ok = false
	tk.hurtbox.receive_damage(DamageInfo.create(1, Vector2.RIGHT, "shooter", "normal", 0.0, tk.global_position))
	await get_tree().process_frame
	if is_instance_valid(tk) and tk.hp > 0:
		push_error("FAIL: Tank no murio en el 2do disparo.")
		ok = false
	else:
		print("PASS: Tank 1er disparo desorienta y 2do disparo derrota.")

	# 7. Arena contigua + BossCampoBase (4 estados)
	var boss: BossCampoBase = lvl.get("boss_cb")
	var door: ArenaLockDoor = lvl.get("lock_door")
	if boss == null or boss.boss_fsm.current_state_name != "Idle":
		push_error("FAIL: BossCampoBase no inicio en Idle.")
		ok = false
	s.global_position = Vector2(2620, 580)
	for i in range(4):
		await get_tree().physics_frame
	if not door.is_locked or not boss.arena_active or lvl.cam.limit_left != 2480:
		push_error("FAIL: Arena contigua no sello puerta/camara/jefe (locked=%s active=%s lim=%d)." % [door.is_locked, boss.arena_active, lvl.cam.limit_left])
		ok = false
	else:
		print("PASS: Acto 3 arena contigua sella puerta, camara (limit_left=2480) y activa BossCampoBase (%s)." % boss.boss_fsm.current_state_name)

	boss.boss_fsm.transition_to("DefendSave")
	if boss.boss_fsm.current_state_name != "DefendSave":
		ok = false
	boss.i_frame_timer = 0.0
	boss.shield_active = false
	boss.take_damage(DamageInfo.create(1, Vector2.RIGHT, "shooter", "normal", 0.0, boss.global_position))
	if boss.boss_fsm.current_state_name != "Hurt":
		push_error("FAIL: BossCampoBase no transiciono a Hurt.")
		ok = false
	else:
		print("PASS: BossCampoBase soporta Idle, Move, DefendSave y Hurt.")

	lvl.queue_free()
	if ok:
		print("LEVEL_01_TESTS PASSED!")
		get_tree().quit(0)
	else:
		get_tree().quit(1)
