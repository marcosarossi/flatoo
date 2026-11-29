class_name IsoBlock
extends Node2D
## Caja isométrica (pared o mueble). Se dibuja en offsets de pantalla; ordena por profundidad con z_index.

var size := Vector2(64, 64)
var height := 36.0
var color := Color.GRAY
var label := ""
var is_window := false
var _open := false


func setup(world_center: Vector2, s: Vector2, h: float, c: Color, text := "") -> void:
	position = world_center
	size = s
	height = h
	color = c
	label = text
	z_index = Iso.depth_z(world_center)


func _ready() -> void:
	set_process(is_window)


func _process(_delta: float) -> void:
	if not is_window:
		return
	var lv := get_parent() as IsoOfficeLevel
	if lv != null and lv.window_node != null and lv.window_node.is_open != _open:
		_open = lv.window_node.is_open
		queue_redraw()


func _draw() -> void:
	# Mundo plano → offset de pantalla; todo se dibuja sin la proyección del canvas.
	draw_set_transform_matrix(Iso.basis().affine_inverse())
	var e := 0.75  # sobrelapa un poco para evitar costuras entre piezas
	var h := size * 0.5 + Vector2(e, e)
	var a := Iso.proj(Vector2(-h.x, -h.y))
	var b := Iso.proj(Vector2(h.x, -h.y))
	var c := Iso.proj(Vector2(h.x, h.y))
	var d := Iso.proj(Vector2(-h.x, h.y))
	var up := Vector2(0, -height)
	var base := color
	if is_window:
		base = Color(0.35, 0.62, 0.82) if _open else Color(0.72, 0.88, 0.97)
	var south := PackedVector2Array([d, c, c + up, d + up])
	var east := PackedVector2Array([c, b, b + up, c + up])
	var top := PackedVector2Array([a + up, b + up, c + up, d + up])
	draw_colored_polygon(south, base.darkened(0.22))
	draw_colored_polygon(east, base.darkened(0.38))
	draw_colored_polygon(top, base.lightened(0.08))
	if label != "":
		draw_string(ThemeDB.fallback_font, Vector2(-size.x * Iso.C * 0.25, -height - 4.0), label,
			HORIZONTAL_ALIGNMENT_LEFT, size.x * Iso.C, 14, Color(0, 0, 0, 0.6))
