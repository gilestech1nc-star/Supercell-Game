extends SceneTree

func _initialize() -> void:
	for kind in ["emerson", "diamond", "echo", "sentinel"]:
		var packed: PackedScene = load("res://assets/models/" + kind + ".glb")
		var root: Node3D = packed.instantiate()
		var meshes := root.find_children("*", "MeshInstance3D", true, false)
		print(kind, " meshes=", meshes.size())
		for mesh_node in meshes:
			var mesh_instance: MeshInstance3D = mesh_node
			print("  ", mesh_instance.name, " mesh=", mesh_instance.mesh != null)
		root.queue_free()
	quit()
