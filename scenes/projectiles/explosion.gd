extends AnimatedSprite2D

func _ready():
	$SFX.play()
	
func _on_animation_finished() -> void:
	queue_free()
