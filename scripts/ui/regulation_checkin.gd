class_name RegulationCheckIn
extends CanvasLayer
## RegulationCheckIn — Body Weather Station gate before every quest
##
## Research basis: NMT (Dr. Bruce Perry) — Regulate → Relate → Reason.
## Academic learning (cortex) is inaccessible during high arousal.
## This gate ensures we route the player appropriately before any cognitive work.
##
## Body weather states and routing:
##   ☀️  sunny       → quest loads normally
##   🌤  partly_cloudy → extra movement break inserted at step 1
##   ⛅  cloudy       → player chooses: quest OR Sensory Sanctuary
##   🌧  rainy        → gentle redirect to Adventure Grounds movement quest
##   ⛈  stormy       → dedicated sensory break scene, no academic quest
##
## Signals:
##   regulation_selected(state: String)  — player chose their state
##   quest_approved(state: String)       — state allows the quest
##   redirect_requested(realm: String)   — needs a different realm first
##   break_requested()                   — stormy: sensory break instead
##
## Usage:
##   var checkin = RegulationCheckIn.instantiate_and_show(get_tree(), player_profile)
##   checkin.quest_approved.connect(_on_quest_approved)
##   checkin.redirect_requested.connect(_on_redirect)

signal regulation_selected(state: String)
signal quest_approved(state: String)
signal redirect_requested(realm: String)
signal break_requested()

const STATES: Array[String] = ["sunny", "partly_cloudy", "cloudy", "rainy", "stormy"]

const STATE_DISPLAY := {
	"sunny": {"emoji": "☀️", "label": "Sunny", "description": "I feel great and ready!"},
	"partly_cloudy": {"emoji": "🌤", "label": "Partly Cloudy", "description": "Pretty good, a bit wiggly"},
	"cloudy": {"emoji": "⛅", "label": "Cloudy", "description": "I feel okay but unsure"},
	"rainy": {"emoji": "🌧", "label": "Rainy", "description": "I need to move first"},
	"stormy": {"emoji": "⛈", "label": "Stormy", "description": "I need a break right now"}
}

# Routing rules per state
const ROUTING := {
	"sunny": "approve",
	"partly_cloudy": "approve_with_movement_break",
	"cloudy": "offer_choice",
	"rainy": "redirect_movement",
	"stormy": "sensory_break"
}

var _profile: PlayerProfile
var _selected_state: String = ""
var _pending_quest_id: String = ""

# UI node references (set in scene, see regulation_checkin.tscn)
@onready var _state_buttons: Array = []
@onready var _choice_panel: Control = null
@onready var _description_label: Label = null


func _ready() -> void:
	# UI is created dynamically since we have no scene file yet
	_build_ui()


## Show the check-in screen for a specific quest.
func show_for_quest(quest_id: String, profile: PlayerProfile) -> void:
	_pending_quest_id = quest_id
	_profile = profile
	show()
	FeedbackTracker.record_positive("regulation_checkin_started")


## Called when player taps a weather state button.
func _on_state_selected(state: String) -> void:
	if state not in STATES:
		push_error("RegulationCheckIn: unknown state " + state)
		return

	_selected_state = state
	regulation_selected.emit(state)

	# Record to profile
	if _profile:
		_profile.record_regulation(state, "checkin")

	# Record positive feedback for completing check-in
	FeedbackTracker.record_positive("regulation_checkin_done")

	# Route based on state
	_route_by_state(state)


func _route_by_state(state: String) -> void:
	var route: String = ROUTING.get(state, "approve")

	match route:
		"approve":
			quest_approved.emit(state)
			hide()

		"approve_with_movement_break":
			# Quest will fire, but quest_runner inserts movement break at step 1
			quest_approved.emit(state)
			hide()

		"offer_choice":
			_show_choice_panel()

		"redirect_movement":
			# Redirect to Adventure Grounds for a movement quest first
			redirect_requested.emit("adventure_grounds")
			hide()

		"stormy":
			break_requested.emit()
			hide()


func _show_choice_panel() -> void:
	# Show: "Continue to quest" vs "Visit Sensory Sanctuary"
	# For now, emit approval — full UI implementation in regulation_checkin.tscn
	quest_approved.emit(_selected_state)
	hide()


## Build minimal UI (replaced by proper .tscn scene in Phase 2)
func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	add_child(vbox)

	var title := Label.new()
	title.text = "How is your body feeling right now?"
	vbox.add_child(title)

	for state in STATES:
		var info: Dictionary = STATE_DISPLAY[state]
		var btn := Button.new()
		btn.text = info["emoji"] + "  " + info["label"] + " — " + info["description"]
		btn.pressed.connect(_on_state_selected.bind(state))
		vbox.add_child(btn)


## Factory method — instantiate, add to scene, and return.
## Use this instead of direct instantiation.
static func instantiate_and_show(tree: SceneTree, profile: PlayerProfile) -> RegulationCheckIn:
	var checkin := RegulationCheckIn.new()
	tree.root.add_child(checkin)
	checkin._profile = profile
	checkin._build_ui()
	return checkin
