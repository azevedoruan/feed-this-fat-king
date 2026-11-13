class_name HitboxComponent
extends Area2D

@export var damage: int = 1
@export var knockback_force: float = 250.0
@export var source_node: Node2D

func _ready() -> void:
	if source_node == null:
		source_node = owner as Node2D
	
	area_entered.connect(_on_area_entered)
	
	# Se a hitbox já nascer ativa, checa quem já está dentro dela
	if monitoring:
		call_deferred("_check_existing_overlaps")

# Sempre que a propriedade 'monitoring' mudar em tempo de execução
func _set_monitoring_safe(value: bool) -> void:
	monitoring = value
	if monitoring:
		call_deferred("_check_existing_overlaps")

func _on_area_entered(area: Area2D) -> void:
	_process_hit(area)

func _check_existing_overlaps() -> void:
	if not monitoring:
		return
	for area in get_overlapping_areas():
		_process_hit(area)

func _process_hit(area: Area2D) -> void:
	if area is HurtboxComponent:
		# Evita fogo amigo (ex: entidade dar dano nela mesma)
		if source_node and area.owner == source_node:
			return
			
		var origin := source_node.global_position if source_node else global_position
		area.take_hit(damage, origin, knockback_force)
