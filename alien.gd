extends CharacterBody2D
## Devriye gezen uzaylı düşman.
## Platformda yürür, kenara veya duvara gelince durup döner. Bir oyuncuyu görünce
## uyarı verir (kollarını kaldırır), sonra koşarak kovalar.

enum State { PATROL, PAUSE, ALERT, CHASE, CELEBRATE }

@export var patrol_speed: float = 40.0
@export var chase_speed: float = 85.0
## 0 ise kenara veya duvara kadar yürür. Değer girersen başladığı yerin sağına ve
## soluna en fazla bu kadar piksel gider.
@export var patrol_range: float = 0.0
## Oyuncuyu kaç piksel öteden görebileceği.
@export var sight_range: float = 150.0
## Dönmeden önce bekleme süresi (saniye).
@export var pause_time: float = 1.0
## Oyuncuyu görünce kollarını kaldırıp durduğu süre (saniye).
@export var alert_time: float = 0.5
@export var start_facing_right: bool = true
## Sprite çizimde sağa bakıyor. Düşman ters yöne bakıyorsa bunu kapat.
@export var sprite_faces_right: bool = true

const VISION_HEIGHT := 40.0
const BEHIND_RANGE := 48.0
const LOSE_SIGHT_TIME := 1.5
const CELEBRATE_TIME := 0.7
const KILL_Y := 1600.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_area: Area2D = $HitArea

var state: State = State.PATROL
var direction: int = 1

var _timer: float = 0.0
var _lose_timer: float = 0.0
var _home_x: float = 0.0
var _target: Node2D = null
var _ledge_ray: RayCast2D
var _ezilme_alani: Area2D
var _carpisma_oldu: bool = false
var _ezildi: bool = false


func _ready() -> void:
	add_to_group("enemies")
	_home_x = global_position.x

	_ledge_ray = RayCast2D.new()
	_ledge_ray.target_position = Vector2(0.0, 14.0)
	_ledge_ray.collision_mask = 1
	add_child(_ledge_ray)

	_kafa_ezilme_alanini_kur()

	_set_direction(1 if start_facing_right else -1)
	if hit_area:
		hit_area.body_entered.connect(_on_hit_area_body_entered)
	_set_state(State.PATROL)


func _physics_process(delta: float) -> void:
	if _ezildi:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	match state:
		State.PATROL:
			_process_patrol()
		State.PAUSE:
			_process_pause(delta)
		State.ALERT:
			_process_alert(delta)
		State.CHASE:
			_process_chase(delta)
		State.CELEBRATE:
			_process_celebrate(delta)

	move_and_slide()
	_oyuncu_temasi_kontrol_et()
	_blok_ezme_kontrol_et()

	if global_position.y > KILL_Y:
		queue_free()


func _process_patrol() -> void:
	velocity.x = direction * patrol_speed
	_play("yuru")

	var seen := _find_visible_player()
	if seen != null:
		_target = seen
		_set_state(State.ALERT)
		return

	if _blocked_ahead() or _reached_range_limit():
		_set_state(State.PAUSE)


func _process_pause(delta: float) -> void:
	velocity.x = 0.0
	_play("bekle")

	var seen := _find_visible_player()
	if seen != null:
		_target = seen
		_set_state(State.ALERT)
		return

	_timer -= delta
	if _timer <= 0.0:
		_set_direction(-direction)
		_set_state(State.PATROL)


func _process_alert(delta: float) -> void:
	velocity.x = 0.0
	_play("uyar")
	if is_instance_valid(_target):
		_face_toward(_target.global_position.x)

	_timer -= delta
	if _timer <= 0.0:
		_set_state(State.CHASE)


func _process_chase(delta: float) -> void:
	var seen := _find_visible_player()
	if seen != null:
		_target = seen
		_lose_timer = 0.0
	else:
		_lose_timer += delta
		if _lose_timer >= LOSE_SIGHT_TIME:
			_target = null
			_set_state(State.PAUSE)
			return

	if is_instance_valid(_target):
		_face_toward(_target.global_position.x)

	var blocked := _blocked_ahead()
	if blocked:
		velocity.x = 0.0
		_play("bekle")
	else:
		velocity.x = direction * chase_speed
		_play("kos")


func _process_celebrate(delta: float) -> void:
	velocity.x = 0.0
	_play("uyar")
	_timer -= delta
	if _timer <= 0.0:
		_target = null
		_set_state(State.PAUSE)


func _set_state(new_state: State) -> void:
	state = new_state
	match new_state:
		State.PAUSE:
			_timer = pause_time
		State.ALERT:
			_timer = alert_time
		State.CHASE:
			_lose_timer = 0.0
		State.CELEBRATE:
			_timer = CELEBRATE_TIME


func _set_direction(new_direction: int) -> void:
	direction = new_direction
	_ledge_ray.position = Vector2(direction * 10.0, 0.0)
	sprite.flip_h = (direction < 0) == sprite_faces_right


func _face_toward(target_x: float) -> void:
	var distance_x := target_x - global_position.x
	if absf(distance_x) <= 4.0:
		return
	var wanted := 1 if distance_x > 0.0 else -1
	if wanted != direction:
		_set_direction(wanted)


## Önünde uçurum veya duvar var mı? Oyuncuları engel olarak saymaz.
func _blocked_ahead() -> bool:
	if not is_on_floor():
		return false
	_ledge_ray.force_raycast_update()
	if not _ledge_ray.is_colliding():
		return true

	var params := PhysicsTestMotionParameters2D.new()
	params.from = global_transform.translated(Vector2(0.0, -2.0))
	params.motion = Vector2(direction * 2.0, 0.0)
	var result := PhysicsTestMotionResult2D.new()

	if PhysicsServer2D.body_test_motion(get_rid(), params, result):
		var collider := result.get_collider()
		if collider is Node and (collider as Node).is_in_group("players"):
			return false
		return true

	return false


func _reached_range_limit() -> bool:
	if patrol_range <= 0.0:
		return false
	var offset := global_position.x - _home_x
	return absf(offset) >= patrol_range and (offset > 0.0) == (direction > 0)


## Görüş alanındaki en yakın oyuncuyu döndürür, yoksa null.
func _find_visible_player() -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group("players"):
		var player := node as Node2D
		if player == null:
			continue
		var offset := player.global_position - global_position
		if absf(offset.y) > VISION_HEIGHT or absf(offset.x) > sight_range:
			continue
		var in_front := offset.x * direction >= 0.0
		if not in_front and absf(offset.x) > BEHIND_RANGE:
			continue
		if not _has_line_of_sight(player):
			continue
		if absf(offset.x) < best_distance:
			best_distance = absf(offset.x)
			best = player
	return best


## Araya duvar veya zemin girmiyorsa true.
func _has_line_of_sight(target: Node2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position, 1)
	var exclude: Array[RID] = []
	for node in get_tree().get_nodes_in_group("players"):
		var body := node as CollisionObject2D
		if body != null:
			exclude.append(body.get_rid())
	query.exclude = exclude
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return hit.is_empty()


func _play(anim_name: StringName) -> void:
	if sprite.animation != anim_name or not sprite.is_playing():
		sprite.play(anim_name)


func _on_hit_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("players"):
		_oyuncuyu_oldur()


func _oyuncu_temasi_kontrol_et() -> void:
	if _carpisma_oldu or _ezildi:
		return

	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider is Node and (collider as Node).is_in_group("players"):
			_oyuncuyu_oldur()
			return

	if hit_area:
		for body in hit_area.get_overlapping_bodies():
			if body.is_in_group("players"):
				_oyuncuyu_oldur()
				return


func _oyuncuyu_oldur() -> void:
	if _carpisma_oldu or _ezildi:
		return
	_carpisma_oldu = true
	OlumEkrani.goster()


# --- BLOK ALTINDA EZİLME SİSTEMİ ---

func _kafa_ezilme_alanini_kur() -> void:
	var half_w := 7.0
	var top_y := -12.0

	for child in get_children():
		if child is CollisionShape2D and child.shape != null:
			var s: Shape2D = child.shape
			if s is RectangleShape2D:
				half_w = s.size.x * 0.5
				top_y = child.position.y - s.size.y * 0.5
			elif s is CapsuleShape2D:
				half_w = s.radius
				top_y = child.position.y - s.height * 0.5
			elif s is CircleShape2D:
				half_w = s.radius
				top_y = child.position.y - s.radius
			break

	_ezilme_alani = Area2D.new()
	_ezilme_alani.collision_layer = 0
	_ezilme_alani.collision_mask = collision_mask
	add_child(_ezilme_alani)

	var sensor_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(maxf(4.0, half_w * 1.2), 4.0)
	sensor_shape.shape = rect
	sensor_shape.position = Vector2(0.0, top_y - 1.5)
	_ezilme_alani.add_child(sensor_shape)


func _blok_ezme_kontrol_et() -> void:
	if _ezildi or _ezilme_alani == null:
		return

	for body in _ezilme_alani.get_overlapping_bodies():
		if body == self or body.is_in_group("players") or body.is_in_group("enemies"):
			continue

		if body is RigidBody2D and body.global_position.y < global_position.y:
			if body.linear_velocity.y > 5.0 or is_on_floor():
				_ezil()
				return


func _ezil() -> void:
	if _ezildi:
		return
	_ezildi = true

	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	for child in get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)

	if hit_area:
		hit_area.set_deferred("monitoring", false)
		hit_area.set_deferred("monitorable", false)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2(scale.x * 1.35, scale.y * 0.2), 0.14)
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	await tween.finished

	if is_instance_valid(self):
		queue_free()
