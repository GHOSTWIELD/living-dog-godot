@tool
class_name LivingDog
extends Node2D
## A dog drawn entirely in code: it breathes, blinks, wags and reacts to being petted.
## Change [member happiness] from your game and the tail, ear and eyes follow.

## Sent when the player clicks or taps the dog.
signal petted

const OUTLINE := Color("3d2b22")

## 0 = sad (low, slow tail), 1 = happy (high, fast tail).
@export_range(0.0, 1.0) var happiness := 0.8
@export var fur := Color("e8b04f")
@export var fur_dark := Color("c98a2e")
@export var muzzle := Color("f8d891")
@export var face_left := false
## Turn off to handle input yourself and call [method pet] from your code.
@export var click_to_pet := true

var _time := 0.0
var _wag_phase := 0.0
var _joy := 0.0 # 1 right after petting, then fades to 0


func _ready() -> void:
	_time = randf() * 3.0 # so several dogs don't blink together


func _process(delta: float) -> void:
	_time += delta
	_joy = maxf(0.0, _joy - delta * 0.8)
	_wag_phase += delta * lerpf(2.0, 14.0, _mood())
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not click_to_pet:
		return
	var click := event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = (make_input_local(click) as InputEventMouseButton).position
		if Rect2(-100, -170, 220, 175).has_point(point):
			pet()
			get_viewport().set_input_as_handled()


## Pet the dog: it hops, shows hearts and gets a little happier.
func pet(amount := 0.15) -> void:
	happiness = clampf(happiness + amount, 0.0, 1.0)
	_joy = 1.0
	petted.emit()


func _mood() -> float:
	return clampf(happiness + _joy * 0.5, 0.0, 1.0)


func _draw() -> void:
	var mood := _mood()
	var side := -1.0 if face_left else 1.0
	var breath := sin(_time * 2.5) * 2.0
	var hop := absf(sin(_joy * PI * 2.0)) * 16.0 * _joy

	_ellipse(Vector2(0, 4), Vector2(78, 10), Color(0, 0, 0, 0.15), false)

	# Tail: turns around the point where it joins the body. Happy tails sit higher.
	var wag := sin(_wag_phase) * lerpf(4.0, 28.0, mood)
	_part(Vector2(-55, -70 - hop), lerpf(-40.0, 30.0, mood) + wag, side)
	_ellipse(Vector2(-28, 0), Vector2(34, 9), fur_dark)

	# Legs and body, from back to front.
	_part(Vector2(0, -hop), 0.0, side)
	for x: float in [-38.0, 38.0]:
		_ellipse(Vector2(x, -20), Vector2(11, 24), fur)
	_ellipse(Vector2(0, -62 - breath), Vector2(64, 40), fur)

	# Head. The ear lifts when the dog is happy.
	var head := Vector2(62, -118 - breath * 1.5 - hop)
	_part(head, 0.0, side)
	_ellipse(Vector2.ZERO, Vector2(46, 42), fur)
	_part(head + Vector2(-26, -22), lerpf(5.0, 25.0, mood), side)
	_ellipse(Vector2(0, 24), Vector2(15, 30), fur_dark)

	# Face: eyes close when it blinks, and curve up when it is petted.
	_part(head, 0.0, side)
	_ellipse(Vector2(32, 14), Vector2(22, 15), muzzle)
	draw_circle(Vector2(50, 6), 7.0, OUTLINE)
	if _joy > 0.35:
		draw_arc(Vector2(12, -6), 8.0, PI, TAU, 12, OUTLINE, 4.0, true)
	elif fmod(_time, 3.0) < 0.12:
		draw_line(Vector2(5, -8), Vector2(19, -8), OUTLINE, 4.0, true)
	else:
		draw_circle(Vector2(12, -8), 6.0, OUTLINE)
		draw_circle(Vector2(14, -10), 2.0, Color.WHITE)

	draw_set_transform(Vector2.ZERO)
	if _joy > 0.0:
		for i in 3:
			var rise := (1.0 - _joy) * (60.0 + i * 18.0)
			_heart(Vector2((62 + (i - 1) * 34) * side, -175 - rise), 9.0 + i * 2.0, minf(1.0, _joy * 2.0))


## Move the drawing to a body part, mirrored when the dog faces left.
func _part(at: Vector2, degrees: float, side: float) -> void:
	draw_set_transform(Vector2(at.x * side, at.y), deg_to_rad(degrees) * side, Vector2(side, 1.0))


func _ellipse(center: Vector2, radius: Vector2, color: Color, outlined := true) -> void:
	var points := PackedVector2Array()
	for i in 33:
		points.append(center + Vector2.from_angle(TAU * i / 32.0) * radius)
	draw_colored_polygon(points.slice(0, 32), color)
	if outlined:
		draw_polyline(points, OUTLINE, 4.0, true)


func _heart(center: Vector2, size: float, alpha: float) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		points.append(center + Vector2(16.0 * pow(sin(a), 3.0),
				-(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) * size / 16.0)
	draw_colored_polygon(points, Color(0.94, 0.36, 0.42, alpha))
