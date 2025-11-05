extends CanvasLayer

func _enter_tree():
	Global.in_ui = true
	
func _exit_tree():
	Global.in_ui = false

func _on_play_pressed() -> void:
	Global.last_level = ''
	Global.enemy_data = {}
	get_tree().change_scene_to_file("res://scenes/levels/station.tscn")
	
func _on_controls_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/UI/controls.tscn")
	
func _on_quit_pressed() -> void:
	#$"Center/Button Container/Quit".text = "Don't leave"
	get_tree().quit()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/UI/home_page.tscn")
