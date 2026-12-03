extends Control

# Ana Menü Elemanları
@onready var ana_butonlar: VBoxContainer = $VBoxContainer
@onready var oynabuton: Button = $VBoxContainer/oynabuton
@onready var ayarlarbuton: Button = $VBoxContainer/ayarlarbuton
@onready var bolumler_butonu: Button = $VBoxContainer/bolumler
@onready var nasiloynanirbuton: Button = $VBoxContainer/nasiloynanirbuton
@onready var cikisbuton: Button = $VBoxContainer/cikisbuton

# Başlık Görseli
@onready var giris_baslik: Sprite2D = $Girisbaslik

# Paneller
@onready var ayarlar_paneli: Panel = $AyarlarPaneli
@onready var bolumler_paneli: Panel = $BolumlerPaneli

# Ayarlar Paneli Elemanları
@onready var ayarlar_kapat: Button = $AyarlarPaneli/kapatButonu
@onready var ses_slider: HSlider = $AyarlarPaneli/VBoxContainer/HSlider
var muzik_buton: Button
var efekt_buton: Button

# Bölümler Paneli Elemanları
@onready var bolumler_kapat: Button = $BolumlerPaneli/KapatButonu
@onready var bolum1_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum1
@onready var bolum2_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum2
@onready var bolum3_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum3
@onready var bolum4_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum4
@onready var bolum5_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum5


func _ready() -> void:
	MuzikYonetici.menu_muzigini_cal()

	if ayarlar_paneli:
		muzik_buton = ayarlar_paneli.find_child("MuzikButon", true, false)
		efekt_buton = ayarlar_paneli.find_child("EfektButon", true, false)
		ayarlar_paneli.hide()
	if bolumler_paneli:
		bolumler_paneli.hide()
	if ana_butonlar:
		ana_butonlar.show()

	_baslik_animasyonu_baslat()
	_ses_ikonlarini_kur()
	_tum_buton_animasyonlarini_kur()

	# Ana Menü Buton Bağlantıları
	if oynabuton and not oynabuton.pressed.is_connected(_on_oyna_pressed):
		oynabuton.pressed.connect(_on_oyna_pressed)
	if ayarlarbuton and not ayarlarbuton.pressed.is_connected(_on_ayarlar_pressed):
		ayarlarbuton.pressed.connect(_on_ayarlar_pressed)
	if bolumler_butonu and not bolumler_butonu.pressed.is_connected(_on_bolumler_pressed):
		bolumler_butonu.pressed.connect(_on_bolumler_pressed)
	if nasiloynanirbuton and not nasiloynanirbuton.pressed.is_connected(_on_nasil_oynanir_pressed):
		nasiloynanirbuton.pressed.connect(_on_nasil_oynanir_pressed)
	if cikisbuton and not cikisbuton.pressed.is_connected(_on_cikis_pressed):
		cikisbuton.pressed.connect(_on_cikis_pressed)

	# Bölüm Seçim Buton Bağlantıları
	if bolum1_butonu and not bolum1_butonu.pressed.is_connected(_on_bolum_1_pressed):
		bolum1_butonu.pressed.connect(_on_bolum_1_pressed)
	if bolum2_butonu and not bolum2_butonu.pressed.is_connected(_on_bolum_2_pressed):
		bolum2_butonu.pressed.connect(_on_bolum_2_pressed)
	if bolum3_butonu and not bolum3_butonu.pressed.is_connected(_on_bolum_3_pressed):
		bolum3_butonu.pressed.connect(_on_bolum_3_pressed)
	if bolum4_butonu and not bolum4_butonu.pressed.is_connected(_on_bolum_4_pressed):
		bolum4_butonu.pressed.connect(_on_bolum_4_pressed)
	if bolum5_butonu and not bolum5_butonu.pressed.is_connected(_on_bolum_5_pressed):
		bolum5_butonu.pressed.connect(_on_bolum_5_pressed)

	# Panel Kapatma Buton Bağlantıları
	if ayarlar_kapat and not ayarlar_kapat.pressed.is_connected(_on_ayarlar_kapat_pressed):
		ayarlar_kapat.pressed.connect(_on_ayarlar_kapat_pressed)
	if bolumler_kapat and not bolumler_kapat.pressed.is_connected(_on_kapat_butonu_pressed):
		bolumler_kapat.pressed.connect(_on_kapat_butonu_pressed)

	# Ses Ayarları Bağlantıları
	_ses_arayuzunu_guncelle()
	if ses_slider and not ses_slider.value_changed.is_connected(_on_ses_slider_value_changed):
		ses_slider.value_changed.connect(_on_ses_slider_value_changed)
	if muzik_buton and not muzik_buton.pressed.is_connected(_on_muzik_buton_pressed):
		muzik_buton.pressed.connect(_on_muzik_buton_pressed)
	if efekt_buton and not efekt_buton.pressed.is_connected(_on_efekt_buton_pressed):
		efekt_buton.pressed.connect(_on_efekt_buton_pressed)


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


# --- SES ARAYÜZÜ ---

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


func _on_muzik_buton_pressed() -> void:
	MuzikYonetici.muzik_ac_kapat()
	if muzik_buton:
		muzik_buton.queue_redraw()


func _on_efekt_buton_pressed() -> void:
	MuzikYonetici.efekt_ac_kapat()
	if efekt_buton:
		efekt_buton.queue_redraw()


# --- BUTON HOVER ANİMASYONLARI ---

func _tum_buton_animasyonlarini_kur() -> void:
	var butonlar: Array[Button] = [
		oynabuton,
		ayarlarbuton,
		bolumler_butonu,
		nasiloynanirbuton,
		cikisbuton,
		ayarlar_kapat,
		muzik_buton,
		efekt_buton,
		bolumler_kapat,
		bolum1_butonu,
		bolum2_butonu,
		bolum3_butonu,
		bolum4_butonu,
		bolum5_butonu
	]
	for btn in butonlar:
		_buton_animasyonu_ekle(btn)


func _buton_animasyonu_ekle(buton: Button) -> void:
	if not buton:
		return
		
	buton.pivot_offset = buton.size / 2.0
	buton.resized.connect(func() -> void:
		buton.pivot_offset = buton.size / 2.0
	)
	
	buton.mouse_entered.connect(func() -> void:
		buton.pivot_offset = buton.size / 2.0
		var tween := create_tween()
		tween.tween_property(buton, "scale", Vector2(1.08, 1.08), 0.1).set_trans(Tween.TRANS_SINE)
	)
	
	buton.mouse_exited.connect(func() -> void:
		var tween := create_tween()
		tween.tween_property(buton, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_SINE)
	)
	
	buton.button_down.connect(func() -> void:
		buton.scale = Vector2(0.96, 0.96)
	)
	
	buton.button_up.connect(func() -> void:
		buton.scale = Vector2(1.08, 1.08)
	)


# --- LOGO ANİMASYONU ---

func _baslik_animasyonu_baslat() -> void:
	if not giris_baslik:
		return
		
	var baslangic_y := giris_baslik.position.y
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(giris_baslik, "position:y", baslangic_y - 10.0, 1.5)
	tween.tween_property(giris_baslik, "position:y", baslangic_y + 10.0, 1.5)


# --- ANA MENÜ BUTONLARI ---

func _on_oyna_pressed() -> void:
	_harita_ac("res://scenes/harita1.tscn")


func _on_bolumler_pressed() -> void:
	_panelleri_yonet(bolumler_paneli)


func _on_ayarlar_pressed() -> void:
	_ses_arayuzunu_guncelle()
	_panelleri_yonet(ayarlar_paneli)


func _on_nasil_oynanir_pressed() -> void:
	_harita_ac("res://tutorialmap.tscn")


func _on_cikis_pressed() -> void:
	get_tree().quit()


# --- PANEL KAPATMA BUTONLARI ---

func _on_ayarlar_kapat_pressed() -> void:
	if ayarlar_paneli:
		ayarlar_paneli.hide()
	if ana_butonlar:
		ana_butonlar.show()


func _on_kapat_butonu_pressed() -> void:
	if bolumler_paneli:
		bolumler_paneli.hide()
	if ana_butonlar:
		ana_butonlar.show()


# --- BÖLÜM SEÇİM BUTONLARI ---

func _on_bolum_1_pressed() -> void:
	_harita_ac("res://scenes/harita1.tscn")


func _on_bolum_2_pressed() -> void:
	_harita_ac("res://scenes/harita2.tscn")


func _on_bolum_3_pressed() -> void:
	_harita_ac("res://scenes/harita3.tscn")


func _on_bolum_4_pressed() -> void:
	_harita_ac("res://scenes/harita4.tscn")


func _on_bolum_5_pressed() -> void:
	_harita_ac("res://scenes/harita5.tscn")


# --- YARDIMCI FONKSİYONLAR ---

func _panelleri_yonet(hedef_panel: Panel) -> void:
	if ayarlar_paneli:
		ayarlar_paneli.visible = (hedef_panel == ayarlar_paneli)
	if bolumler_paneli:
		bolumler_paneli.visible = (hedef_panel == bolumler_paneli)
	if ana_butonlar:
		ana_butonlar.hide()


func _harita_ac(harita_yolu: String) -> void:
	MuzikYonetici.oyun_muzigini_cal()
	get_tree().change_scene_to_file(harita_yolu)


func _on_ses_slider_value_changed(deger: float) -> void:
	var master_index := AudioServer.get_bus_index("Master")
	var oran: float = deger / maxf(ses_slider.max_value, 0.001)
	AudioServer.set_bus_volume_db(master_index, linear_to_db(oran))
	AudioServer.set_bus_mute(master_index, oran <= 0.01)
