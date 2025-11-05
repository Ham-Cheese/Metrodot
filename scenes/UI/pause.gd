extends CanvasLayer

@onready var player := get_tree().get_first_node_in_group('Player')

func _enter_tree() -> void:
	BgMusic.get_child(0).volume_db = BgMusic.volume - 10

func _exit_tree() -> void:
	BgMusic.get_child(0).volume_db = BgMusic.volume

func _on_continue_pressed() -> void:
	Global.paused = false
	queue_free()

func _on_controls_pressed() -> void:
	$Pause.hide()
	$Controls.show()

func _on_back_pressed() -> void:
	$Controls.hide()
	$Pause.show()

func _on_quit_pressed() -> void:
	#$"Pause/Center/Button Container/Quit".text = "Please don't leave"
	get_tree().quit()
