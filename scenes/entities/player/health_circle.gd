extends Sprite2D

@onready var player = get_tree().get_first_node_in_group('Player')

func _ready():
	material.set_shader_parameter('alpha',0.0)
	material.set_shader_parameter('progress',1.0)

func _process(delta):
	if Input.is_action_just_pressed("health"):
		var tween = create_tween()
		tween.tween_property(self, 'material:shader_parameter/alpha', 1.0, 0.1)
	if Input.is_action_just_released("health"):
		var tween = create_tween()
		tween.tween_property(self, 'material:shader_parameter/alpha', 0.0, 0.4)
		

func update(value):
	var tween = create_tween()
	if not Input.is_action_pressed("health"):
		tween.tween_property(self, 'material:shader_parameter/alpha', 1.0, 0.1)
	tween.tween_property(self, 'material:shader_parameter/progress', value / 100.0, 0.2)
	if not Input.is_action_pressed("health"):
		tween.tween_property(self, 'material:shader_parameter/alpha', 0.0, 0.4)
