class_name NpcType
extends Resource
## Parámetros de sentidos y carácter de un tipo de NPC.

@export var display_name: String
## Prefijo de los sprites en art/npcs (npc_<sprite_id>_...). Vacío = círculo de placeholder.
@export var sprite_id: String
@export var color: Color = Color.WHITE
## Radio (px) del área de la nariz.
@export var nose_radius: float = 50.0
## Cuánto sube la sospecha por concentración de gas.
@export var smell_sensitivity: float = 1.0
## Multiplicador del radio de ruido que escucha.
@export var hearing_mult: float = 1.0
@export var view_range: float = 320.0
## Ángulo total del cono de visión, en grados.
@export var view_angle: float = 90.0
## 0 = se queda quieto.
@export var move_speed: float = 60.0
## Sospecha a partir de la cual pasa de olfatear a buscar culpable.
@export var search_threshold: float = 60.0
## Segundos que mira alrededor antes de decidir el culpable.
@export var search_time: float = 2.5
## Reduce lo que sube la sospecha por vista (jefe con el celular).
@export var distracted: bool = false
## Tiene «cara de culpable»: atrae más la sospecha de otros.
@export var guilty_face: bool = false
