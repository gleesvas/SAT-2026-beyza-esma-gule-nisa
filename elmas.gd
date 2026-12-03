extends Area2D

enum ElmasTuru { SIYAH, BEYAZ }

@export var elmas_turu: ElmasTuru = ElmasTuru.SIYAH
@export_file("*.mp3", "*.wav", "*.ogg") var toplama_sesi: String = "res://elmas_sesi.mp3"
@export var suzulme_mesafesi: float = 2.0
@export var suzulme_hizi: float = 3.0

var _toplandi: bool = false
var _baslangic_y: float = 0.0


func _ready() -> void:
	_baslangic_y = position.y
	
	add_to_group("elmaslar")
	
	if elmas_turu == ElmasTuru.SIYAH:
		add_to_group("siyah_elmaslar")
		remove_from_group("beyaz_elmaslar")
	else:
		add_to_group("beyaz_elmaslar")
		remove_from_group("siyah_elmaslar")
		
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _process(_delta: float) -> void:
	if _toplandi:
		return
	var zaman: float = Time.get_ticks_msec() * 0.001 * suzulme_hizi
	position.y = _baslangic_y + sin(zaman) * suzulme_mesafesi


func _on_body_entered(body: Node2D) -> void:
	if _toplandi:
		return
	if not _karakter_toplayabilir_mi(body):
		return
		
	_toplandi = true
	set_deferred("monitoring", false)
	
	remove_from_group("elmaslar")
	remove_from_group("siyah_elmaslar")
	remove_from_group("beyaz_elmaslar")
	
	if toplama_sesi != "" and ResourceLoader.exists(toplama_sesi):
		MuzikYonetici.efekt_cal(toplama_sesi)
		
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", scale * 1.35, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	await tween.finished
	queue_free()


func _karakter_toplayabilir_mi(body: Node2D) -> bool:
	if not body.is_in_group("players"):
		return false
		
	var ad: String = body.name.to_lower()
	if "shadow" in ad:
		return elmas_turu == ElmasTuru.SIYAH
	if "light" in ad:
		return elmas_turu == ElmasTuru.BEYAZ
		
	if "player_id" in body:
		if elmas_turu == ElmasTuru.SIYAH:
			return body.player_id == 2
		else:
			return body.player_id == 1
			
	return false
