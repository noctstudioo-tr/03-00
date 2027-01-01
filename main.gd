extends Node2D

const PLAYER_SPEED := 250.0
var player_position := Vector2(900, 560)
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var joystick_active := false
var interaction_message := "Kadikoy'e hos geldin. Sol tarafta surukleyerek yuruyebilirsin."

func _process(delta: float) -> void:
    var direction := Vector2(
        Input.get_axis("ui_left", "ui_right"),
        Input.get_axis("ui_up", "ui_down")
    )
    if joystick_active:
        direction += joystick_vector
    if direction.length() > 1.0:
        direction = direction.normalized()
    player_position += direction * PLAYER_SPEED * delta
    player_position.x = clampf(player_position.x, 80.0, 1720.0)
    player_position.y = clampf(player_position.y, 150.0, 1020.0)
    queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < get_viewport_rect().size.x * 0.55:
            joystick_active = true
            joystick_origin = event.position
            joystick_vector = Vector2.ZERO
        elif not event.pressed:
            joystick_active = false
            joystick_vector = Vector2.ZERO
    elif event is InputEventScreenDrag and joystick_active:
        joystick_vector = ((event.position - joystick_origin) / 75.0).limit_length(1.0)
    elif event is InputEventMouseButton and event.pressed:
        if event.position.x > get_viewport_rect().size.x * 0.72:
            interaction_message = "Etkilesim: yakinda bir NPC veya mekan araniyor..."

func _draw() -> void:
    var view := get_viewport_rect().size
    var offset := player_position - view * 0.5
    draw_rect(Rect2(Vector2.ZERO, view), Color("#77766c"))

    # Temporary Kadikoy street blocks and roads.
    for row in range(-2, 6):
        for col in range(-2, 7):
            var p := Vector2(col * 330.0 + 110.0, row * 260.0 + 120.0) - offset
            var rect := Rect2(p, Vector2(230, 150))
            if rect.intersects(Rect2(Vector2.ZERO, view)):
                var palette := [Color("#a58c78"), Color("#b7a18a"), Color("#8f9185"), Color("#c0ad91")]
                draw_rect(rect, palette[abs(row * 7 + col * 3) % palette.size()])
                draw_rect(Rect2(p + Vector2(12, 18), Vector2(206, 7)), Color("#594f49"))
                for w in range(4):
                    draw_rect(Rect2(p + Vector2(20 + w * 48, 42), Vector2(24, 30)), Color("#52616a"))

    for y in range(-2, 7):
        var sy := y * 260.0 + 300.0 - offset.y
        draw_rect(Rect2(Vector2(0, sy), Vector2(view.x, 34)), Color("#4e4d49"))
        draw_rect(Rect2(Vector2(0, sy + 15), Vector2(view.x, 2)), Color("#d0c3a1"))
    for x in range(-2, 7):
        var sx := x * 330.0 + 225.0 - offset.x
        draw_rect(Rect2(Vector2(sx, 0), Vector2(34, view.y)), Color("#4e4d49"))

    # Player placeholder.
    var center := view * 0.5
    draw_circle(center + Vector2(0, 18), 13, Color(0, 0, 0, 0.25))
    draw_rect(Rect2(center + Vector2(-9, -12), Vector2(18, 25)), Color("#292b32"))
    draw_circle(center + Vector2(0, -19), 9, Color("#c58d6b"))
    draw_rect(Rect2(center + Vector2(-8, -31), Vector2(16, 5)), Color("#262329"))
    draw_string(ThemeDB.fallback_font, center + Vector2(-23, -42), "OSMAN", HORIZONTAL_ALIGNMENT_LEFT, 70, 12, Color.WHITE)

    # HUD.
    draw_rect(Rect2(Vector2(18, 16), Vector2(330, 76)), Color(0.08, 0.07, 0.08, 0.88))
    draw_string(ThemeDB.fallback_font, Vector2(34, 43), "03.00 | KADIKOY", HORIZONTAL_ALIGNMENT_LEFT, 290, 22, Color("#f0dfc5"))
    draw_string(ThemeDB.fallback_font, Vector2(34, 70), "OSMAN - SEVIYE 1   1.250 TL", HORIZONTAL_ALIGNMENT_LEFT, 300, 14, Color("#d7c5a8"))
    draw_rect(Rect2(Vector2(view.x - 205, 16), Vector2(187, 58)), Color(0.08, 0.07, 0.08, 0.88))
    draw_string(ThemeDB.fallback_font, Vector2(view.x - 188, 42), "22:40 | AKSAM", HORIZONTAL_ALIGNMENT_LEFT, 165, 16, Color("#f0dfc5"))
    draw_string(ThemeDB.fallback_font, Vector2(view.x - 188, 63), "Kadikoy / Moda", HORIZONTAL_ALIGNMENT_LEFT, 165, 12, Color("#d7c5a8"))

    # Touch joystick and interaction button.
    var joy := Vector2(105, view.y - 112)
    draw_circle(joy, 58, Color(0.08, 0.07, 0.08, 0.45))
    draw_circle(joy + joystick_vector * 28.0, 25, Color("#c8b69a"))
    var action := Vector2(view.x - 92, view.y - 100)
    draw_circle(action, 48, Color("#5a2a2d"))
    draw_string(ThemeDB.fallback_font, action + Vector2(-29, 6), "ETKILE", HORIZONTAL_ALIGNMENT_LEFT, 60, 13, Color.WHITE)
    draw_rect(Rect2(Vector2(18, view.y - 48), Vector2(view.x - 36, 30)), Color(0.08, 0.07, 0.08, 0.78))
    draw_string(ThemeDB.fallback_font, Vector2(30, view.y - 28), interaction_message, HORIZONTAL_ALIGNMENT_LEFT, view.x - 60, 13, Color("#f0dfc5"))
