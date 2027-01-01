class_name AudioManager
extends Node
## Original synthesized music, ambience and SFX. No third-party audio.

var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var sfx_players: Array = []
var sfx_index := 0
var current_music := ""
var music_volume := 0.8
var sfx_volume := 0.9

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.finished.connect(_on_music_finished)
	ambience_player = AudioStreamPlayer.new()
	add_child(ambience_player)
	ambience_player.finished.connect(_on_ambience_finished)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	_apply_volumes()

func set_volumes(music: float, sfx: float) -> void:
	music_volume = clamp(music, 0.0, 1.0)
	sfx_volume = clamp(sfx, 0.0, 1.0)
	_apply_volumes()

func _apply_volumes() -> void:
	if music_player:
		music_player.volume_db = linear_to_db(max(music_volume, 0.001)) - 6.0
		ambience_player.volume_db = linear_to_db(max(music_volume, 0.001)) - 14.0

func _on_ambience_finished() -> void:
	if ambience_player.stream != null:
		ambience_player.play()

func _on_music_finished() -> void:
	if current_music != "":
		music_player.play()

func play_music(track: String) -> void:
	if track == current_music and music_player.playing:
		return
	var path := "res://assets/audio/" + track + ".wav"
	if ResourceLoader.exists(path):
		current_music = track
		music_player.stream = load(path)
		music_player.play()

func play_ambience(track: String) -> void:
	var path := "res://assets/audio/" + track + ".wav"
	if ResourceLoader.exists(path):
		ambience_player.stream = load(path)
		ambience_player.play()

func stop_ambience() -> void:
	ambience_player.stop()
	ambience_player.stream = null

func sfx(sound: String, vol_scale: float = 1.0) -> void:
	var path := "res://assets/audio/" + sound + ".wav"
	if not ResourceLoader.exists(path):
		return
	var p: AudioStreamPlayer = sfx_players[sfx_index]
	sfx_index = (sfx_index + 1) % sfx_players.size()
	p.stream = load(path)
	p.volume_db = linear_to_db(max(sfx_volume * vol_scale, 0.001))
	p.play()
