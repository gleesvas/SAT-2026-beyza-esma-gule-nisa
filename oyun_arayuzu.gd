extends CanvasLayer

@onready var hud_panel: Control = $HudPanel
@onready var siyah_elmas_label: Label = find_child("SiyahElmasLabel", true, false) as Label
@onready var beyaz_elmas_label: Label = find_child("BeyazElmasLabel", true, false) as Label
@onready var sure_label: Label = $HudPanel/HBoxContainer/SureLabel

@onready var kazanma_arka_plan: Control = $KazanmaArkaPlan
@onready var sure_sonuc_label: Label = $KazanmaArkaPlan/Panel/VBoxContainer/SureSonucLabel
@onready var sonraki_bolum_buton: Button = $KazanmaArkaPlan/Panel/VBoxContainer/SonrakiBolumButon
@onready var yeniden_dene_buton: Button = $KazanmaArkaPlan/Panel/VBoxContainer/YenidenDeneButon
@onready var ana_menu_buton: Button = $KazanmaArkaPlan/Panel/VBoxContainer/AnaMenuButon

var _son_sahne: Node = null
var _oyun_icinde_mi: bool = false
var _sahne_hazir: bool = false
var _gecen_sure: float = 0.0
var _toplam_siyah_elmas: int = 0
var _toplam_beyaz_elmas: int = 0
var _sonraki_sahne_yolu: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 9
	hud_panel.hide()
	kazanma_arka_plan.hide()
	
	_tum_buton_animasyonlarini_kur()
	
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
		
	if not is_instance_valid(_son_sahne) or aktif_sahne != _son_sahne:
		_son_sahne = aktif_sahne
		_sahne_degisti()
	
	if not _oyun_icinde_mi or not _sahne_hazir:
		return
		
	if not get_tree().paused:
		_gecen_sure += delta
		sure_label.text = "Süre: " + _sureyi_formatla(_gecen_sure)
	
	# Siyah ve beyaz elmas sayaçlarını ayrı ayrı güncelle
	var kalan_siyah: int = get_tree().get_nodes_in_group("siyah_elmaslar").size()
	var toplanan_siyah: int = maxi(0, _toplam_siyah_elmas - kalan_siyah)
	if siyah_elmas_label:
		siyah_elmas_label.text = ": %d / %d" % [toplanan_siyah, _toplam_siyah_elmas]
		
	var kalan_beyaz: int = get_tree().get_nodes_in_group("beyaz_elmaslar").size()
	var toplanan_beyaz: int = maxi(0, _toplam_beyaz_elmas - kalan_beyaz)
	if beyaz_elmas_label:
		beyaz_elmas_label.text = ": %d / %d" % [toplanan_beyaz, _toplam_beyaz_elmas]


func _sahne_degisti() -> void:
	kazanma_arka_plan.hide()
	_gecen_sure = 0.0
	_sahne_hazir = false
	
	_oyun_icinde_mi = get_tree().get_nodes_in_group("players").size() > 0
	
	if _oyun_icinde_mi:
		await get_tree().process_frame
		if not is_inside_tree():
			return
			
		_toplam_siyah_elmas = get_tree().get_nodes_in_group("siyah_elmaslar").size()
		_toplam_beyaz_elmas = get_tree().get_nodes_in_group("beyaz_elmaslar").size()
		
		if siyah_elmas_label:
			siyah_elmas_label.text = ": 0 / %d" % _toplam_siyah_elmas
		if beyaz_elmas_label:
			beyaz_elmas_label.text = ": 0 / %d" % _toplam_beyaz_elmas
			
		sure_label.text = "Süre: 00:00.0"
		hud_panel.show()
		_sahne_hazir = true
	else:
		hud_panel.hide()


func bolum_tamamlandi(sonraki_sahne: String) -> void:
	if kazanma_arka_plan.visible:
		return
		
	_sonraki_sahne_yolu = sonraki_sahne
	
	if MuzikYonetici.muzik_calar:
		MuzikYonetici.muzik_calar.stop()
	MuzikYonetici.efekt_cal("res://win_sesi.mp3")
	
	get_tree().paused = true
	sure_sonuc_label.text = "Tamamlama Süresi: " + _sureyi_formatla(_gecen_sure)
	
	if sonraki_bolum_buton:
		var son_bolum_mu := _sonraki_sahne_yolu == "" or _sonraki_sahne_yolu.contains("anamenu")
		sonraki_bolum_buton.visible = not son_bolum_mu
		
	kazanma_arka_plan.show()
	_buton_merkezlerini_guncelle()


# --- BUTON BOYUTU VE HOVER ANİMASYONLARI ---

func _tum_buton_animasyonlarini_kur() -> void:
	var butonlar: Array[Button] = [
		sonraki_bolum_buton,
		yeniden_dene_buton,
		ana_menu_buton
	]
	for btn in butonlar:
		if btn:
			btn.custom_minimum_size = Vector2(300, 52)
			btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_buton_animasyonu_ekle(btn)


func _buton_merkezlerini_guncelle() -> void:
	var butonlar: Array[Button] = [
		sonraki_bolum_buton,
		yeniden_dene_buton,
		ana_menu_buton
	]
	for btn in butonlar:
		if btn:
			btn.scale = Vector2.ONE
			btn.pivot_offset = btn.size / 2.0


func _buton_animasyonu_ekle(buton: Button) -> void:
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
