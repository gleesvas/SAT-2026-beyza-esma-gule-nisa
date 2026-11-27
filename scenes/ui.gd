extends CanvasLayer

@onready var duraklat_paneli: Control = $DuraklatPaneli
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var devam_et_butonu: Button = $DuraklatPaneli/VBoxContainer/DevamEtButonu
@onready var ana_menu_butonu: Button = $DuraklatPaneli/VBoxContainer/AnaMenuButonu
@onready var cikis_butonu: Button = $DuraklatPaneli/VBoxContainer/CikisButonu

# Ses Ayarları Elemanları
@onready var ses_slider: HSlider = $DuraklatPaneli/VBoxContainer/Seslider
@onready var muzik_buton: Button = $DuraklatPaneli/VBoxContainer/HBoxContainer/MuzikButon
@onready var efekt_buton: Button = $DuraklatPaneli/VBoxContainer/HBoxContainer/EfektButon

# Bölüm Başlığı Elemanları
@onready var bolum_rozeti: PanelContainer = get_node_or_null("BolumRozeti")
@onready var bolum_label: Label = get_node_or_null("BolumRozeti/BolumLabel")


func _ready() -> void:
	# Oyun durdurulduğunda da UI çalışsın
	process_mode = Node.PROCESS_MODE_ALWAYS
	duraklat_paneli.hide()
	
	# Buton tıklamalarını kodla bağla
	duraklat_butonu.pressed.connect(toggle_duraklat)
	devam_et_butonu.pressed.connect(toggle_duraklat)
	ana_menu_butonu.pressed.connect(_on_ana_menu_pressed)
	cikis_butonu.pressed.connect(_on_cikis_pressed)
	
	# Ses kontrol bağlantıları
	_ses_arayuzunu_guncelle()
	if ses_slider:
		ses_slider.value_changed.connect(_on_ses_slider_value_changed)
	if muzik_buton:
		muzik_buton.pressed.connect(_on_muzik_buton_pressed)
	if efekt_buton:
		efekt_buton.pressed.connect(_on_efekt_buton_pressed)
		
	# Bölüm rozetini güncelle ve animasyonla göster
	_bolum_basligini_hazirla()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_duraklat()
		get_viewport().set_input_as_handled()


func toggle_duraklat() -> void:
	var yeni_durum = not get_tree().paused
	get_tree().paused = yeni_durum
	duraklat_paneli.visible = yeni_durum
	if yeni_durum:
		_ses_arayuzunu_guncelle()


func _bolum_basligini_hazirla() -> void:
	if not bolum_rozeti or not bolum_label:
		return
		
	var sahne_yolu := ""
	if owner and owner.scene_file_path != "":
		sahne_yolu = owner.scene_file_path
	elif get_tree().current_scene:
		sahne_yolu = get_tree().current_scene.scene_file_path
		
	var dosya_adi := sahne_yolu.get_file().get_basename().to_lower()
	if dosya_adi == "tutorialmap":
		bolum_label.text = "◈  NASIL OYNANIR  ◈"
	elif dosya_adi.begins_with("harita"):
		var no := dosya_adi.replace("harita", "")
		bolum_label.text = "◈  BÖLÜM " + no + "  ◈"
		
	await get_tree().process_frame
	if not is_inside_tree():
		return
		
	var hedef_y := bolum_rozeti.position.y
	bolum_rozeti.position.y = hedef_y - 30.0
	bolum_rozeti.modulate.a = 0.0
	bolum_rozeti.pivot_offset = bolum_rozeti.size / 2.0
	bolum_rozeti.scale = Vector2(0.85, 0.85)
	
	var tween := create_tween().set_parallel(true)
	tween.tween_property(bolum_rozeti, "position:y", hedef_y, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(bolum_rozeti, "modulate:a", 1.0, 0.3)
	tween.tween_property(bolum_rozeti, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _ses_arayuzunu_guncelle() -> void:
	if ses_slider:
		var master_index := AudioServer.get_bus_index("Master")
		var mevcut_ses := db_to_linear(AudioServer.get_bus_volume_db(master_index))
		ses_slider.set_value_no_signal(mevcut_ses * ses_slider.max_value)
	if muzik_buton:
		muzik_buton.text = "Müzik: Açık" if MuzikYonetici.muzik_acik else "Müzik: Kapalı"
	if efekt_buton:
		efekt_buton.text = "Sesler: Açık" if MuzikYonetici.efekt_acik else "Sesler: Kapalı"


func _on_ses_slider_value_changed(deger: float) -> void:
	var master_index := AudioServer.get_bus_index("Master")
	var oran: float = deger / maxf(ses_slider.max_value, 0.001)
	AudioServer.set_bus_volume_db(master_index, linear_to_db(oran))
	AudioServer.set_bus_mute(master_index, oran <= 0.01)


func _on_muzik_buton_pressed() -> void:
	var acik := MuzikYonetici.muzik_ac_kapat()
	muzik_buton.text = "Müzik: Açık" if acik else "Müzik: Kapalı"


func _on_efekt_buton_pressed() -> void:
	var acik := MuzikYonetici.efekt_ac_kapat()
	efekt_buton.text = "Sesler: Açık" if acik else "Sesler: Kapalı"


func _on_ana_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/anamenuu.tscn")


func _on_cikis_pressed() -> void:
	get_tree().quit()


func _on_yeniden_basla_butonu_pressed() -> void:
	get_tree().paused = false  # Oyun duraklatılmışsa dondurmayı kaldırır
	get_tree().reload_current_scene()  # O an açık olan haritayı sıfırdan yeniden yükler
