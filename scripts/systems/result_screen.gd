class_name ResultScreen
extends Control
## Pantalla de resultados con desglose de puntaje y estrellas.

signal retry_requested
signal menu_requested

var result: Dictionary = {}
var reason := ""


func setup(res: Dictionary, why: String) -> void:
	result = res
	reason = why


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.15, 0.2)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)

	var won: bool = result["won"]
	box.add_child(_label("¡Zafaste!" if won else "Derrota", 64,
		Color(0.5, 1, 0.5) if won else Color(1, 0.4, 0.4)))
	box.add_child(_label(reason, 26, Color.WHITE))
	var stars: int = result["stars"]
	box.add_child(_label("★".repeat(stars) + "☆".repeat(3 - stars), 56, Color(1, 0.85, 0.2)))
	for line in result["lines"]:
		box.add_child(_label("%s:  %s" % [line[0], line[1]], 22, Color(0.9, 0.9, 0.9)))
	box.add_child(_label("Puntaje total: %d" % int(result["score"]), 36, Color.WHITE))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	box.add_child(row)
	row.add_child(_button("Reintentar", func() -> void: retry_requested.emit()))
	row.add_child(_button("Cambiar menú", func() -> void: menu_requested.emit()))


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 60)
	b.add_theme_font_size_override("font_size", 28)
	b.pressed.connect(cb)
	return b
