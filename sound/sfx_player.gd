extends AudioStreamPlayer

var wake_up := preload("res://sound/freesound_community-sitting-on-bed-97752 (mp3cut.net).mp3")
var knock_door := preload("res://sound/soundreality-door-knocking-175163.mp3")

func _ready() -> void:
	SignalBus.sfx_triggered.connect(on_sfx_triggered)
	
func on_sfx_triggered(sfx_name : String) -> void:
	match sfx_name:
		"wake_up":
			stream = wake_up
			play()
		"knock_door":
			stream = knock_door
			play()
		
