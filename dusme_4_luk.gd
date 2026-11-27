extends Area2D

var _tetiklendi: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Yalnızca karakterler girince ölüm ekranı açılır
	# Kutular (RigidBody2D) girdiğinde oyun devam eder ve köprü olur
	if not _tetiklendi and body is CharacterBody2D:
		_tetiklendi = true
		OlumEkrani.goster()
