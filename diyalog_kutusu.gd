extends CanvasLayer

enum Konusan { LIGHT, SHADOW }

@export var light_portre: Texture2D
@export var shadow_portre: Texture2D
@export var daktilo_hizi: float = 0.03

@onready var ana_panel: Control = $AnaPanel
@onready var metin_label: Label = $AnaPanel/HBoxContainer/MetinKutusu/VBoxContainer/MetinLabel
@onready var devam_label: Label = $AnaPanel/HBoxContainer/MetinKutusu/VBoxContainer/DevamLabel
@onready var portre_rect: TextureRect = $AnaPanel/HBoxContainer/SagTaraf/PortrePanel/PortreRect
@onready var isim_label: Label = $AnaPanel/HBoxContainer/SagTaraf/IsimPanel/IsimLabel

var _satirlar: Array[String] = []
var _satir_indeksi: int = 0
var _yaziliyor_mu: bool = false
var _harf_sayaci: float = 0.0
var _aktif_metin: String = ""


func _ready() -> void:
	add_to_group("diyalog_kutusu")
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 11
	ana_panel.hide()


func diyalog_baslat(konusan: Konusan, satirlar: Array[String]) -> void:
	if satirlar.is_empty():
		return
		
	_satirlar = satirlar
	_satir_indeksi = 0
	
	if konusan == Konusan.LIGHT:
		isim_label.text = "LIGHT"
		portre_rect.texture = light_portre
	else:
		isim_label.text = "SHADOW"
		portre_rect.texture = shadow_portre
		
	get_tree().paused = true
	ana_panel.show()
	_satiri_goster(0)


func _satiri_goster(indeks: int) -> void:
	_aktif_metin = _satirlar[indeks]
	metin_label.text = _aktif_metin
	metin_label.visible_characters = 0
	_harf_sayaci = 0.0
	_yaziliyor_mu = true
	devam_label.hide()


func _process(delta: float) -> void:
	if not ana_panel.visible or not _yaziliyor_mu:
		return
		
	_harf_sayaci += delta
	var gorunen_harf := int(_harf_sayaci / maxf(daktilo_hizi, 0.005))
	
	if gorunen_harf >= _aktif_metin.length():
		metin_label.visible_characters = -1
		_yaziliyor_mu = false
		devam_label.show()
	else:
		metin_label.visible_characters = gorunen_harf


func _input(event: InputEvent) -> void:
	if not ana_panel.visible:
		return
		
	var ilerle := false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E]:
			ilerle = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		ilerle = true
		
	if not ilerle:
		return
		
	get_viewport().set_input_as_handled()
	
	# Yazı hala akıyorsa önce tamamını göster
	if _yaziliyor_mu:
		metin_label.visible_characters = -1
		_yaziliyor_mu = false
		devam_label.show()
		return
		
	# Sonraki satıra geç veya diyaloğu kapat
	_satir_indeksi += 1
	if _satir_indeksi < _satirlar.size():
		_satiri_goster(_satir_indeksi)
	else:
		_diyalogu_kapat()


func _diyalogu_kapat() -> void:
	ana_panel.hide()
	get_tree().paused = false
