extends Node

var muzik_calar: AudioStreamPlayer
var menu_muzigi: AudioStream
var oyun_muzigi: AudioStream
var efekt_onbellegi: Dictionary = {}

var muzik_acik: bool = true
var efekt_acik: bool = true


func _ready() -> void:
	# Oyun duraklatıldığında (Pause) bile müziğin çalmaya devam etmesi için:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	muzik_calar = AudioStreamPlayer.new()
	# Ses çok yüksek gelirse -10.0, -15.0 gibi değerlerle kısabilirsiniz (0.0 varsayılan)
	muzik_calar.volume_db = -8.0 
	add_child(muzik_calar)
	
	# Müzik bittiğinde otomatik başa sarması (döngü) için:
	muzik_calar.finished.connect(func():
		if muzik_acik:
			muzik_calar.play()
	)
	
	# Dosya yollarını kendi müzik dosyalarınızın adıyla güncelleyin
	if ResourceLoader.exists("res://menu_muzigi.mp3"):
		menu_muzigi = load("res://menu_muzigi.mp3")
	if ResourceLoader.exists("res://oyun_muzigi.mp3"):
		oyun_muzigi = load("res://oyun_muzigi.mp3")


func menu_muzigini_cal() -> void:
	_muzik_degistir(menu_muzigi)


func oyun_muzigini_cal() -> void:
	_muzik_degistir(oyun_muzigi)


func _muzik_degistir(yeni_muzik: AudioStream) -> void:
	if yeni_muzik == null:
		return
	# İstenen müzik zaten yüklüyse durumu koru
	if muzik_calar.stream == yeni_muzik:
		if not muzik_calar.playing and not muzik_calar.stream_paused:
			muzik_calar.play()
		muzik_calar.stream_paused = not muzik_acik
		return
		
	muzik_calar.stream = yeni_muzik
	muzik_calar.play()
	muzik_calar.stream_paused = not muzik_acik


func efekt_cal(ses_yolu: String, ses_seviyesi_db: float = 0.0) -> void:
	if not efekt_acik:
		return
		
	if not efekt_onbellegi.has(ses_yolu):
		if not ResourceLoader.exists(ses_yolu):
			return
		efekt_onbellegi[ses_yolu] = load(ses_yolu)
		
	var efekt_calar := AudioStreamPlayer.new()
	efekt_calar.stream = efekt_onbellegi[ses_yolu]
	efekt_calar.volume_db = ses_seviyesi_db
	add_child(efekt_calar)
	efekt_calar.play()
	efekt_calar.finished.connect(efekt_calar.queue_free)


func muzik_ac_kapat() -> bool:
	muzik_acik = not muzik_acik
	if muzik_calar:
		muzik_calar.stream_paused = not muzik_acik
		if muzik_acik and not muzik_calar.playing and muzik_calar.stream:
			muzik_calar.play()
	return muzik_acik


func efekt_ac_kapat() -> bool:
	efekt_acik = not efekt_acik
	if not efekt_acik:
		for cocuk in get_children():
			if cocuk is AudioStreamPlayer and cocuk != muzik_calar:
				cocuk.stop()
	return efekt_acik
