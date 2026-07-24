extends Node2D

@onready var portrait : AnimatedSprite2D = $Portrait
@onready var bg : Sprite2D = $Background

var previous_speaker : String

func _ready() -> void:
	SignalBus.dialogue_triggered.connect(on_dialogue_changed)
	SignalBus.hide_portrait_triggered.connect(hide_portrait)
func hide_portrait() -> void:
	portrait.visible = false
func on_dialogue_changed(dialogue_line: DialogueLine) -> void:
	portrait.visible = true
	
	
	if dialogue_line.expression: 
		portrait.animation = dialogue_line.speaker + "_" + dialogue_line.expression.to_lower()
	else: portrait.animation = dialogue_line.speaker
	#print(dialogue_line.speaker + "_" + dialogue_line.expression.to_lower())
	#print(portrait.animation)
	if previous_speaker != dialogue_line.speaker:
		var duration := 0.25
		var slide_xoffset := -35
		
		#slide in effect
		var tween := get_tree().create_tween()
		tween.tween_property(portrait, "position:x", portrait.position.x, duration).from(portrait.position.x + slide_xoffset)
		tween.parallel().tween_property(portrait, "modulate:a", 1, duration).from(0)
	
	previous_speaker = dialogue_line.speaker
	
