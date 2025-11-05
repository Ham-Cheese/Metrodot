extends Entity

var active := false
var speed := Global.enemy_parameters['drone']['speed']
signal detonate(pos: Vector2)
@onready var player = get_tree().get_first_node_in_group('Player')

func _ready():
	health = Global.enemy_parameters.drone['health']

func _process(_delta):
	if active and not Global.paused:
		var direction = (player.position - position).normalized()
		velocity = direction * speed
		move_and_slide()

func _on_player_detection_area_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		active = true

func _on_player_detection_area_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		active = false


func _on_collision_detection_area_body_entered(body: Node2D) -> void:
	if body != self:
		detonate.emit(global_position)
		queue_free()
		if 'get_sprites' in body:
			body.hit(Global.enemy_parameters['drone']['damage'], body.get_sprites())

func trigger_death():
	detonate.emit(global_position)
	queue_free()
