extends Node
## Smoke test real ejecutado dentro del SceneTree con todos los Autoloads activos.
## Instancia y valida todos los recursos .tres y escenas .tscn (incluyendo _ready).

const SCENES_TO_CHECK: Array[String] = [
	"res://scenes/ui/splash.tscn",
	"res://scenes/ui/main_menu.tscn",
	"res://scenes/ui/level_select.tscn",
	"res://scenes/ui/versus_setup.tscn",
	"res://scenes/ui/help_panel.tscn",
	"res://scenes/ui/settings_panel.tscn",
	"res://scenes/ui/credits.tscn",
	"res://scenes/ball/ball.tscn",
	"res://scenes/actors/shooter.tscn",
	"res://scenes/actors/goalie.tscn",
	"res://scenes/actors/boss_goalie.tscn",
	"res://scenes/actors/enemies/turret_bouncer.tscn",
	"res://scenes/actors/enemies/patrol_drone.tscn",
	"res://scenes/actors/enemies/mobile_shield.tscn",
	"res://scenes/levels/level_base.tscn",
	"res://scenes/levels/test_gym.tscn",
	"res://scenes/levels/campaign/level_01_citadel.tscn",
	"res://scenes/levels/campaign/level_02_forge.tscn",
	"res://scenes/levels/campaign/level_03_nexus.tscn",
	"res://scenes/levels/versus/arena_01_citadel.tscn",
	"res://scenes/levels/versus/arena_02_forge.tscn",
	"res://scenes/levels/versus/arena_03_nexus.tscn",
]

const RESOURCES_TO_CHECK: Array[String] = [
	"res://resources/default_shot_params.tres",
	"res://resources/palettes/emerald_citadel.tres",
	"res://resources/palettes/cobalt_forge.tres",
	"res://resources/palettes/crimson_nexus.tres",
	"res://resources/bosses/boss_citadel.tres",
	"res://resources/bosses/boss_forge.tres",
	"res://resources/bosses/boss_nexus.tres",
	"res://resources/levels/lvl_01_citadel.tres",
	"res://resources/levels/lvl_02_forge.tres",
	"res://resources/levels/lvl_03_nexus.tres",
	"res://resources/levels/arena_01_citadel.tres",
	"res://resources/levels/arena_02_forge.tres",
	"res://resources/levels/arena_03_nexus.tres",
]

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	var errors: int = 0
	# Verificar SaveManager persistencia basica
	SaveManager.unlocked_level_index = maxi(SaveManager.unlocked_level_index, 0)
	SaveManager.save_data()
	SaveManager.load_data()

	for res_path in RESOURCES_TO_CHECK:
		var r := ResourceLoader.load(res_path)
		if r == null:
			push_error("SMOKE_TEST FAIL: Recurso nulo -> " + res_path)
			errors += 1
		else:
			print("OK RES: ", res_path)

	for sc_path in SCENES_TO_CHECK:
		var ps := ResourceLoader.load(sc_path) as PackedScene
		if ps == null:
			push_error("SMOKE_TEST FAIL: PackedScene nulo -> " + sc_path)
			errors += 1
			continue
		var inst := ps.instantiate()
		if inst == null:
			push_error("SMOKE_TEST FAIL: No instancio -> " + sc_path)
			errors += 1
			continue
		add_child(inst)
		await get_tree().process_frame
		inst.queue_free()
		await get_tree().process_frame
		print("OK SCENE: ", sc_path)

	if errors == 0:
		print("SMOKE_TEST PASSED: %d recursos y %d escenas ejecutados con Autoloads sin errores." % [RESOURCES_TO_CHECK.size(), SCENES_TO_CHECK.size()])
		get_tree().quit(0)
	else:
		push_error("SMOKE_TEST FAILED con %d errores." % errors)
		get_tree().quit(1)
