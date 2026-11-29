extends Node
## Flujo: menú previo → nivel → resultados.

var _current: Node
var _iso := false


func _ready() -> void:
	_show_menu()


func _swap(node: Node) -> void:
	if _current != null:
		_current.queue_free()
	_current = node
	add_child(node)


func _show_menu() -> void:
	var m := MenuScreen.new()
	m.start_requested.connect(_start_level.bind(false))
	m.start_iso_requested.connect(_start_level.bind(true))
	_swap(m)


func _start_level(iso := false) -> void:
	_iso = iso
	var level: OfficeLevel = IsoOfficeLevel.new() if iso else OfficeLevel.new()
	level.finished.connect(_on_finished)
	_swap(level)


func _on_finished(won: bool, reason: String) -> void:
	var r := ResultScreen.new()
	r.setup(GameState.compute_result(won), reason)
	r.retry_requested.connect(func() -> void: _start_level(_iso))
	r.menu_requested.connect(_show_menu)
	_swap(r)
