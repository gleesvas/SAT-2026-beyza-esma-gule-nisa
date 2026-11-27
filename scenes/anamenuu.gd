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

# Bölümler Paneli Elemanları
@onready var bolumler_kapat: Button = $BolumlerPaneli/KapatButonu
@onready var bolum1_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum1
@onready var bolum2_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum2
@onready var bolum3_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum3
@onready var bolum4_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum4
@onready var bolum5_butonu: Button = $BolumlerPaneli/HBoxContainer/Bolum5


func _ready() -> void:
	MuzikYonetici.menu_muzigini_cal()

	# Başlangıçta panelleri gizle, ana menü butonlarını göster
	if ayarlar_paneli:
		ayarlar_paneli.hide()
	if bolumler_paneli:
		bolumler_paneli.hide()
	if ana_butonlar:
		ana_butonlar.show()

	# Logo süzülme animasyonunu başlat
	_baslik_animasyonu_baslat()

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

	# Genel Ses Ayarı Bağlantısı
	if ses_slider:
		var master_index := AudioServer.get_bus_index("Master")
		var mevcut_ses := db_to_linear(AudioServer.get_bus_volume_db(master_index))
		ses_slider.value = mevcut_ses * ses_slider.max_value
		if not ses_slider.value_changed.is_connected(_on_ses_slider_value_changed):
			ses_slider.value_changed.connect(_on_ses_slider_value_changed)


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
