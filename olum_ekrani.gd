extends CanvasLayer

@export var buton_bekleme_suresi: float = 0.1

@onready var yeniden_dene_buton: Button = $ArkaPlan/Panel/VBoxContainer/YenidenDeneButon
@onready var cikis_buton: Button = $ArkaPlan/Panel/VBoxContainer/CikisButon


func _ready() -> void:
	# Oyun duraklatıldığında (paused) bu panel ve butonları çalışmaya devam etsin
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	hide()
	
	if yeniden_dene_buton:
		yeniden_dene_buton.pressed.connect(_on_yeniden_dene_pressed)
	if cikis_buton:
		cikis_buton.pressed.connect(_on_cikis_pressed)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if yeniden_dene_buton and yeniden_dene_buton.disabled:
		return
		
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_on_yeniden_dene_pressed()


func goster() -> void:
	if visible:
		return
		
	# Oyun müziğini durdur ve ölüm efektini çal
	if MuzikYonetici.muzik_calar:
		MuzikYonetici.muzik_calar.stop()
	MuzikYonetici.efekt_cal("res://olum_sesi.mp3")
	
	get_tree().paused = true
	
	if yeniden_dene_buton:
		yeniden_dene_buton.disabled = true
	if cikis_buton:
		cikis_buton.disabled = true
	
	show()
	
	await get_tree().create_timer(buton_bekleme_suresi, true).timeout
	
	if not visible:
		return
		
	if yeniden_dene_buton:
		yeniden_dene_buton.disabled = false
	if cikis_buton:
		cikis_buton.disabled = false


func _on_yeniden_dene_pressed() -> void:
	_aktif_efektleri_durdur()
	hide()
	get_tree().paused = false
	MuzikYonetici.oyun_muzigini_cal()
	get_tree().reload_current_scene()


func _on_cikis_pressed() -> void:
	_aktif_efektleri_durdur()
	hide()
	get_tree().paused = false
	MuzikYonetici.menu_muzigini_cal()
	get_tree().change_scene_to_file("res://scenes/anamenuu.tscn")


func _aktif_efektleri_durdur() -> void:
	for cocuk in MuzikYonetici.get_children():
		if cocuk is AudioStreamPlayer and cocuk != MuzikYonetici.muzik_calar:
			cocuk.stop()
