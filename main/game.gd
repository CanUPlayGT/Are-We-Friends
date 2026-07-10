extends Node2D

@onready var ui : UI = $CanvasLayer/UI
@onready var dialogue_manager : DialogueManager = $DialogueManager
@onready var transition : TransitionScene = $CanvasLayer/TransitionScene
@onready var camera : CameraShake = $CameraShake
@onready var sfx_player : AudioStreamPlayer = $SfxPlayer
@onready var bgm : AudioStreamPlayer = $BGM

var ending_1 := preload("res://extra_scene/ending_1.tscn")
var ending_2 := preload ("res://extra_scene/ending_2.tscn")

var ending_is_shown := false

func _input(event: InputEvent) -> void:
	if event.is_action("ui_cancel"):
		get_tree().reload_current_scene()
	if event.is_action_pressed("advance"):
		if ui.text_animation_is_playing():
			ui.stop_text_animation()
			return
		if transition.is_playing:
			return
		if ui.choicebox_is_opened:
			return
		if ending_is_shown:
			return
		dialogue_manager.advance()
			
func _ready() -> void:
	SignalBus.dialogue_triggered.connect(on_dialogue_changed)
	SignalBus.transition_triggered.connect(start_transition)
	SignalBus.ending_triggered.connect(show_ending)
	
	#Dialogue start here...
	dialogue_manager.advance()

func on_dialogue_changed(dl : DialogueLine) -> void:
	ui.update_text(dl.speaker, dl.line)
	ui.start_text_animation()
	
	
func start_transition() -> void:
	transition.start()
	
	#call advance() during transition but start animation
	#after the transition ends
	var callable : Callable = func() -> void:
		dialogue_manager.advance()
		ui.stop_text_animation()
		ui.set_visible_characters(0)
	# BUG:
	# if there's an sfx event it will be played during the transition 
	# instead of after the transition. Counting on you future me ;)
	transition.call_during_transition = callable
	
	await transition.transition_finished
	
	ui.start_text_animation()

func _on_choice_chosen(jump_to: int) -> void:
	ui.stop_text_animation()
	dialogue_manager._jump_to(jump_to)
	dialogue_manager.advance()
	ui.start_text_animation()

func show_ending(ending_id : int) -> void:
	
	bgm.stream = load("res://sound/04-Michiko.mp3")
	bgm.play()
	
	var ed : Node
	match ending_id:
		0:
			ed = ending_1.instantiate()
		1:
			ed = ending_2.instantiate()
	if ed: add_child(ed)
	#print_debug(ed)
	ending_is_shown = true
	
	#fade in 
	var tween := get_tree().create_tween()
	tween.tween_property(ed, "modulate:a", 1, 1.5).from(0)
	tween.parallel().tween_property(ui, "modulate:a", 0, 1.5).from(1)
	
	await tween.finished
	ui.hide()
	
	#give error if the signal is somehow removed
	assert(ed.has_signal("credit_roll_finished"))
	@warning_ignore("unsafe_property_access")
	await ed.credit_roll_finished
	
	get_tree().reload_current_scene()
	
