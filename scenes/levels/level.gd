# Level.gd
extends Node2D

const explosion_scene := preload("res://scenes/projectiles/explosion.tscn")
const bullet_scene := preload("res://scenes/projectiles/bullet.tscn")
@export var camera_limit: Vector4i
@onready var player = get_tree().get_first_node_in_group('Player')
@onready var scene_name = get_tree().current_scene.name
@onready var camera: Camera2D = player.get_cam()
@onready var pause := preload("res://scenes/UI/pause.tscn")
var enemy_data: Array

func _ready():
	camera.limit_left = camera_limit.x
	camera.limit_top = camera_limit.y
	camera.limit_right = camera_limit.z
	camera.limit_bottom = camera_limit.w
	
	for entity in $Main/Entities.get_children():
		enemy_data.append(entity.name)
	
	for entity in $Main/Entities.get_children():
		if entity.has_signal("shoot"):
			entity.connect("shoot", create_bullet)
		if entity.has_signal("detonate"):
			entity.connect("detonate", create_explosion)

		var scene_data = Global.enemy_data.get(scene_name, {})
		if scene_data.has(entity.name):
			print(scene_data[entity.name])
			entity.setup(scene_data[entity.name])
		
	if Global.player_health != 0:
		player.health = Global.player_health
	player.current_gun = Global.player_gun

func _process(_delta):
	if Input.is_action_just_pressed("pause"):
		if not Global.paused:
			var pause_screen = pause.instantiate()
			pause_screen.add_to_group('Pause')
			add_child(pause_screen)
			Global.paused = true
		else:
			get_tree().get_first_node_in_group('Pause').queue_free()
			Global.paused = false
		

func create_bullet(pos, dir, bullet_type,source):
	var bullet = bullet_scene.instantiate()
	$Main/Projectiles.add_child(bullet)
	bullet.setup(pos,dir,bullet_type,source)
	if bullet_type == Global.guns.ROCKET:
		bullet.connect('detonate', create_explosion)
	

func create_explosion(pos):
	var explosion = explosion_scene.instantiate()
	$Main/Projectiles.add_child(explosion)
	explosion.position = pos

func _enter_tree():
	Global.current_level = name
	if Global.enemy_data.has(name):
		var scene_data = Global.enemy_data[name]
		for entity in $Main/Entities.get_children():
			if entity.name == "Player":
				continue
			if scene_data.has(entity.name):
				# Enemy has saved data — keep it
				continue
			else:
				# Enemy was killed — remove it
				entity.queue_free()

func _exit_tree():
	print('test')
	Global.player_health = player.health
	Global.player_gun = player.current_gun
	Global.last_level = name

	var current_enemy_data = {}
	for entity in $Main/Entities.get_children():
		if entity.name == "Player":
			continue
		current_enemy_data[entity.name] = {
			"position": entity.position,
			"velocity": entity.velocity,
			"health": entity.health
		}

	Global.enemy_data[scene_name] = current_enemy_data
