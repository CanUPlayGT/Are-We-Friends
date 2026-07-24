extends Node
class_name DialogueManager

@export_file("*.csv", "*.json") var file_path : String
@export var current_id := 0

var dialogue_line : DialogueLine 

@onready var database := DialogueDatabase.new(file_path)

var ending_flags : Array
	
func _ready() -> void:
	SignalBus.choice_chosen.connect(_on_ui_choice_chosen)
	 
func _on_ui_choice_chosen(jump_to : int) -> void:
	_jump_to(jump_to)
	#print_debug(jump_to)
	advance()

func _jump_to(id : int) -> void:
	current_id = id
	
func advance() -> void:
	#if get_dialogue_line == null:
		#print_debug("Callable get_dialogue_line is null")
		#return
		
	
	if current_id > database.last_id:
		return
	
	#print_debugs("current_id: %s, last_id: %s" % [current_id, database.last_id])
	dialogue_line = database.get_dialogue_line(current_id)
	#print_debug(dialogue_line.line)
	current_id += 1
	
	_parse_event()

	

func _parse_event() -> void:
	var events := dialogue_line.event.split(" ", false)
	
	if !events:
		return
	
	for event in events:
		if event.contains("Skip="):
			var id := event.get_slice('"', 1) as int
			if id: _jump_to(id)
			advance()
			continue
		if event.contains("Flag="):
			var flag := event.get_slice('"', 1) 
			ending_flags.append(flag)
			continue
		if event.contains("SFX="):
			var sfx := event.get_slice('"', 1)
			SignalBus.sfx_triggered.emit(sfx)
			
			
		#print_debug(event, dialogue_line.id)
		match event:
			"[Dialogue]":
				SignalBus.dialogue_triggered.emit(dialogue_line)
				#print_debug("fired")
			"[Transition]":
				SignalBus.transition_triggered.emit()
			"[Branching]":
				SignalBus.branching_triggered.emit(dialogue_line)
			"[Hide_Portrait]":
				SignalBus.hide_portrait_triggered.emit()
			"[Get_Ending]":
				if ending_flags.count("Bad") == 3:
					_jump_to(87)
				else: _jump_to(78)
			"[Ending_1]":
				#reached end of dialogue
				_jump_to(999)
				
				SignalBus.ending_triggered.emit(0)
			"[Ending_2]":
				_jump_to(999)
				SignalBus.ending_triggered.emit(1)
			"[Screen_Shake]":
				SignalBus.screenshake_triggered.emit()
				

	
