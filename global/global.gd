# Global.gd
extends Node

var last_level := 'start'
var current_level: String
var in_ui = false
var player_health := 0
var player_gun := guns.AK
var paused = false

enum guns {AK, SHOTGUN, ROCKET}

const enemy_parameters = {
	'drone': {'speed': 110, 'health': 20, 'damage': 20},
	'soldier': {'speed': 50, 'health': 60},
	'monster': {'health': 200}
}

const gun_data = {
	guns.AK: {'damage': 20, 'speed': 200, 'texture': preload("res://graphics/guns/projectiles/default.png")},
	guns.ROCKET: {'damage': 60, 'speed': 120, 'texture': preload("res://graphics/guns/projectiles/large.png")},
	guns.SHOTGUN: {'damage': 30, 'range': 40},
}

const bullet_sounds = {
	guns.AK: preload('res://audio/ak_shoot.wav'),
	guns.SHOTGUN: preload('res://audio/shotgun_shoot.wav'),
	guns.ROCKET: preload('res://audio/rocket_shoot.wav')
}

var enemy_data: Dictionary
