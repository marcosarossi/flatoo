class_name FoodData
extends Resource
## Una comida del menú previo al nivel. Valores 0–5 (el atenuante puede ser negativo).

@export var id: StringName
@export var display_name: String
@export var noise: int
@export var smell: int
@export var duration: int
@export var pressure: int
@export var stain: int
@export var color: Color = Color.WHITE
@export_multiline var note: String
