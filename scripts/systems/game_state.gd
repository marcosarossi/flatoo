extends Node

var pressure: float = 0.0
var suspicion: float = 0.0
var score: int = 0
var is_dirty: bool = false

func reset_level_state() -> void:
	pressure = 0.0
	suspicion = 0.0
	score = 0
	is_dirty = false

