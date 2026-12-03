extends CanvasLayer

@export var buton_bekleme_suresi: float = 0.1
@export var sarsinti_siddeti: float = 10.0
@export var sarsinti_suresi: float = 0.3

@onready var yeniden_dene_buton: Button = $ArkaPlan/Panel/VBoxContainer/YenidenDeneButon
@onready var cikis_buton: Button = $ArkaPlan/Panel/VBoxContainer/CikisButon

var _sarsinti_tween: Tween


func _ready() -> void:
	# Oyun duraklatıldığında (paused) bu panel ve butonları çalışmaya devam etsin
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	hide()
	
	_tum_buton_animasyonlarini_kur()
	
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
	
	# Ölüm anında kamera sarsıntısını başlat
	kamera_sarsintisi(sarsinti_siddeti, sarsinti_suresi)
	
	get_tree().paused = true
	
	if yeniden_dene_buton:
		yeniden_dene_buton.disabled = true
	if cikis_buton:
		cikis_buton.disabled = true
	
	show()
	_buton_merkezlerini_guncelle()
	
	await get_tree().create_timer(buton_bekleme_suresi, true).timeout
	
	if not visible:
		return
		
	if yeniden_dene_buton:
		yeniden_dene_buton.disabled = false
	if cikis_buton:
		cikis_buton.disabled = false


# --- BUTON BOYUTU VE HOVER ANİMASYONLARI ---

func _tum_buton_animasyonlarini_kur() -> void:
	var butonlar: Array[Button] = [
		yeniden_dene_buton,
		cikis_buton
	]
	for btn in butonlar:
		if btn:
			btn.custom_minimum_size = Vector2(270, 50)
			btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_buton_animasyonu_ekle(btn)


func _buton_merkezlerini_guncelle() -> void:
	var butonlar: Array[Button] = [
		yeniden_dene_buton,
		cikis_buton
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
		if not buton.disabled:
			buton.scale = Vector2(0.96, 0.96)
	)
	
	buton.button_up.connect(func() -> void:
		if not buton.disabled:
			buton.scale = Vector2(1.08, 1.08)
	)


func kamera_sarsintisi(siddet: float = 10.0, sure: float = 0.3) -> void:
	if _sarsinti_tween and _sarsinti_tween.is_valid():
		_sarsinti_tween.kill()
		
	var kamera := get_viewport().get_camera_2d()
	var hedef_dugum: Node = kamera if kamera else get_tree().current_scene
	if not hedef_dugum or not ("offset" in hedef_dugum or "position" in hedef_dugum):
		return
		
	var ozellik := "offset" if kamera else "position"
	var baslangic_konum: Vector2 = hedef_dugum.get(ozellik)
	
	_sarsinti_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var adim_sayisi := 7
	var adim_suresi := sure / float(adim_sayisi)
	
	for i in range(adim_sayisi):
		var guc := siddet * (1.0 - float(i) / float(adim_sayisi))
		var rastgele_yon := Vector2(randf_range(-guc, guc), randf_range(-guc, guc))
		_sarsinti_tween.tween_property(hedef_dugum, ozellik, baslangic_konum + rastgele_yon, adim_suresi)
		
	_sarsinti_tween.tween_property(hedef_dugum, ozellik, baslangic_konum, adim_suresi)


func _on_yeniden_dene_pressed() -> void:
	if _sarsinti_tween and _sarsinti_tween.is_valid():
		_sarsinti_tween.kill()
	_aktif_efektleri_durdur()
	hide()
	get_tree().paused = false
	MuzikYonetici.oyun_muzigini_cal()
	get_tree().reload_current_scene()


func _on_cikis_pressed() -> void:
	if _sarsinti_tween and _sarsinti_tween.is_valid():
		_sarsinti_tween.kill()
	_aktif_efektleri_durdur()
	hide()
	get_tree().paused = false
	MuzikYonetici.menu_muzigini_cal()
	get_tree().change_scene_to_file("res://scenes/anamenuu.tscn")


func _aktif_efektleri_durdur() -> void:
	for cocuk in MuzikYonetici.get_children():
		if cocuk is AudioStreamPlayer and cocuk != MuzikYonetici.muzik_calar:
			cocuk.stop()
