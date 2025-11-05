extends Area2D

var direction : Vector2
var speed : int
var damage : int
var explosive := false
signal detonate(pos: Vector2)

func setup(pos,dir,type,source):
	$SFX.stream = Global.bullet_sounds[type]
	$SFX.play()
	if source == 'monster':
		set_collision_mask_value(1, false)
	position = pos
	direction = dir.normalized()
	if type in [Global.guns.AK, Global.guns.ROCKET]:
		$Sprite.texture = Global.gun_data[type]['texture']
		speed = Global.gun_data[type]['speed']
		damage = Global.gun_data[type]['damage']
		explosive = type == Global.guns.ROCKET
	else:
		$Collision.disabled = true
		$Sprite.hide()
		$Light.hide()
		for enemy in get_tree().get_nodes_in_group('Enemies'):
			var bullet_angle = rad_to_deg(dir.angle())
			var enemy_angle = rad_to_deg((enemy.position - pos).angle())
			if pos.distance_to(enemy.position) < Global.gun_data[Global.guns.SHOTGUN]['range'] and abs(bullet_angle - enemy_angle) < 90:
				enemy.hit(Global.gun_data[Global.guns.SHOTGUN]['damage'], enemy.get_sprites())
	
func _process(delta: float) -> void:
	if not Global.paused:
		position += direction * speed * delta
	
	
func _on_body_entered(body: Node2D) -> void:
	detonate.emit(position)
	if 'hit' in body:
		body.hit(damage, body.get_sprites())
	queue_free()


func _on_kill_timer_timeout() -> void:
	queue_free()
