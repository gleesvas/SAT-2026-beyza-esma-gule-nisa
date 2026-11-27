extends Node

@export var gizlenme_suresi: float = 2.0

var imlec_tex_normal: ImageTexture
var imlec_tex_tiklama: ImageTexture
var hotspot_normal: Vector2 = Vector2.ZERO
var hotspot_tiklama: Vector2 = Vector2.ZERO
var _hareketsizlik_sayaci: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_imlec_sistemini_kur()


func _process(delta: float) -> void:
	if get_tree().current_scene == null:
		return
		
	var oyun_aktif := get_tree().get_nodes_in_group("players").size() > 0 and not get_tree().paused
	if not oyun_aktif:
		_hareketsizlik_sayaci = 0.0
		if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
		
	_hareketsizlik_sayaci += delta
	if _hareketsizlik_sayaci >= gizlenme_suresi and Input.mouse_mode != Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _imlec_sistemini_kur() -> void:
	var imlec_yolu := "res://imlec.png"
	if not ResourceLoader.exists(imlec_yolu):
		return
		
	var orijinal_img: Image = load(imlec_yolu).get_image()
	if orijinal_img.is_compressed():
		orijinal_img.decompress()
	orijinal_img.convert(Image.FORMAT_RGBA8)
	
	var eski_w := orijinal_img.get_width()
	var eski_h := orijinal_img.get_height()
	
	# Şeffaf kenar boşluklarını kırpıp okun ucunu (0, 0) noktasına taşı
	var min_x := eski_w
	var min_y := eski_h
	var max_x := 0
	var max_y := 0
	var bulundu := false
	
	for y in range(eski_h):
		for x in range(eski_w):
			if orijinal_img.get_pixel(x, y).a > 0.2:
				bulundu = true
				min_x = mini(min_x, x)
				min_y = mini(min_y, y)
				max_x = maxi(max_x, x)
				max_y = maxi(max_y, y)
				
	var kirpilmis_img := orijinal_img
	if bulundu:
		var alan := Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)
		kirpilmis_img = Image.create(alan.size.x, alan.size.y, false, Image.FORMAT_RGBA8)
		kirpilmis_img.blit_rect(orijinal_img, alan, Vector2i.ZERO)
	
	var normal_genislik := maxi(16, int(round(kirpilmis_img.get_width() * (64.0 / maxf(eski_w, 1)))))
	var normal_yukseklik := maxi(16, int(round(kirpilmis_img.get_height() * (64.0 / maxf(eski_h, 1)))))
	var img_normal := kirpilmis_img.duplicate() as Image
	img_normal.resize(normal_genislik, normal_yukseklik, Image.INTERPOLATE_NEAREST)
	imlec_tex_normal = ImageTexture.create_from_image(img_normal)
	hotspot_normal = _ok_ucunu_bul(img_normal)
	
	var kucuk_genislik := maxi(12, int(normal_genislik * 0.80))
	var kucuk_yukseklik := maxi(12, int(normal_yukseklik * 0.80))
	var img_tiklama := kirpilmis_img.duplicate() as Image
	img_tiklama.resize(kucuk_genislik, kucuk_yukseklik, Image.INTERPOLATE_NEAREST)
	imlec_tex_tiklama = ImageTexture.create_from_image(img_tiklama)
	hotspot_tiklama = _ok_ucunu_bul(img_tiklama)
	
	_imleci_uygula(imlec_tex_normal, hotspot_normal)


func _ok_ucunu_bul(img: Image) -> Vector2:
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if img.get_pixel(x, y).a > 0.5:
				return Vector2(x, y)
	return Vector2.ZERO


func _imleci_uygula(tex: Texture2D, nokta: Vector2) -> void:
	if not tex:
		return
	for sekil in [
		Input.CURSOR_ARROW,
		Input.CURSOR_POINTING_HAND,
		Input.CURSOR_HSIZE,
		Input.CURSOR_VSIZE,
		Input.CURSOR_DRAG,
		Input.CURSOR_CAN_DROP,
		Input.CURSOR_IBEAM
	]:
		Input.set_custom_mouse_cursor(tex, sekil, nokta)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		_hareketsizlik_sayaci = 0.0
		if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_imleci_uygula(imlec_tex_tiklama, hotspot_tiklama)
		else:
			_imleci_uygula(imlec_tex_normal, hotspot_normal)
