extends Entity

@export_category("Movement")

@export_group("Move")
@export var speed := 200
@export var climb_speed := 100
@export var acceleration := 700
@export var friction := 900
@export var dash_strength := 600
@export_range(0.1,2) var dash_cooldown := 0.5
var direction := Vector2.ZERO
var can_move := true
var dash = false
var ducking = false
var on_wall = false

@export_group("Jump")
@export var jump_strength := 300
@export var gun_jump_strength := 180
@export var gravity := 600
@export var terminal_velocity := 500
var jump := false
var gun_jump := false
var faster_fall := false
var gravity_multiplier := 1.0

@export_group("Gun")
@export var crosshair_distance := 20
@export_range(0.2,2.0,0.1) var ak_cooldown := 0.5
@export_range(0.2,2.0,0.1) var shotgun_cooldown := 1.2
@export_range(0.2,2.0,0.1) var rocket_cooldown := 1.5
var aim_direction := Vector2.RIGHT
var gamepad_active = true
var current_gun = Global.guns.AK
const y_offset = 6

func _ready():
	$Timers/DashCooldown.wait_time = dash_cooldown
	$Timers/AKReload.wait_time = ak_cooldown
	$Timers/ShotgunReload.wait_time = shotgun_cooldown
	$Timers/RocketReload.wait_time = rocket_cooldown
	if Global.current_level == 'Station':
		if Global.last_level == 'Sky':
			position = Vector2(1230.0,610.0)
		elif Global.last_level == 'Underground':
			position = Vector2(1108.0,2.0)

func _process(delta: float) -> void:
	if not Global.paused:
		apply_gravity(delta)
		if can_move:
			get_input()
			apply_movement(delta)
			animate()

func animate():
	$Crosshair.update(aim_direction, crosshair_distance, ducking)
	$Sprite.update_legs(direction, is_on_floor(), ducking)
	$Sprite.update_torso(aim_direction, ducking, current_gun)

func get_input():
	# Horizontal input
	direction.x = Input.get_axis("left", "right")
	
	# Vertical input
	direction.y = Input.get_axis("up", "down")
	
	# Jump input
	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or $Timers/Coyote.time_left:
			jump = true
		if not is_on_floor() and velocity.y > 0:
			$Timers/JumpBuffer.start()
	if Input.is_action_just_released("jump") and not is_on_floor() and velocity.y < 0:
		faster_fall = true
	
	# Dash input
	if Input.is_action_just_pressed("dash") and velocity.x and $Timers/DashCooldown.is_stopped():
		dash = true
		$Timers/DashCooldown.start()
		
	# Duck input
	if Input.is_action_pressed("duck") and is_on_floor():
		ducking = true
	else:
		ducking = false
	
	## Gun inputs
		
	# Aim
	var aim_input_gamepad = Input.get_vector("aim_left","aim_right","aim_up","aim_down")
	var aim_input_mouse = get_local_mouse_position().normalized()
	var aim_input = aim_input_gamepad if gamepad_active else aim_input_mouse
	if aim_input.length() > 0.5:
		aim_direction = Vector2(round(aim_input.x), round(aim_input.y))
		
	# Shoot
	if Input.is_action_just_pressed('shoot'):
		shoot_gun()	

	# Switch gun
	if Input.is_action_just_pressed("switch_forward"):
		current_gun = Global.guns[Global.guns.keys()[(current_gun + 1) % len(Global.guns)]]
	if Input.is_action_just_pressed("switch_backward"):
		current_gun = Global.guns[Global.guns.keys()[(current_gun - 1) % len(Global.guns)]]

func _input(event):
	if event is InputEventMouseMotion:
		gamepad_active = false
	if Input.get_vector("aim_left","aim_right","aim_up","aim_down"):
		gamepad_active = true 

func apply_movement(delta):
	# Horizontal movement
	if direction.x and not ducking:
		velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	else: 
		velocity.x = move_toward(velocity.x, 0, friction * delta)
	
	# Vertical movement (wall climb)
	if is_on_wall_only() and Input.is_action_pressed("jump"):
		velocity.y = move_toward(velocity.y, direction.y * climb_speed, 500 * delta)
		on_wall = true
		
	if (not is_on_wall() or not Input.is_action_pressed("jump")) and on_wall:
		$Timers/Coyote.start()
		gravity_multiplier = 1
		on_wall = false
	
	# Jump movement
	if jump or (is_on_floor() and $Timers/JumpBuffer.time_left):
		velocity.y = -jump_strength
		jump = false
		faster_fall = false
	var was_on_floor = is_on_floor()
	move_and_slide() ## Apply physics
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		$Timers/Coyote.start()
	
	# Gun jump
	if gun_jump:
		velocity.y = -gun_jump_strength
		gun_jump = false
		faster_fall = false
	
	# Dash movement
	if dash:
		$DashSFX.play()
		dash = false
		$Sprite.dash_particles(direction)
		flash(get_sprites())
		var dash_tween = create_tween() ## Tween lets you interpolate two values plus more (move_toward with extra steps)
		dash_tween.tween_property(self, 'velocity:x', velocity.x + direction.x * dash_strength, 0.3)
		dash_tween.connect("finished", on_dash_finished)
		gravity_multiplier = 0.2
		
func on_dash_finished():
	velocity.x = move_toward(velocity.x, 0, 500)
	gravity_multiplier = 1

func apply_gravity(delta):
	if not on_wall:
		velocity.y += gravity * delta
		velocity.y = velocity.y / 2 if faster_fall and velocity.y < 0 else velocity.y
		velocity.y *= gravity_multiplier
		velocity.y = min(velocity.y, terminal_velocity)

func shoot_gun():
	var pos = position + aim_direction * crosshair_distance
	pos = pos if not ducking else pos + Vector2(0,y_offset)
	if current_gun == Global.guns.AK and not $Timers/AKReload.time_left:
		shoot.emit(pos, aim_direction, current_gun, 'player')
		$Timers/AKReload.start()
	if current_gun == Global.guns.ROCKET and not $Timers/RocketReload.time_left:
		shoot.emit(pos, aim_direction, current_gun, 'player')
		$Timers/RocketReload.start()
	if current_gun == Global.guns.SHOTGUN and not $Timers/ShotgunReload.time_left:
		shoot.emit(pos, aim_direction, current_gun, 'player')
		$Timers/ShotgunReload.start()
		$ShotgunExplosion.position = $Crosshair.position
		$ShotgunExplosion.process_material.set('direction', aim_direction)
		$ShotgunExplosion.emitting = true
		if aim_direction.y == 1 and velocity.y >= 0:
			gun_jump = true

func block_movement():
	can_move = false
	velocity = Vector2.ZERO
	$Sprite/Legs.stop()

func get_cam():
	return $Camera
	
func get_sprites():
	return [$Sprite/Legs, $Sprite/Torso]

func trigger_death():
	get_tree().change_scene_to_file("res://scenes/UI/game_over.tscn")
