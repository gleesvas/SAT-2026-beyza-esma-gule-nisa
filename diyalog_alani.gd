extends Area2D

enum KonusanSecimi { LIGHT, SHADOW }
enum TetikleyenSecimi { HER_IKISI, SADECE_LIGHT, SADECE_SHADOW }

## Diyalog kutusunda kimin portresi ve adı görünecek?
@export var konusan: KonusanSecimi = KonusanSecimi.LIGHT
## Bu bölgeye hangi karakter girince diyalog tetiklensin?
@export var tetikleyen: TetikleyenSecimi = TetikleyenSecimi.HER_IKISI
## Ekranda sırayla çıkacak konuşma cümleleri
@export_multiline var satirlar: Array[String] = [
	"Haritadaki mor elmasları toplamamız gerekiyor!"
]
@export var tek_seferlik: bool = true

var _tetiklendi: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if tek_seferlik and _tetiklendi:
		return
	if not body.is_in_group("players"):
		return
		
	# Karakter filtresi (player_id: 1 = Light, 2 = Shadow)
	var pid: int = body.get("player_id") if body.get("player_id") != null else 1
	if tetikleyen == TetikleyenSecimi.SADECE_LIGHT and pid != 1:
		return
	if tetikleyen == TetikleyenSecimi.SADECE_SHADOW and pid != 2:
		return
		
	var kutu := get_tree().get_first_node_in_group("diyalog_kutusu")
	if kutu and kutu.has_method("diyalog_baslat"):
		_tetiklendi = true
		kutu.diyalog_baslat(konusan, satirlar)
