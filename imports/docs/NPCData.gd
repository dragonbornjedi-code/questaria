extends Resource
class_name NPCData
## Data resource for NPCs - 20 category specialists + Ignavarro the Dragon Guide

@export var npc_id: String = ""
@export var display_name: String = ""
@export var title: String = ""  # e.g. "The Literacy Sage"
@export var category: String = ""  # Category code (L, M, S, etc.) or "GUIDE" for Ignavarro
@export var personality: String = ""
@export var greeting: String = ""
@export var test_intro: String = ""  # What they say when giving a test
@export var hint_dialogue: String = ""  # What they say when giving a hint
@export var encouragement: String = ""
@export var celebration: String = ""
@export var model_path: String = ""  # Path to 3D model
@export var portrait_path: String = ""  # Path to portrait image
@export var voice_style: String = ""  # For TTS variation


## Create NPC from dictionary
static func from_dict(data: Dictionary) -> NPCData:
	var npc := NPCData.new()
	npc.npc_id = data.get("npc_id", "")
	npc.display_name = data.get("display_name", "")
	npc.title = data.get("title", "")
	npc.category = data.get("category", "")
	npc.personality = data.get("personality", "")
	npc.greeting = data.get("greeting", "")
	npc.test_intro = data.get("test_intro", "")
	npc.hint_dialogue = data.get("hint_dialogue", "")
	npc.encouragement = data.get("encouragement", "")
	npc.celebration = data.get("celebration", "")
	npc.model_path = data.get("model_path", "")
	npc.portrait_path = data.get("portrait_path", "")
	npc.voice_style = data.get("voice_style", "")
	return npc
