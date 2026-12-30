extends Node3D

const GAME_SCENE: PackedScene = preload("res://Game/scenes/main.tscn")
var failures := 0

func _ready() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var game := GAME_SCENE.instantiate()
	add_child(game)
	await _wait_physics(90)
	var player := game.get_node("Emerson_Player") as CharacterBody3D
	_test("floor_landing", player.global_position.y > 0.72 and player.global_position.y < 1.15, player.global_position)
	_test("floor_stable", player.is_on_floor(), player.global_position)

	# Solid building at (13, -27): approach its west face.
	player.global_position = Vector3(7.2, 0.92, -27.0)
	player.velocity = Vector3.ZERO
	game.set("move_vector", Vector2(1.0, 0.0))
	await _wait_physics(75)
	game.set("move_vector", Vector2.ZERO)
	var building_pos := player.global_position
	_test("building_blocks_player", building_pos.x < 9.25 and building_pos.x > 8.0, building_pos)

	# Kiosk collision proxy at (-4.5, -17), approach from the south.
	player.global_position = Vector3(-4.5, 0.92, -13.0)
	player.velocity = Vector3.ZERO
	game.set("move_vector", Vector2(0.0, -1.0))
	await _wait_physics(65)
	game.set("move_vector", Vector2.ZERO)
	var kiosk_pos := player.global_position
	_test("kiosk_blocks_player", kiosk_pos.z > -15.9 and kiosk_pos.z < -13.4, kiosk_pos)

	# Planter collision proxy at (-3, -12), approach from the south.
	player.global_position = Vector3(-3.0, 0.92, -8.5)
	player.velocity = Vector3.ZERO
	game.set("move_vector", Vector2(0.0, -1.0))
	await _wait_physics(65)
	game.set("move_vector", Vector2.ZERO)
	var planter_pos := player.global_position
	_test("planter_blocks_player", planter_pos.z > -11.25 and planter_pos.z < -9.0, planter_pos)

	# Diagonal movement against building should preserve tangential movement.
	player.global_position = Vector3(8.8, 0.92, -27.0)
	player.velocity = Vector3.ZERO
	game.set("move_vector", Vector2(1.0, 0.65))
	await _wait_physics(55)
	game.set("move_vector", Vector2.ZERO)
	var slide_pos := player.global_position
	_test("wall_slide", slide_pos.x < 9.3 and slide_pos.z > -25.2, slide_pos)

	# West/east street boundary at x=21.4.
	player.global_position = Vector3(19.0, 0.92, 2.0)
	player.velocity = Vector3.ZERO
	game.set("move_vector", Vector2(1.0, 0.0))
	await _wait_physics(90)
	game.set("move_vector", Vector2.ZERO)
	var boundary_pos := player.global_position
	_test("street_boundary_blocks_player", boundary_pos.x < 21.05 and boundary_pos.x > 19.5, boundary_pos)

	var fps_total := 0.0
	var fps_min := 100000.0
	for frame_index in range(300):
		await get_tree().process_frame
		var fps := float(Engine.get_frames_per_second())
		fps_total += fps
		fps_min = minf(fps_min, fps)
	var node_count := _count_nodes(game)
	var physics_bodies := _count_physics_bodies(game)
	var draw_calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	print("PERFORMANCE: frames=300 fps_avg=%.2f fps_min=%.2f draw_calls_last_frame=%d objects=%d physics_bodies=%d renderer=%s" % [fps_total / 300.0, fps_min, draw_calls, node_count, physics_bodies, RenderingServer.get_video_adapter_name()])
	print("COLLISION_RESULT: %s failures=%d" % ["PASS" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)

func _wait_physics(count: int) -> void:
	for i in range(count):
		await get_tree().physics_frame

func _test(test_name: String, passed: bool, position: Vector3) -> void:
	print("%s: %s position=(%.3f, %.3f, %.3f)" % [test_name, "PASS" if passed else "FAIL", position.x, position.y, position.z])
	if not passed:
		failures += 1

func _count_nodes(root: Node) -> int:
	var count := 1
	for child in root.get_children():
		count += _count_nodes(child)
	return count

func _count_physics_bodies(root: Node) -> int:
	var count := 1 if root is PhysicsBody3D else 0
	for child in root.get_children():
		count += _count_physics_bodies(child)
	return count
