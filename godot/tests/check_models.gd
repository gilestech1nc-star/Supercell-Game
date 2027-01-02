extends SceneTree

func _initialize() -> void:
	for kind in ["emerson", "diamond", "echo", "sentinel"]:
		var packed: PackedScene = load("res://assets/models/" + kind + ".glb")
		var root: Node3D = packed.instantiate()
		var meshes := root.find_children("*", "MeshInstance3D", true, false)
		var skeletons := root.find_children("*", "Skeleton3D", true, false)
		var players := root.find_children("*", "AnimationPlayer", true, false)
		print(kind, " meshes=", meshes.size(), " skeletons=", skeletons.size(), " animations=", players.size())
		for mesh_node in meshes:
			var mesh_instance: MeshInstance3D = mesh_node
			print("  ", mesh_instance.name, " mesh=", mesh_instance.mesh != null)
		for player_node in players:
			var player_anim: AnimationPlayer = player_node
			print("  animation names=", player_anim.get_animation_list())
		root.queue_free()
	quit()
