extends Node
## Smoke test headless: godot --headless --path . res://tests/smoke_test.tscn
## Simula ráfagas cortas de gas lejos de los NPCs con el menú huevo + agua.

func _ready() -> void:
	var foods: Array = []
	for p in ["huevo", "agua"]:
		foods.append(load("res://data/foods/%s.tres" % p))
	GameState.set_menu(foods)
	print("stats: ", GameState.stats)
	var level := OfficeLevel.new()
	add_child(level)
	await get_tree().process_frame
	for burst in 12:
		Input.action_press("release")
		for i in 30:
			await get_tree().physics_frame
		Input.action_release("release")
		for i in 150:
			await get_tree().physics_frame
		print("burst ", burst, " rel=", snappedf(GameState.released_total, 0.1),
			" press=", snappedf(GameState.pressure, 0.1),
			" susp=", snappedf(GameState.suspicion, 0.1),
			" mass=", snappedf(level.gas.total_mass, 0.1),
			" ended=", GameState.ended)
		if GameState.ended:
			break
	get_tree().quit()
