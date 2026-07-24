extends Node
class_name EventBus

@warning_ignore_start("unused_signal")
signal transition_triggered
signal dialogue_triggered(dialogue_line : DialogueLine)
signal hide_portrait_triggered
signal branching_triggered(dl : DialogueLine)
signal ending_triggered(ending_id : int)
signal sfx_triggered(sfx_name : String)
signal screenshake_triggered()

signal choice_chosen(jump_to: int, btn_index : int)
