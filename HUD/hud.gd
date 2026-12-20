class_name HUD
extends CanvasLayer

@onready var hud_gameplay: Control = $Gameplay
@onready var hud_menuselect: MenuSelect = $MenuSelect
@onready var dialogue_box: DialogueBox = $DialogueBox
@onready var interaction_marker: Control = $InteractionMarker
@onready var hit_player_vfx: Control = $HitPlayerVFX

var heart_bar: HeartBar


func _ready() -> void:
	heart_bar = hud_gameplay.get_node("MarginContainer/TopContainer/HeartBar")
	set_hud_gameplay()
	hit_player_vfx.visible = false


func setup_player_health(health: HealthComponent) -> void:
	heart_bar.setup(health)
	health.damaged.connect(func(_amount):
		show_hit_fx(0.25)
	)


func setup_level_map(lvl_datas: LevelDTO) -> void:
	hud_menuselect.setup(lvl_datas)


func set_hud_menu_select() -> void:
	hud_gameplay.visible = false
	hud_menuselect.visible = true


func set_hud_gameplay() -> void:
	hud_gameplay.visible = true
	hud_menuselect.visible = false


func set_all_menu_desactivated() -> void:
	hud_gameplay.visible = false
	hud_menuselect.visible = false


func start_npc_dialogue(dialogue_props: NpcDialogueProperties) -> void:
	hud_gameplay.visible = false
	dialogue_box.visible = true
	dialogue_box.start_dialogue(dialogue_props)


func finish_npc_dialogue() -> void:
	hud_gameplay.visible = true
	dialogue_box.visible = false


func show_interaction_marker(_show: bool) -> void:
	interaction_marker.visible = _show


func show_hit_fx(_duration: float) -> void:
	hit_player_vfx.modulate = Color.WHITE
	hit_player_vfx.visible = true
	var t: Tween = create_tween()
	t.tween_property(hit_player_vfx, "modulate", Color.TRANSPARENT, _duration)
	t.tween_property(hit_player_vfx, "visible", false, 0.0)
	
