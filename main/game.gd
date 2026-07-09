extends Node2D

@onready var ui : UI = $CanvasLayer/UI
@onready var dialogue_manager : DialogueManager = $DialogueManager
@onready var database : DialogueDatabase = $DialogueDatabase
@onready var transition : TransitionScene = $CanvasLayer/TransitionScene
@onready var camera : CameraShake = $CameraShake
@onready var sfx_player : AudioStreamPlayer = $SfxPlayer
@onready var bgm : AudioStreamPlayer = $BGM

var ending_1 := preload("res://extra_scene/ending_1.tscn")
var ending_2 := preload ("res://extra_scene/ending_2.tscn")

func _input(event: InputEvent) -> void:
	if event.is_action("ui_cancel"):
		get_tree().reload_current_scene()
	if event.is_action_pressed("advance"):
		#print_debug("wait_for_transition: %s" % dialogue_manager.wait_for_transition)
		if dialogue_manager.current_id <= database.last_id:	
			if camera.is_shaking:
				camera.stop_shaking()
			if sfx_player.playing:
				sfx_player.playing = false
			if dialogue_manager.wait_for_transition:
				if not transition.is_playing:
					start_transition()
			elif dialogue_manager.wait_for_choice :
				if not ui.choicebox_is_opened:
					ui.show_choice()
			elif not ui.text_animation_is_playing():
				if not dialogue_manager.is_last():
					dialogue_manager.advance()
					ui.start_text_animation()
				else:
					bgm.playing = false
			else:
				ui.stop_text_animation()
			
func _ready() -> void:
	#Dialogue start here...
	dialogue_manager.get_dialogue_line = database.get_dialogue_line as Callable
	dialogue_manager.advance()
	ui.start_text_animation()

func start_transition() -> void:
	transition.start()
	
	#call advance() during transition but start animation
	#after the transition ends
	var callable : Callable = func() -> void:
		dialogue_manager.advance()
		ui.set_visible_characters(0)
		
	transition.call_during_transition = callable
	
	await transition.transition_finished
	
	ui.start_text_animation()
	
	dialogue_manager.wait_for_transition = false

func _on_ui_choice_chosen(index : int, jump_to: int) -> void:
	
	ui.stop_text_animation()
	dialogue_manager.jump_to(jump_to)
	dialogue_manager.wait_for_choice = false
	dialogue_manager.advance()
	ui.start_text_animation()
