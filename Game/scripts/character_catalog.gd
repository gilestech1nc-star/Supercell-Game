class_name CharacterCatalog
extends RefCounted

const CHARACTER_SCENES: Dictionary = {
	"emerson": preload("res://Assets/ThirdParty/Characters/GameReady/Emerson.fbx"),
	"diamond": preload("res://Assets/ThirdParty/Characters/GameReady/Diamond.fbx"),
	"lawrencia": preload("res://Assets/ThirdParty/Characters/GameReady/Lawrencia.fbx"),
	"mary_ann": preload("res://Assets/ThirdParty/Characters/GameReady/Mary-Ann.fbx"),
	"tony": preload("res://Assets/ThirdParty/Characters/GameReady/Tony.fbx"),
	"patrick": preload("res://Assets/ThirdParty/Characters/GameReady/Patrick.fbx"),
	"patrice": preload("res://Assets/ThirdParty/Characters/GameReady/Patrice.fbx"),
	"hubert": preload("res://Assets/ThirdParty/Characters/GameReady/Hubert.fbx"),
	"harrison": preload("res://Assets/ThirdParty/Characters/GameReady/Harrison.fbx")
}

static func instantiate_character(character_id: String) -> Node3D:
	var character_scene := CHARACTER_SCENES.get(character_id) as PackedScene
	if character_scene == null:
		push_error("SUPERCELL character ID is not registered: " + character_id)
		return null
	return character_scene.instantiate() as Node3D
