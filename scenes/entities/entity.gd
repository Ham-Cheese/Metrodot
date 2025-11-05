class_name Entity
extends CharacterBody2D

@warning_ignore('unused_signal')
signal shoot(pos, dir, bullet_type, source)
var health := 100:
	set(value):
		health = value
		if is_in_group('Player'):
			get_tree().get_first_node_in_group('Health').update(value)
		if health <= 0:
			trigger_death()

func hit(damage, nodes):
	if not $Timers/InvulTimer.time_left:
		health -= damage
		$Timers/InvulTimer.start()
		flash(nodes)
	$HitSFX.play()
		
func get_sprites():
	return [find_child('*Sprite*')]

func trigger_death():
	pass
	
func flash(nodes):
	var tween = create_tween()
	tween.tween_method(set_flash_value.bind(nodes), 0.0, 1.0, 0.1).set_trans(Tween.TRANS_QUAD)
	tween.tween_method(set_flash_value.bind(nodes), 1.0, 0.0, 0.4).set_trans(Tween.TRANS_QUAD)

func set_flash_value(value: float, nodes):
	for node in nodes:
		node.material.set_shader_parameter('Progress', value)

func setup(data):
	if self.is_in_group('Enemies'):
		position = data['position']
		velocity = data['velocity']
		health = data['health']
