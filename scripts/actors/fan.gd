class_name Fan
extends WindSource
## Ventilador: E prende/apaga, R gira 45°.


func _ready() -> void:
	super()
	enabled = false
	add_to_group("interactables")


func prompt() -> String:
	return "%s ventilador   ·   R: girar" % ("Apagar" if enabled else "Prender")


func interact(_player: Node) -> void:
	enabled = not enabled
	queue_redraw()


func rotate_step() -> void:
	rotation += PI / 4.0
	queue_redraw()


func _draw() -> void:
	if enabled:
		var half := deg_to_rad(cone_degrees)
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 9:
			pts.append(Vector2.from_angle(-half + 2.0 * half * i / 8.0) * wind_range * 0.8)
		draw_colored_polygon(pts, Color(0.6, 0.85, 1.0, 0.12))
	draw_circle(Vector2.ZERO, 22.0, Color(0.55, 0.55, 0.6))
	draw_circle(Vector2.ZERO, 14.0, Color(0.85, 0.95, 0.85) if enabled else Color(0.35, 0.35, 0.4))
	draw_line(Vector2.ZERO, Vector2(30, 0), Color(0.15, 0.15, 0.2), 4.0)
