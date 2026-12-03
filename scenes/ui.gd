extends CanvasLayer

@onready var duraklat_paneli: Control = $DuraklatPaneli
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var devam_et_butonu: Button = $DuraklatPaneli/VBoxContainer/DevamEtButonu
@onready var yeniden_basla_butonu: Button = $DuraklatPaneli/VBoxContainer/YenidenBaslaButonu
@onready var ana_menu_butonu: Button = $DuraklatPaneli/VBoxContainer/AnaMenuButonu
@onready var cikis_butonu: Button = $DuraklatPaneli/VBoxContainer/CikisButonu

# Ses Ayarları Elemanları
@onready var ses_slider: HSlider = $DuraklatPaneli/VBoxContainer/Seslider
@onready var muzik_buton: Button = $DuraklatPaneli/VBoxContainer/HBoxContainer/MuzikButon
@onready var efekt_buton: Button = $DuraklatPaneli/VBoxContainer/HBoxContainer/EfektButon

# Bölüm Başlığı Elemanı
var bolum_label: Label = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	duraklat_paneli.hide()
	
	duraklat_butonu.pressed.connect(toggle_duraklat)
	devam_et_butonu.pressed.connect(toggle_duraklat)
	ana_menu_butonu.pressed.connect(_on_ana_menu_pressed)
	cikis_butonu.pressed.connect(_on_cikis_pressed)
	
	_ses_ikonlarini_kur()
	_tum_buton_animasyonlarini_kur()
	_ses_arayuzunu_guncelle()
	
	if ses_slider:
		ses_slider.value_changed.connect(_on_ses_slider_value_changed)
	if muzik_buton:
		muzik_buton.pressed.connect(_on_muzik_buton_pressed)
	if efekt_buton:
		efekt_buton.pressed.connect(_on_efekt_buton_pressed)
		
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
		_buton_merkezlerini_guncelle()


# --- SES SİMGELERİ ÇİZİMİ ---

func _ses_ikonlarini_kur() -> void:
	if muzik_buton:
		muzik_buton.text = ""
		muzik_buton.custom_minimum_size = Vector2(72, 46)
		muzik_buton.draw.connect(func() -> void:
			_nota_ikonu_ciz(muzik_buton, MuzikYonetici.muzik_acik)
		)
	if efekt_buton:
		efekt_buton.text = ""
		efekt_buton.custom_minimum_size = Vector2(72, 46)
		efekt_buton.draw.connect(func() -> void:
			_hoparlor_ikonu_ciz(efekt_buton, MuzikYonetici.efekt_acik)
		)


func _nota_ikonu_ciz(buton: Button, acik: bool) -> void:
	var c := buton.size / 2.0
	var dolgu := Color("#7b8cde") if acik else Color("#4a5588")
	var kontur := Color("#050a18")
	
	buton.draw_circle(c + Vector2(-7, 7), 6.2, kontur)
	buton.draw_circle(c + Vector2(6, 5), 6.2, kontur)
	buton.draw_line(c + Vector2(-3.5, 7), c + Vector2(-3.5, -9), kontur, 5.5, true)
	buton.draw_line(c + Vector2(9.5, 5), c + Vector2(9.5, -11), kontur, 5.5, true)
	buton.draw_line(c + Vector2(-5.0, -9), c + Vector2(11.0, -11), kontur, 7.0, true)
	
	buton.draw_circle(c + Vector2(-7, 7), 4.2, dolgu)
	buton.draw_circle(c + Vector2(6, 5), 4.2, dolgu)
	buton.draw_line(c + Vector2(-3.5, 7), c + Vector2(-3.5, -9), dolgu, 2.8, true)
	buton.draw_line(c + Vector2(9.5, 5), c + Vector2(9.5, -11), dolgu, 2.8, true)
	buton.draw_line(c + Vector2(-4.5, -9), c + Vector2(10.5, -11), dolgu, 4.2, true)
	
	if not acik:
		_uzerine_cizik_at(buton, c)


func _hoparlor_ikonu_ciz(buton: Button, acik: bool) -> void:
	var c := buton.size / 2.0
	var dolgu := Color("#7b8cde") if acik else Color("#4a5588")
	var kontur := Color("#050a18")
	
	buton.draw_rect(Rect2(c + Vector2(-13, -6), Vector2(7, 12)), kontur, true)
	var dis_koni := PackedVector2Array([
		c + Vector2(-7, -6),
		c + Vector2(1, -12.5),
		c + Vector2(1, 12.5),
		c + Vector2(-7, 6)
	])
	buton.draw_polygon(dis_koni, PackedColorArray([kontur]))
	
	buton.draw_rect(Rect2(c + Vector2(-11.5, -4.5), Vector2(5.5, 9)), dolgu, true)
	var ic_koni := PackedVector2Array([
		c + Vector2(-6, -4.5),
		c + Vector2(-0.5, -10),
		c + Vector2(-0.5, 10),
		c + Vector2(-6, 4.5)
	])
	buton.draw_polygon(ic_koni, PackedColorArray([dolgu]))
	
	if acik:
		buton.draw_arc(c + Vector2(2, 0), 6.0, -PI * 0.35, PI * 0.35, 16, kontur, 4.8, true)
		buton.draw_arc(c + Vector2(2, 0), 6.0, -PI * 0.35, PI * 0.35, 16, dolgu, 2.4, true)
		buton.draw_arc(c + Vector2(2, 0), 10.5, -PI * 0.35, PI * 0.35, 16, kontur, 4.8, true)
		buton.draw_arc(c + Vector2(2, 0), 10.5, -PI * 0.35, PI * 0.35, 16, dolgu, 2.4, true)
	else:
		_uzerine_cizik_at(buton, c)


func _uzerine_cizik_at(buton: Button, c: Vector2) -> void:
	buton.draw_line(c + Vector2(-13, -13), c + Vector2(13, 13), Color("#050a18"), 5.8, true)
	buton.draw_line(c + Vector2(-13, -13), c + Vector2(13, 13), Color("#f87171"), 3.0, true)


# --- BUTON HOVER ANİMASYONLARI ---

func _tum_buton_animasyonlarini_kur() -> void:
	var butonlar: Array[Button] = [
		devam_et_butonu,
		yeniden_basla_butonu,
		ana_menu_butonu,
		cikis_butonu,
		muzik_buton,
		efekt_buton
	]
	for btn in butonlar:
		_buton_animasyonu_ekle(btn)


func _buton_merkezlerini_guncelle() -> void:
	var butonlar: Array[Button] = [
		devam_et_butonu,
		yeniden_basla_butonu,
		ana_menu_butonu,
		cikis_butonu,
		muzik_buton,
		efekt_buton
	]
	for btn in butonlar:
		if btn:
			btn.scale = Vector2.ONE
			btn.pivot_offset = btn.size / 2.0


func _buton_animasyonu_ekle(buton: Button) -> void:
	if not buton:
		return
		
	buton.pivot_offset = buton.size / 2.0
	buton.resized.connect(func() -> void:
		buton.pivot_offset = buton.size / 2.0
	)
	
	buton.mouse_entered.connect(func() -> void:
		buton.pivot_offset = buton.size / 2.0
		var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(buton, "scale", Vector2(1.08, 1.08), 0.1).set_trans(Tween.TRANS_SINE)
	)
	
	buton.mouse_exited.connect(func() -> void:
		var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(buton, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_SINE)
	)
	
	buton.button_down.connect(func() -> void:
		buton.scale = Vector2(0.96, 0.96)
	)
	
	buton.button_up.connect(func() -> void:
		buton.scale = Vector2(1.08, 1.08)
	)


# --- BÖLÜM BAŞLIĞI ---

func _bolum_basligini_hazirla() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
		
	bolum_label = _bolum_label_bul()
	if not bolum_label:
		return
		
	var sahne_yolu := ""
	if get_tree().current_scene and get_tree().current_scene.scene_file_path != "":
		sahne_yolu = get_tree().current_scene.scene_file_path
	elif owner and owner.scene_file_path != "":
		sahne_yolu = owner.scene_file_path
	elif get_parent() and get_parent().scene_file_path != "":
		sahne_yolu = get_parent().scene_file_path
		
	var dosya_adi := sahne_yolu.get_file().get_basename().to_lower()
	if dosya_adi == "tutorialmap":
		bolum_label.text = "◈  NASIL OYNANIR  ◈"
	elif dosya_adi.begins_with("harita"):
		var no := dosya_adi.replace("harita", "")
		bolum_label.text = "◈  BÖLÜM " + no + "  ◈"
		
	var hedef_y := bolum_label.position.y
	bolum_label.position.y = hedef_y - 30.0
	bolum_label.modulate.a = 0.0
	bolum_label.pivot_offset = bolum_label.size / 2.0
	bolum_label.scale = Vector2(0.85, 0.85)
	
	var tween := create_tween().set_parallel(true)
	tween.tween_property(bolum_label, "position:y", hedef_y, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(bolum_label, "modulate:a", 1.0, 0.3)
	tween.tween_property(bolum_label, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _bolum_label_bul() -> Label:
	var yerel := find_child("BolumLabel", true, false) as Label
	if yerel:
		return yerel
		
	if get_tree().current_scene:
		var sahne_ici := get_tree().current_scene.find_child("BolumLabel", true, false) as Label
		if sahne_ici:
			return sahne_ici
			
	for dugum in get_tree().root.find_children("*", "Label", true, false):
		if dugum is Label:
			var metin: String = dugum.text.to_upper()
			if "BÖLÜM" in metin and not "TAMAMLANDI" in metin:
				return dugum
	return null


# --- SES KONTROLLERİ ---

func _ses_arayuzunu_guncelle() -> void:
	if ses_slider:
		var master_index := AudioServer.get_bus_index("Master")
		var mevcut_ses := db_to_linear(AudioServer.get_bus_volume_db(master_index))
		ses_slider.set_value_no_signal(mevcut_ses * ses_slider.max_value)
	if muzik_buton:
		muzik_buton.text = ""
		muzik_buton.queue_redraw()
	if efekt_buton:
		efekt_buton.text = ""
		efekt_buton.queue_redraw()


func _on_ses_slider_value_changed(deger: float) -> void:
	var master_index := AudioServer.get_bus_index("Master")
	var oran: float = deger / maxf(ses_slider.max_value, 0.001)
	AudioServer.set_bus_volume_db(master_index, linear_to_db(oran))
	AudioServer.set_bus_mute(master_index, oran <= 0.01)


func _on_muzik_buton_pressed() -> void:
	MuzikYonetici.muzik_ac_kapat()
	muzik_buton.queue_redraw()


func _on_efekt_buton_pressed() -> void:
	MuzikYonetici.efekt_ac_kapat()
	efekt_buton.queue_redraw()


func _on_ana_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/anamenuu.tscn")


func _on_cikis_pressed() -> void:
	get_tree().quit()


func _on_yeniden_basla_butonu_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
