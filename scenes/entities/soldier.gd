extends Entity

var x_direction := 1
var speed = Global.enemy_parameters['soldier']['speed']
var speed_modifier := 1
var attack := false
var player_direction = Vector2.ZERO
var on_ground = false
@onready var player = get_tree().get_first_node_in_group('Player')

func _ready():
	health = Global.enemy_parameters.soldier.health
	if not is_on_floor():
		velocity.y = 100

func _process(delta):
	if not Global.paused:
		if not is_on_floor():
			velocity.y += 980 * delta
		else:
			velocity.y = 0
		if health > 0:
			velocity.x = x_direction * speed * speed_modifier
			check_cliff()
			move_and_slide()
			check_player_distance()
			animate()

func animate():
	$Sprite2D.flip_h = x_direction < 0
	if attack:
		x_direction = 1 if player_direction.x > 0 else -1
		if abs(player_direction.x) < 0.4:
			$AnimationPlayer.current_animation = 'shoot_up' if player_direction.y < -0.5 else 'shoot_down'
		else:
			$AnimationPlayer.current_animation = 'shoot_right'
	else:
		$AnimationPlayer.current_animation = 'run' if x_direction else 'idle'

func check_player_distance():
	if position.distance_to(player.position) < 120:
		attack = true
		speed_modifier = 0
		player_direction = position.direction_to(player.position)
	else:
		attack = false
		speed_modifier = 1

func _on_wall_check_area_body_entered(_body: Node2D) -> void:
	x_direction *= -1
	

func check_cliff():
	if x_direction > 0 and not $FloorRays/Right.get_collider():
		x_direction = -1
	if x_direction < 0 and not $FloorRays/Left.get_collider():
		x_direction = 1
		
func trigger_attack():
	var dir = (player.position - position).normalized()
	shoot.emit(position + dir * 20, dir, Global.guns.AK, 'soldier')
	
func trigger_death():
	speed_modifier = 0
	$AnimationPlayer.current_animation = 'death'
	call_deferred("disable_collision")

func disable_collision():
	$Collision.disabled = true
	
func setup(data):
	super.setup(data)
	speed_modifier = 0
	$AnimationPlayer.stop()
	$Sprite2D.frame = 22
