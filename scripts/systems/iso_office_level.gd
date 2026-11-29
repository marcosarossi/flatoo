class_name IsoOfficeLevel
extends OfficeLevel
## Oficina en vista isométrica. La simulación (gas, NPCs, colisiones) es la misma del plano 2D;
## solo cambia el dibujo: canvas_transform del viewport + cajas con volumen + orden por profundidad.

const CHUNK := 96.0

var window_node: OfficeWindow

var _bg: CanvasLayer


func _projection() -> Transform2D:
	Sprites.sprite_scale = Iso.SPRITE_SCALE
	return Iso.basis()


func _ready() -> void:
	super()
	gas.z_index = 1000
	get_viewport().canvas_transform = Iso.canvas_transform()
	_bg = CanvasLayer.new()
	_bg.layer = -10
	var rect := ColorRect.new()
	rect.color = Color(0.12, 0.12, 0.15)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(rect)
	add_child(_bg)



func _restore_view() -> void:
	Sprites.sprite_scale = 1.0
	Sprites.projection = Transform2D.IDENTITY
	var vp := get_viewport()
	if vp != null:
		vp.canvas_transform = Transform2D.IDENTITY


func _build_props() -> void:
	super()
	for c in get_children():
		if c is OfficeWindow:
			window_node = c
			c.visible = false  # la ventana se ve como parte de la pared (IsoBlock)


func _add_block(rect: Rect2, color: Color, layer: int, gas_solid: bool, label := "") -> void:
	super(rect, color, layer, gas_solid, label)
	var is_win := rect == WINDOW_RECT
	var h := Iso.DESK_H
	var col := color
	if layer == 1:
		col = Color(0.62, 0.64, 0.72)
		h = Iso.RIM_H if (rect.position.y >= 1000.0 or rect.position.x >= 1850.0) else Iso.WALL_H
	elif label == "Impresora":
		h = Iso.PRINTER_H
	var nx := maxi(1, ceili(rect.size.x / CHUNK))
	var ny := maxi(1, ceili(rect.size.y / CHUNK))
	var cell := Vector2(rect.size.x / nx, rect.size.y / ny)
	for iy in ny:
		for ix in nx:
			var b := IsoBlock.new()
			var center := rect.position + Vector2((ix + 0.5) * cell.x, (iy + 0.5) * cell.y)
			b.setup(center, cell, h, col, label if (ix == nx / 2 and iy == ny / 2) else "")
			b.is_window = is_win
			add_child(b)


func _process(delta: float) -> void:
	super(delta)
	# Orden por profundidad: los actores se ubican entre las cajas según x + y de los pies.
	for n in get_children():
		if n is Player or n is Npc:
			n.z_index = Iso.depth_z(n.position + Vector2(0, 18))


func _on_level_ended(won: bool, reason: String) -> void:
	await get_tree().create_timer(1.0 if won else 1.8).timeout
	_restore_view()
	finished.emit(won, reason)


func _draw() -> void:
	draw_rect(FLOOR_RECT, Color(0.80, 0.80, 0.83))
	var x := FLOOR_RECT.position.x
	while x <= FLOOR_RECT.end.x:
		draw_line(Vector2(x, FLOOR_RECT.position.y), Vector2(x, FLOOR_RECT.end.y), Color(0, 0, 0, 0.08), 2.0)
		x += 128.0
	var y := FLOOR_RECT.position.y
	while y <= FLOOR_RECT.end.y:
		draw_line(Vector2(FLOOR_RECT.position.x, y), Vector2(FLOOR_RECT.end.x, y), Color(0, 0, 0, 0.08), 2.0)
		y += 128.0
