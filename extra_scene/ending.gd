extends Node2D
class_name ending_scene

@onready var rtlabel : RichTextLabel = $CanvasLayer/RichTextLabel
@onready var notifier : VisibleOnScreenNotifier2D = $CanvasLayer/RichTextLabel/VisibleOnScreenNotifier2D

signal credit_roll_finished
var scrolling_speed := 80
# Called every frame. 'delta' is the elapsed time since the previous frame.

func _ready() -> void:
	notifier.screen_exited.connect(on_screen_exited)
func _process(delta: float) -> void:
	
	rtlabel.position.y += -scrolling_speed * delta
	#print_debug(rtlabel.position.y)
	
	
func on_screen_exited() -> void:
	credit_roll_finished.emit()
