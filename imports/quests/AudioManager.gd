extends Node
## AudioManager - Handles all game audio with pooling and crossfade
## Autoload singleton
##
## EASTER EGG SOUNDS: Level ups rotate through nostalgic game sounds!
## - Mario 1-Up
## - Minecraft Level Up
## - Zelda Item Get
## - Sonic Ring Collect
## - Pokemon Level Up
## - Legend of Zelda Secret

const SFX_POOL_SIZE := 16
const MUSIC_FADE_TIME := 1.0

@onready var music_player := AudioStreamPlayer.new()
@onready var sfx_pool: Array[AudioStreamPlayer] = []
@onready var sfx_3d_pool: Array[AudioStreamPlayer3D] = []

var current_music := ""
var music_volume := 0.8
var sfx_volume := 1.0

## Preloaded audio (add paths as needed)
var music_tracks := {}
var sfx_sounds := {}
var voice_lines := {}

## Easter Egg: Rotating level up sounds from classic games
var level_up_sounds := [
	"levelup_mario",      # Mario 1-Up "ba-ding!"
	"levelup_minecraft",  # Minecraft XP orb pickup
	"levelup_zelda",      # Zelda item fanfare
	"levelup_sonic",      # Sonic ring collect
	"levelup_pokemon",    # Pokemon level up jingle
	"levelup_secret",     # Zelda secret discovery
]
var current_level_up_index := 0

## Quest complete sounds (also rotate)
var quest_complete_sounds := [
	"quest_complete",     # Default fanfare
	"quest_mario_star",   # Mario star power
	"quest_zelda_chest",  # Zelda chest open
	"quest_sonic_goal",   # Sonic stage clear
]
var current_quest_index := 0


func _ready() -> void:
	# Create music player
	music_player.bus = "Music"
	add_child(music_player)

	# Create 2D SFX pool
	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		sfx_pool.append(player)

	# Create 3D SFX pool
	for i in range(SFX_POOL_SIZE / 2):
		var player := AudioStreamPlayer3D.new()
		player.bus = "SFX"
		add_child(player)
		sfx_3d_pool.append(player)

	# Connect to events
	EventBus.music_requested.connect(play_music)
	EventBus.sfx_requested.connect(_on_sfx_requested)

	# Connect to game signals for auto-play
	if GameManager:
		GameManager.level_up.connect(_on_level_up)
		GameManager.xp_changed.connect(_on_xp_changed)
		GameManager.gold_changed.connect(_on_gold_changed)

	if QuestManager:
		QuestManager.quest_accepted.connect(_on_quest_accepted)
		QuestManager.quest_completed.connect(_on_quest_completed)

	# Load audio libraries
	_load_audio_libraries()


func _load_audio_libraries() -> void:
	# Audio directories - support both locations
	var music_dirs := ["res://assets/audio/music/", "res://audio/music/"]
	var sfx_dirs := ["res://assets/audio/sfx/", "res://audio/sfx/"]
	var voice_base := "res://assets/audio/voice/"

	# Load music from all directories
	for music_dir in music_dirs:
		_load_audio_from_dir(music_dir, music_tracks, [".ogg", ".mp3", ".wav", ".m4a"])

	# Load SFX from all directories
	for sfx_dir in sfx_dirs:
		_load_audio_from_dir(sfx_dir, sfx_sounds, [".ogg", ".mp3", ".wav", ".m4a"])

	# Load voice lines (organized by NPC)
	_load_voice_lines(voice_base)

	print("[AudioManager] Loaded %d music tracks, %d SFX, %d voice lines" % [
		music_tracks.size(), sfx_sounds.size(), voice_lines.size()
	])


## Load audio files from a directory
func _load_audio_from_dir(dir_path: String, target_dict: Dictionary, extensions: Array) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return

	var dir := DirAccess.open(dir_path)
	if not dir:
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		for ext in extensions:
			if file_name.ends_with(ext):
				var audio_name := file_name.get_basename()
				var audio_path := dir_path + file_name
				target_dict[audio_name] = load(audio_path)
				break
		file_name = dir.get_next()


## Load voice lines organized by NPC
func _load_voice_lines(base_path: String) -> void:
	if not DirAccess.dir_exists_absolute(base_path):
		return

	var base_dir := DirAccess.open(base_path)
	if not base_dir:
		return

	base_dir.list_dir_begin()
	var npc_folder := base_dir.get_next()
	while npc_folder != "":
		if base_dir.current_is_dir() and not npc_folder.begins_with("."):
			var npc_path := base_path + npc_folder + "/"
			var npc_dir := DirAccess.open(npc_path)
			if npc_dir:
				npc_dir.list_dir_begin()
				var voice_file := npc_dir.get_next()
				while voice_file != "":
					if voice_file.ends_with(".m4a") or voice_file.ends_with(".mp3") or voice_file.ends_with(".ogg") or voice_file.ends_with(".wav"):
						var voice_name := "%s/%s" % [npc_folder, voice_file.get_basename()]
						voice_lines[voice_name] = load(npc_path + voice_file)
					voice_file = npc_dir.get_next()
		npc_folder = base_dir.get_next()


## Play music with crossfade
func play_music(track_name: String, fade_time: float = MUSIC_FADE_TIME) -> void:
	if track_name == current_music:
		return

	if not track_name in music_tracks:
		push_warning("[AudioManager] Music track not found: %s" % track_name)
		return

	current_music = track_name

	# Crossfade
	var tween := create_tween()
	tween.tween_property(music_player, "volume_db", -40.0, fade_time)
	await tween.finished

	music_player.stream = music_tracks[track_name]
	music_player.play()

	tween = create_tween()
	tween.tween_property(music_player, "volume_db", linear_to_db(music_volume), fade_time)


## Stop music with fade
func stop_music(fade_time: float = MUSIC_FADE_TIME) -> void:
	var tween := create_tween()
	tween.tween_property(music_player, "volume_db", -40.0, fade_time)
	await tween.finished
	music_player.stop()
	current_music = ""


## Play 2D sound effect
func play_sfx(sfx_name: String, pitch_variance: float = 0.1) -> void:
	if not sfx_name in sfx_sounds:
		push_warning("[AudioManager] SFX not found: %s" % sfx_name)
		return

	# Find available player
	for player in sfx_pool:
		if not player.playing:
			player.stream = sfx_sounds[sfx_name]
			player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
			player.volume_db = linear_to_db(sfx_volume)
			player.play()
			return

	# All busy, use first one
	sfx_pool[0].stream = sfx_sounds[sfx_name]
	sfx_pool[0].pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	sfx_pool[0].play()


## Play 3D positioned sound effect
func play_sfx_3d(sfx_name: String, position: Vector3, pitch_variance: float = 0.1) -> void:
	if not sfx_name in sfx_sounds:
		push_warning("[AudioManager] SFX not found: %s" % sfx_name)
		return

	# Find available player
	for player in sfx_3d_pool:
		if not player.playing:
			player.stream = sfx_sounds[sfx_name]
			player.global_position = position
			player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
			player.volume_db = linear_to_db(sfx_volume)
			player.play()
			return

	# Create temporary player for overflow
	var temp_player := AudioStreamPlayer3D.new()
	temp_player.stream = sfx_sounds[sfx_name]
	temp_player.global_position = position
	temp_player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	temp_player.bus = "SFX"
	temp_player.autoplay = true
	get_tree().current_scene.add_child(temp_player)
	temp_player.finished.connect(func(): temp_player.queue_free())


## Event handler for SFX requests
func _on_sfx_requested(sfx_name: String, position: Variant) -> void:
	if position is Vector3:
		play_sfx_3d(sfx_name, position)
	else:
		play_sfx(sfx_name)


## Volume control
func set_music_volume(volume: float) -> void:
	music_volume = clampf(volume, 0.0, 1.0)
	music_player.volume_db = linear_to_db(music_volume)


func set_sfx_volume(volume: float) -> void:
	sfx_volume = clampf(volume, 0.0, 1.0)


## Utility
func linear_to_db(linear: float) -> float:
	if linear <= 0:
		return -80.0
	return 20.0 * log(linear) / log(10.0)


## Game event handlers
func _on_level_up(_new_level: int) -> void:
	# EASTER EGG: Rotate through nostalgic game sounds!
	var sound_name: String = level_up_sounds[current_level_up_index]

	# Try to play the Easter egg sound, fall back to default if not found
	if sound_name in sfx_sounds:
		play_sfx(sound_name)
		print("[AudioManager] Level up sound: %s (Easter egg #%d)" % [sound_name, current_level_up_index + 1])
	else:
		# Fallback to default
		play_sfx("level_up")

	# Rotate to next sound
	current_level_up_index = (current_level_up_index + 1) % level_up_sounds.size()


func _on_xp_changed(_new_xp: int, _level: int) -> void:
	play_sfx("xp_gain")


func _on_gold_changed(_new_amount: int) -> void:
	# Random coin sounds for variety
	var coin_sounds: Array[String] = ["gold_coin", "coin_mario", "coin_sonic"]
	var sound: String = coin_sounds[randi() % coin_sounds.size()]
	if sound in sfx_sounds:
		play_sfx(sound)
	else:
		play_sfx("gold_coin")


func _on_quest_accepted(_quest_id: String) -> void:
	play_sfx("quest_accept")


func _on_quest_completed(_quest_id: String, _rewards: Dictionary) -> void:
	# EASTER EGG: Rotate through quest complete sounds!
	var sound_name: String = quest_complete_sounds[current_quest_index]

	if sound_name in sfx_sounds:
		play_sfx(sound_name)
		print("[AudioManager] Quest complete sound: %s" % sound_name)
	else:
		play_sfx("quest_complete")

	# Rotate to next sound
	current_quest_index = (current_quest_index + 1) % quest_complete_sounds.size()


## Play a random sound from a category
func play_random_sfx(category: String) -> void:
	var matching := []
	for sfx_name in sfx_sounds.keys():
		if sfx_name.begins_with(category):
			matching.append(sfx_name)

	if matching.size() > 0:
		play_sfx(matching[randi() % matching.size()])


## Get what the next level up sound will be (for UI hints)
func get_next_levelup_sound_name() -> String:
	return level_up_sounds[current_level_up_index]
