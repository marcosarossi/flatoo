extends Node
## Flujo: menú previo → nivel → resultados.

var _current: Node


func _ready() -> void:
	_show_menu()


func _swap(node: Node) -> void:
	if _current != null:
		_current.queue_free()
	_current = node
	add_child(node)


func _show_menu() -> void:
	var m := MenuScreen.new()
	m.start_requested.connect(_start_level)
	_swap(m)


func _start_level() -> void:
	var level := OfficeLevel.new()
	level.finished.connect(_on_finished)
	_swap(level)


func _on_finished(won: bool, reason: String) -> void:
	var r := ResultScreen.new()
	r.setup(GameState.compute_result(won), reason)
	r.retry_requested.connect(_start_level)
	r.menu_requested.connect(_show_menu)
	_swap(r)
