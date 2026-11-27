extends CanvasLayer

@onready var hud_panel: Control = $HudPanel
@onready var elmas_label: Label = $HudPanel/HBoxContainer/ElmasLabel
@onready var sure_label: Label = $HudPanel/HBoxContainer/SureLabel

@onready var kazanma_arka_plan: Control = $KazanmaArkaPlan
@onready var sure_sonuc_label: Label = $KazanmaArkaPlan/Panel/VBoxContainer/SureSonucLabel
@onready var sonraki_bolum_buton: Button = $KazanmaArkaPlan/Panel/VBoxContainer/SonrakiBolumButon
@onready var yeniden_dene_buton: Button = $KazanmaArkaPlan/Panel/VBoxContainer/YenidenDeneButon
@onready var ana_menu_buton: Button = $KazanmaArkaPlan/Panel/VBoxContainer/AnaMenuButon

var _son_sahne: Node = null
var _oyun_icinde_mi: bool = false
var _gecen_sure: float = 0.0
var _toplam_elmas: int = 0
var _sonraki_sahne_yolu: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 9
	hud_panel.hide()
	kazanma_arka_plan.hide()
	
	if sonraki_bolum_buton:
		sonraki_bolum_buton.pressed.connect(_on_sonraki_bolum_pressed)
	if yeniden_dene_buton:
		yeniden_dene_buton.pressed.connect(_on_yeniden_dene_pressed)
	if ana_menu_buton:
		ana_menu_buton.pressed.connect(_on_ana_menu_pressed)


func _process(delta: float) -> void:
	var aktif_sahne := get_tree().current_scene
	if aktif_sahne == null:
		return
		
	# Yeni bir harita yüklendiğinde veya bölüm yeniden başladığında sayacı sıfırla
	if not is_instance_valid(_son_sahne) or aktif_sahne != _son_sahne:
		_son_sahne = aktif_sahne
		_sahne_degisti()
	
	if not _oyun_icinde_mi:
		return
		
	# Oyun duraklatılmadıysa süreyi ilerlet
	if not get_tree().paused:
		_gecen_sure += delta
		sure_label.text = "Süre: " + _sureyi_formatla(_gecen_sure)
	
	# Kalan elmas sayısını anlık güncelle
	var kalan_elmas := get_tree().get_nodes_in_group("elmaslar").size()
	var toplanan_elmas := maxi(0, _toplam_elmas - kalan_elmas)
	elmas_label.text = ": %d / %d" % [toplanan_elmas, _toplam_elmas]


func _sahne_degisti() -> void:
	kazanma_arka_plan.hide()
	_gecen_sure = 0.0
	
	# Sahnede oyuncu karakterleri varsa burası bir oyun haritasıdır (Ana menüde gizlenir)
	_oyun_icinde_mi = get_tree().get_nodes_in_group("players").size() > 0
	
	if _oyun_icinde_mi:
		_toplam_elmas = get_tree().get_nodes_in_group("elmaslar").size()
		elmas_label.text = "Elmas: 0 / %d" % _toplam_elmas
		sure_label.text = "Süre: 00:00.0"
		hud_panel.show()
	else:
		hud_panel.hide()


func bolum_tamamlandi(sonraki_sahne: String) -> void:
	if kazanma_arka_plan.visible:
		return
		
	_sonraki_sahne_yolu = sonraki_sahne
	
	# Oyun müziğini durdur ve kazanma müziğini çal
	if MuzikYonetici.muzik_calar:
		MuzikYonetici.muzik_calar.stop()
	MuzikYonetici.efekt_cal("res://win_sesi.mp3")
	
	get_tree().paused = true
	sure_sonuc_label.text = "Tamamlama Süresi: " + _sureyi_formatla(_gecen_sure)
	
	# Son harita bittiyse sonraki bölüm butonunu gizle (Ana Menü butonu görünür kalır)
	if sonraki_bolum_buton:
		var son_bolum_mu := _sonraki_sahne_yolu == "" or _sonraki_sahne_yolu.contains("anamenu")
		sonraki_bolum_buton.visible = not son_bolum_mu
		
	kazanma_arka_plan.show()


func _sureyi_formatla(sure: float) -> String:
	var dakika := int(sure) / 60
	var saniye := int(sure) % 60
	var salise := int((sure - int(sure)) * 10)
	return "%02d:%02d.%d" % [dakika, saniye, salise]


func _on_sonraki_bolum_pressed() -> void:
	kazanma_arka_plan.hide()
	get_tree().paused = false
	MuzikYonetici.oyun_muzigini_cal()
	get_tree().change_scene_to_file(_sonraki_sahne_yolu)


func _on_yeniden_dene_pressed() -> void:
	kazanma_arka_plan.hide()
	get_tree().paused = false
	MuzikYonetici.oyun_muzigini_cal()
	get_tree().reload_current_scene()


func _on_ana_menu_pressed() -> void:
	kazanma_arka_plan.hide()
	get_tree().paused = false
	MuzikYonetici.menu_muzigini_cal()
	get_tree().change_scene_to_file("res://scenes/anamenuu.tscn")
