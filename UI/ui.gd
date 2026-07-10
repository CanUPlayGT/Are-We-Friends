extends Control
class_name UI

var choicebox_is_opened : bool = false

@onready var typewriter_player : Typewriter = $Typewriter
@onready var label : Label = $DialogueBox/Panel/VBoxContainer/MarginContainer/Label
@onready var richtextlabel : RichTextLabel = $DialogueBox/Panel/VBoxContainer/MarginContainer2/RichTextLabel
@onready var button_container := $CenterContainer/VBoxContainer

func _ready() -> void:
	SignalBus.branching_triggered.connect(show_choice)
	
func show_choice(dl : DialogueLine) -> void:
	choicebox_is_opened = true
	#manually create 4 buttons to give each button an identifier
	#so that we can track which button is chosen later on
	create_choice(dl.option_1, dl.jump_to_1)
	create_choice(dl.option_2, dl.jump_to_2)
	create_choice(dl.option_3, dl.jump_to_3)
	create_choice(dl.option_4, dl.jump_to_4)
	
## dynamically create choice button if text is not empty
func create_choice(text : String, jump_to : int) -> void:
	if text != "":
		var button : Button = Button.new()
		button.text = text
		button.custom_minimum_size.x = 400
		button.custom_minimum_size.y = 40
		button.pressed.connect(on_button_pressed.bind(jump_to))
		button_container.add_child(button)

func on_button_pressed(jump_to: int) -> void:
	SignalBus.choice_chosen.emit(jump_to)
	choicebox_is_opened = false
	for child in button_container.get_children():
		button_container.remove_child(child)

func text_animation_is_playing() -> bool :
	return typewriter_player.is_playing()

func stop_text_animation() -> void:
	typewriter_player.stop()
	return 
	
func update_text(speaker : String, line : String) -> void:
	richtextlabel.text = line
	label.text = speaker
	
func set_visible_characters(visible_characters : int) -> void:
	#print("fired")
	richtextlabel.visible_characters = visible_characters

func start_text_animation() -> void:
	typewriter_player.start(richtextlabel)
	
