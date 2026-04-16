extends CharacterBody3D
class_name CompanionDigit

## Digit - The Math Robot Helper
## Helps with counting and math problems
## Abilities: counting, calculations, number games

signal companion_spoke(message: String)
signal problem_posed(problem: String, answer: int)
signal answer_checked(correct: bool)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Digit"
@export var companion_type: String = "Math Robot"
@export var evolution_level: int = 1
@export var max_evolution: int = 3
@export var specialty: String = "Mathematics"

@export_group("Math Abilities")
@export var max_number: int = 100
@export var difficulty_level: int = 1
@export var problem_types: Array[String] = ["addition", "subtraction", "counting"]

@export_group("Following")
@export var follow_speed: float = 4.0
@export var follow_distance: float = 2.5

var player: CharacterBody3D
var is_following: bool = true
var current_problem: Dictionary = {}
var correct_answers: int = 0
var total_problems: int = 0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var display: MeshInstance3D = $NumberDisplay
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var particles: GPUParticles3D = $MathParticles

func _ready() -> void:
	add_to_group("companions")
	add_to_group("math_helpers")
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("[CompanionDigit] No player found in group 'player'")
	
	# Connect to quest events for math help
	if QuestManager:
		QuestManager.quest_accepted.connect(_on_quest_accepted)
	
	print("[CompanionDigit] %s the %s is ready!" % [companion_name, companion_type])

func _physics_process(delta: float) -> void:
	if not player or not is_following:
		return
	
	# Follow player with robot-like precision
	var direction := player.global_position - global_position
	var distance := direction.length()
	
	if distance > follow_distance:
		direction = direction.normalized()
		velocity = direction * follow_speed
		move_and_slide()

func _on_quest_accepted(quest_id: String) -> void:
	var quest = QuestManager.get_quest(quest_id)
	if quest and quest.category == "M":
		companion_spoke("Math quest detected! I can help with calculations!")
		offer_math_assistance()

func offer_math_assistance() -> void:
	if difficulty_level <= 2:
		pose_simple_problem()
	else:
		pose_advanced_problem()

func pose_simple_problem() -> void:
	var problem_type := problem_types[randi() % problem_types.size()]
	var problem: String
	var answer: int
	
	match problem_type:
		"addition":
			var a := randi() % 20 + 1
			var b := randi() % 20 + 1
			problem = "%d + %d = ?" % [a, b]
			answer = a + b
		"subtraction":
			var a := randi() % 20 + 10
			var b := randi() % 10 + 1
			problem = "%d - %d = ?" % [a, b]
			answer = a - b
		"counting":
			var count := randi() % 15 + 5
			problem = "Count to %d" % count
			answer = count
	
	current_problem = {"text": problem, "answer": answer, "type": problem_type}
	problem_posed.emit(problem, answer)
	companion_spoke("Let's solve this: %s" % problem)
	display_number(answer)

func pose_advanced_problem() -> void:
	var problem_type := problem_types[randi() % problem_types.size()]
	var problem: String
	var answer: int
	
	match problem_type:
		"addition":
			var a := randi() % 50 + 20
			var b := randi() % 50 + 20
			problem = "%d + %d = ?" % [a, b]
			answer = a + b
		"subtraction":
			var a := randi() % 100 + 50
			var b := randi() % 30 + 10
			problem = "%d - %d = ?" % [a, b]
			answer = a - b
		"counting":
			var count := randi() % 30 + 20
			var step := randi() % 5 + 2
			problem = "Count by %s to %d" % [step, count]
			answer = count
	
	current_problem = {"text": problem, "answer": answer, "type": problem_type}
	problem_posed.emit(problem, answer)
	companion_spoke("Challenge: %s" % problem)
	display_number(answer)

func check_answer(player_answer: int) -> void:
	if current_problem.is_empty():
		return
	
	var correct := player_answer == current_problem.answer
	answer_checked.emit(correct)
	total_problems += 1
	
	if correct:
		correct_answers += 1
		companion_spoke("Correct! Great job!")
		play_celebration_effect()
	else:
		companion_spoke("Not quite. The answer was %d. Let's try another!" % current_problem.answer)
		play_hint_effect()
	
	# Check for evolution
	if correct_answers >= 5 * evolution_level:
		try_evolve()

func display_number(number: int) -> void:
	if not display:
		return
	
	# Create visual number display
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.CYAN
	display.material_override = material
	
	# Animate number appearing
	var tween := create_tween()
	tween.tween_property(display, "scale", Vector3.ONE * 1.2, 0.3)
	tween.tween_property(display, "scale", Vector3.ONE, 0.2)

func play_celebration_effect() -> void:
	particles.emitting = true
	play_animation("celebrate")
	play_sound("correct_answer")
	
	# Show checkmark effect
	var checkmark := preload("res://effects/checkmark.tscn").instantiate()
	add_child(checkmark)
	await get_tree().create_timer(2.0).timeout
	checkmark.queue_free()

func play_hint_effect() -> void:
	play_animation("hint")
	play_sound("hint")
	
	# Show question mark effect
	var question_mark := preload("res://effects/question_mark.tscn").instantiate()
	add_child(question_mark)
	await get_tree().create_timer(2.0).timeout
	question_mark.queue_free()

func can_evolve() -> bool:
	return evolution_level < max_evolution

func try_evolve() -> void:
	if not can_evolve():
		return
	
	evolution_level += 1
	companion_spoke("Upgrading! Math circuits enhanced! Level %d!" % evolution_level)
	
	# Unlock new abilities
	match evolution_level:
		2:
			problem_types.append("multiplication")
			max_number = 200
		3:
			problem_types.append("division")
			max_number = 500
	
	evolution_ready.emit()
	play_evolution_effect()

func play_evolution_effect() -> void:
	particles.emitting = true
	play_animation("evolve")
	play_sound("evolve")
	
	# Visual upgrade effect
	var flash := ColorRect.new()
	flash.color = Color.YELLOW
	flash.size = Vector2(10, 10)
	flash.position = Vector2(-5, -5)
	add_child(flash)
	
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 1.0)
	await tween.finished
	flash.queue_free()

func get_accuracy() -> float:
	if total_problems == 0:
		return 0.0
	return float(correct_answers) / float(total_problems)

func play_animation(anim_name: String) -> void:
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func play_sound(sound_name: String) -> void:
	if audio_player:
		var sound_path := "res://audio/companion/" + sound_name + ".ogg"
		if FileAccess.file_exists(sound_path):
			audio_player.stream = load(sound_path)
			audio_player.play()

func interact() -> void:
	companion_spoke("Hello! I'm %s, your math helper!" % companion_name)
	
	if current_problem.is_empty():
		offer_math_assistance()
	else:
		companion_spoke("Current problem: %s" % current_problem.text)

func provide_hint() -> void:
	if not current_problem.is_empty():
		match current_problem.type:
			"addition", "subtraction":
				companion_spoke("Try using your fingers or counting blocks!")
			"counting":
				companion_spoke("Count slowly and point to each number!")
		play_hint_effect()
