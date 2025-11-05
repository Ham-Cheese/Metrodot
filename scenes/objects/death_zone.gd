extends Area2D

func _on_body_entered(body: Node2D) -> void:
	print('collision:'+body.name)
	print(body)
	if body.name == "Player":
		body.trigger_death()
