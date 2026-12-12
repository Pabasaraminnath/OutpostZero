
extends Area2D

const SPEED = 600

var direction = Vector2.RIGHT


func _physics_process(delta):

	global_position += direction * SPEED * delta


func _draw():

	draw_circle(Vector2.ZERO, 5, Color(0.1, 0.5, 1.0))
	draw_circle(Vector2(-1, -1), 2, Color(0.6, 0.85, 1.0))


func _on_area_entered(area: Area2D):

	var enemy = area.get_parent()

	if enemy.is_in_group("enemy"):
		enemy.die()
		queue_free()
