extends Area2D

## Geçilecek harita yolu
@export_file("*.tscn") var next_scene_path: String = "res://scenes/harita2.tscn"

# Portala giren oyuncuların listesi
var players_in_portal: Array[Node2D] = []
var gecis_yapiliyor: bool = false


func _ready() -> void:
	if $AnimatedSprite2D.sprite_frames and $AnimatedSprite2D.sprite_frames.has_animation("default"):
		$AnimatedSprite2D.play("default")
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if gecis_yapiliyor:
		return
	if body.is_in_group("players") and not body in players_in_portal:
		players_in_portal.append(body)
		_check_level_complete()


func _on_body_exited(body: Node2D) -> void:
	if gecis_yapiliyor:
		return
	if body in players_in_portal:
		players_in_portal.erase(body)


func _check_level_complete() -> void:
	if gecis_yapiliyor:
		return

	var total_players := get_tree().get_nodes_in_group("players").size()
	var remaining_diamonds := get_tree().get_nodes_in_group("elmaslar").size()
	
	# Hem tüm oyuncular portala girmiş olmalı hem de hiç elmas kalmamış olmalı
	if players_in_portal.size() >= total_players and total_players > 0:
		if remaining_diamonds == 0:
			gecis_yapiliyor = true
			set_deferred("monitoring", false)
			call_deferred("_bolumu_bitir")


func _bolumu_bitir() -> void:
	await _portal_cekim_animasyonu()
	OyunArayuzu.bolum_tamamlandi(next_scene_path)


func _portal_cekim_animasyonu() -> void:
	var tween := create_tween().set_parallel(true)
	
	# Portal karakterleri çekerken hafifçe büyüyüp eski boyutuna dönsün
	var portal_sprite := $AnimatedSprite2D
	var baslangic_portal_scale: Vector2 = portal_sprite.scale
	var portal_tween := create_tween()
	portal_tween.tween_property(portal_sprite, "scale", baslangic_portal_scale * 1.25, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	portal_tween.tween_property(portal_sprite, "scale", baslangic_portal_scale, 0.23).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	
	# Sahnede kamera varsa portala doğru hafifçe yakınlaşsın
	var kamera := get_viewport().get_camera_2d()
	if kamera:
		tween.tween_property(kamera, "zoom", kamera.zoom * 1.08, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	for oyuncu in players_in_portal:
		if not is_instance_valid(oyuncu):
			continue
			
		# Karakterin hareketini ve yerçekimini durdur
		oyuncu.set_physics_process(false)
		oyuncu.set_process(false)
		if "velocity" in oyuncu:
			oyuncu.velocity = Vector2.ZERO
			
		# Portal merkezine çekilme, dönme ve küçülerek kaybolma
		tween.tween_property(oyuncu, "global_position", global_position, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(oyuncu, "scale", Vector2.ZERO, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(oyuncu, "rotation", oyuncu.rotation + TAU * 1.5, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tween.tween_property(oyuncu, "modulate:a", 0.0, 0.4)
		
	await tween.finished
