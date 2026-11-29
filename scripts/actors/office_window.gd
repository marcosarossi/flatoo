class_name OfficeWindow
extends WindSource
## Ventana: abierta, es un sumidero de gas y chupa el aire hacia ella; cerrada, es pared.

var gas: GasField
var rect := Rect2()
var is_open := false


func _ready() -> void:
	super()
	add_to_group("interactables")
	strength = 140.0
	wind_range = 330.0
	cone_degrees = 180.0


func setup(g: GasField, r: Rect2, open: bool) -> void:
	gas = g
	rect = r
	position = r.get_center()
	is_open = open
	_apply()


func prompt() -> String:
	return "%s ventana" % ("Cerrar" if is_open else "Abrir")


func interact(_player: Node) -> void:
	is_open = not is_open
	_apply()


func _apply() -> void:
	enabled = is_open
	gas.set_solid_rect(rect, not is_open)
	gas.set_sink_rect(rect, 2.5 if is_open else 0.0)
	queue_redraw()


func wind_at(p: Vector2) -> Vector2:
	if not is_open:
		return Vector2.ZERO
	var to := global_position - p
	var d := to.length()
	if d < 1.0 or d > wind_range:
		return Vector2.ZERO
	return to.normalized() * strength * (1.0 - d / wind_range)


func _draw() -> void:
	var r := Rect2(-rect.size * 0.5, rect.size)
	draw_rect(r, Color(0.65, 0.9, 1.0, 0.85) if is_open else Color(0.85, 0.9, 0.95, 1.0))
	draw_rect(r, Color(0.2, 0.25, 0.3), false, 3.0)
	draw_line(Vector2(0, r.position.y), Vector2(0, r.end.y), Color(0.2, 0.25, 0.3), 3.0)
