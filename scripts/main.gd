extends Control

const BG := Color("#07131d")
const PANEL := Color("#10232e")
const RADAR := Color("#091b25")
const GRID := Color("#174452")
const GREEN := Color("#58e6a5")
const AMBER := Color("#ffc66d")
const RED := Color("#ff6878")
const WHITE := Color("#d8edf2")

var aircraft: Array[Dictionary] = []
var ground_units: Array[Dictionary] = []
var selected_id := ""
var elapsed := 0.0
var score := 100
var radar_rect := Rect2()
var info_label: Label
var status_label: Label
var traffic_label: Label
var message_label: Label

func _ready() -> void:
    get_window().title = "ATC Simulator | Atlanta Tower"
    _seed_traffic()
    _seed_ground_traffic()
    _build_ui()
    set_process(true)

func _build_ui() -> void:
    var header := Label.new()
    header.text = "ATLANTA / KATL                         TOWER CONTROL • TRAINING SIMULATION"
    header.position = Vector2(22, 16)
    header.add_theme_font_size_override("font_size", 19)
    header.add_theme_color_override("font_color", GREEN)
    add_child(header)

    var side := PanelContainer.new()
    side.anchor_left = 1.0
    side.anchor_right = 1.0
    side.anchor_top = 0.0
    side.anchor_bottom = 1.0
    side.offset_left = -315
    side.offset_right = -16
    side.offset_top = 62
    side.offset_bottom = -16
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = PANEL
    panel_style.border_color = Color("#24505b")
    panel_style.set_border_width_all(1)
    panel_style.set_corner_radius_all(9)
    panel_style.content_margin_left = 14
    panel_style.content_margin_right = 14
    panel_style.content_margin_top = 12
    panel_style.content_margin_bottom = 12
    side.add_theme_stylebox_override("panel", panel_style)
    add_child(side)

    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 8)
    side.add_child(col)

    _add_label(col, "AIRCRAFT CONTROL", 17, GREEN)
    info_label = _add_label(col, "No aircraft selected\nClick a target on the map.", 13, WHITE)
    info_label.custom_minimum_size.y = 112
    _add_separator(col)
    _add_label(col, "HEADING", 12, AMBER)
    _add_pair(col, "LEFT 15°", "RIGHT 15°", _turn.bind(-15), _turn.bind(15))
    _add_label(col, "ALTITUDE", 12, AMBER)
    _add_pair(col, "DESCEND 1,000", "CLIMB 1,000", _altitude.bind(-1000), _altitude.bind(1000))
    _add_label(col, "SPEED", 12, AMBER)
    _add_pair(col, "SLOW 20 KT", "FAST 20 KT", _speed.bind(-20), _speed.bind(20))

    var landing := Button.new()
    landing.text = "LANDING CLEARANCE"
    landing.custom_minimum_size.y = 36
    landing.pressed.connect(_clearance.bind("LANDING"))
    col.add_child(landing)

    var departure := Button.new()
    departure.text = "DEPARTURE CLEARANCE"
    departure.custom_minimum_size.y = 36
    departure.pressed.connect(_clearance.bind("DEPARTURE"))
    col.add_child(departure)

    _add_separator(col)
    _add_label(col, "GROUND CONTROL", 12, GREEN)
    var taxi := Button.new()
    taxi.text = "START TAXI"
    taxi.custom_minimum_size.y = 34
    taxi.pressed.connect(_taxi_start)
    col.add_child(taxi)
    var hold := Button.new()
    hold.text = "HOLD POSITION"
    hold.custom_minimum_size.y = 34
    hold.pressed.connect(_taxi_hold)
    col.add_child(hold)

    _add_separator(col)
    status_label = _add_label(col, "STATUS: NORMAL", 13, GREEN)
    traffic_label = _add_label(col, "", 13, WHITE)
    message_label = _add_label(col, "Select an aircraft to issue commands.", 12, AMBER)
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_label.custom_minimum_size.y = 52
    _add_separator(col)
    _add_label(col, "ATL AIRFIELD", 12, GREEN)
    _add_label(col, "Five parallel runways\nCentral terminal • Concourses T, A–F\nSchematic layout — not for navigation.", 11, Color("#91aeb8"))

func _add_label(parent: VBoxContainer, value: String, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    parent.add_child(label)
    return label

func _add_separator(parent: VBoxContainer) -> void:
    parent.add_child(HSeparator.new())

func _add_pair(parent: VBoxContainer, first_text: String, second_text: String, first_action: Callable, second_action: Callable) -> void:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 5)
    parent.add_child(row)
    var a := Button.new()
    a.text = first_text
    a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    a.pressed.connect(first_action)
    row.add_child(a)
    var b := Button.new()
    b.text = second_text
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.pressed.connect(second_action)
    row.add_child(b)

func _seed_traffic() -> void:
    aircraft = [
        _new_aircraft("DAL421", Vector2(0.10, 0.17), 90, 7000, 220, "ARRIVAL", "08L"),
        _new_aircraft("SWA208", Vector2(0.86, 0.28), 270, 9000, 240, "ARRIVAL", "09R"),
        _new_aircraft("UAL715", Vector2(0.12, 0.75), 90, 4000, 190, "ARRIVAL", "10"),
        _new_aircraft("AAL930", Vector2(0.90, 0.82), 270, 11000, 250, "ARRIVAL", "09L"),
        _new_aircraft("JBU612", Vector2(0.48, 0.08), 180, 3000, 160, "DEPARTURE", "08R")
    ]

func _seed_ground_traffic() -> void:
    ground_units = [
        {"id": "DAL308", "p": Vector2(0.30, 0.612), "moving": false, "destination": "08L"},
        {"id": "FFT522", "p": Vector2(0.68, 0.612), "moving": false, "destination": "09R"},
        {"id": "UPS814", "p": Vector2(0.44, 0.612), "moving": false, "destination": "10"}
    ]

func _new_aircraft(callsign: String, p: Vector2, hdg: float, alt: int, spd: int, kind: String, runway: String) -> Dictionary:
    return {"id": callsign, "p": p, "heading": hdg, "alt": alt, "speed": spd, "kind": kind, "runway": runway, "clearance": "NONE", "trail": []}

func _process(delta: float) -> void:
    elapsed += delta
    for g in ground_units:
        if g.moving:
            g.p.x = minf(0.88, g.p.x + delta * 0.035)
            if g.p.x >= 0.88:
                g.moving = false
    for a in aircraft:
        var angle := deg_to_rad(float(a.heading))
        var direction := Vector2(sin(angle), -cos(angle))
        a.p = (a.p + direction * (float(a.speed) / 42000.0) * delta).clamp(Vector2(0.035, 0.035), Vector2(0.965, 0.965))
        if a.trail.is_empty() or a.trail[-1].distance_to(a.p) > 0.012:
            a.trail.append(a.p)
            if a.trail.size() > 18:
                a.trail.pop_front()
    _update_status()
    _refresh_panel()
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), BG)
    radar_rect = Rect2(20, 62, maxf(300.0, size.x - 355.0), maxf(300.0, size.y - 82.0))
    draw_rect(radar_rect, RADAR)
    _draw_grid()
    _draw_airport()
    _draw_aircraft()
    draw_string(ThemeDB.fallback_font, radar_rect.position + Vector2(12, 22), "N ↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GREEN)
    draw_string(ThemeDB.fallback_font, radar_rect.position + Vector2(12, radar_rect.size.y - 12), "KATL • ATLANTA, GEORGIA • SIMULATED TRAFFIC", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7296a1"))

func _draw_grid() -> void:
    var c := radar_rect.position + radar_rect.size * 0.5
    var r := minf(radar_rect.size.x, radar_rect.size.y) * 0.43
    for i in range(1, 5):
        draw_arc(c, r * float(i) / 4.0, 0, TAU, 96, GRID, 1.0)
    draw_line(Vector2(c.x, radar_rect.position.y), Vector2(c.x, radar_rect.end.y), GRID, 1.0)
    draw_line(Vector2(radar_rect.position.x, c.y), Vector2(radar_rect.end.x, c.y), GRID, 1.0)

func _draw_airport() -> void:
    # Simplified ATL-inspired airfield. Five east-west parallel runways.
    # This is a schematic game map, not a navigational chart.
    var x0 := radar_rect.position.x + radar_rect.size.x * 0.10
    var x1 := radar_rect.position.x + radar_rect.size.x * 0.90
    var width := x1 - x0
    var runway_h := 13.0
    var ys := [
        radar_rect.position.y + radar_rect.size.y * 0.17,
        radar_rect.position.y + radar_rect.size.y * 0.29,
        radar_rect.position.y + radar_rect.size.y * 0.60,
        radar_rect.position.y + radar_rect.size.y * 0.72,
        radar_rect.position.y + radar_rect.size.y * 0.86
    ]
    var names := ["08L / 26R", "08R / 26L", "09L / 27R", "09R / 27L", "10 / 28"]
    for i in range(ys.size()):
        var y: float = ys[i]
        draw_rect(Rect2(x0, y - runway_h * 0.5, width, runway_h), Color("#65747a"))
        draw_line(Vector2(x0 + 5, y), Vector2(x1 - 5, y), Color("#dce4e2"), 1.0)
        for mark in range(1, 24):
            var mx := x0 + width * float(mark) / 24.0
            draw_line(Vector2(mx, y - 3), Vector2(mx, y + 3), Color("#e6ece9"), 1.0)
        draw_string(ThemeDB.fallback_font, Vector2(x0 + 4, y - 10), names[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, WHITE)

    # Simplified taxiway spines and connectors
    var taxi := Color("#c3a65b")
    for y in ys:
        draw_line(Vector2(x0 + 8, y + 12), Vector2(x1 - 8, y + 12), taxi, 2.0)
    for frac in [0.20, 0.36, 0.52, 0.68, 0.84]:
        var xx := x0 + width * frac
        draw_line(Vector2(xx, ys[0] + 12), Vector2(xx, ys[4] + 12), taxi, 2.0)

    # Central terminal between north and south runway pairs
    var tx := radar_rect.position.x + radar_rect.size.x * 0.50
    var ty := radar_rect.position.y + radar_rect.size.y * 0.445
    draw_rect(Rect2(tx - 68, ty - 22, 136, 44), Color("#294b59"), true)
    draw_rect(Rect2(tx - 68, ty - 22, 136, 44), Color("#8db2bd"), false, 1.5)
    draw_string(ThemeDB.fallback_font, Vector2(tx - 31, ty + 4), "TERMINAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, WHITE)
    var concourses := ["T", "A", "B", "C", "D", "E", "F"]
    for i in range(concourses.size()):
        var cx := tx - 120 + float(i) * 40.0
        draw_line(Vector2(cx, ty - 2), Vector2(cx, ty - 35), Color("#6e9eab"), 3.0)
        draw_circle(Vector2(cx, ty - 35), 7.0, Color("#315b69"))
        draw_string(ThemeDB.fallback_font, Vector2(cx - 3, ty - 31), concourses[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, WHITE)
    draw_string(ThemeDB.fallback_font, Vector2(tx - 66, ty + 61), "ATL TERMINAL COMPLEX", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, AMBER)

func _draw_aircraft() -> void:
    for a in aircraft:
        var point := _to_screen(a.p)
        var color: Color = GREEN if a.kind == "ARRIVAL" else AMBER
        if a.id == selected_id:
            draw_arc(point, 18, 0, TAU, 36, Color.WHITE, 2.0)
        for i in range(1, a.trail.size()):
            draw_line(_to_screen(a.trail[i - 1]), _to_screen(a.trail[i]), Color(color, 0.35), 1.0)
        draw_circle(point, 5.5, color)
        var angle := deg_to_rad(float(a.heading))
        draw_line(point, point + Vector2(sin(angle), -cos(angle)) * 21.0, color, 2.0)
        draw_string(ThemeDB.fallback_font, point + Vector2(10, -8), str(a.id), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, WHITE)
        draw_string(ThemeDB.fallback_font, point + Vector2(10, 8), "%03d  %d ft" % [int(a.heading) % 360, int(a.alt)], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, color)

func _draw_ground_units() -> void:
    for g in ground_units:
        var p := _to_screen(g.p)
        var c := AMBER if g.moving else Color("#82c9e8")
        if g.id == selected_id:
            draw_arc(p, 15, 0, TAU, 32, WHITE, 2.0)
        draw_rect(Rect2(p - Vector2(6, 4), Vector2(12, 8)), c)
        draw_string(ThemeDB.fallback_font, p + Vector2(9, -5), str(g.id), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, WHITE)

func _to_screen(p: Vector2) -> Vector2:
    return radar_rect.position + Vector2(p.x * radar_rect.size.x, p.y * radar_rect.size.y)

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and radar_rect.has_point(event.position):
        var nearest := ""
        var best := 24.0
        for g in ground_units:
            var gd := _to_screen(g.p).distance_to(event.position)
            if gd < best:
                best = gd
                nearest = str(g.id)
        for a in aircraft:
            var d := _to_screen(a.p).distance_to(event.position)
            if d < best:
                best = d
                nearest = str(a.id)
        if nearest != "":
            selected_id = nearest
            message_label.text = "Selected " + nearest
            _refresh_panel()

func _selected_ground() -> Dictionary:
    for g in ground_units:
        if g.id == selected_id:
            return g
    return {}

func _selected() -> Dictionary:
    for a in aircraft:
        if a.id == selected_id:
            return a
    return {}

func _turn(degrees: int) -> void:
    var a := _selected()
    if not _selected_ground().is_empty():
        _set_message("Ground aircraft: use Ground Control commands.")
        return
    if a.is_empty():
        _set_message("Select an aircraft first.")
        return
    a.heading = fposmod(float(a.heading) + degrees, 360.0)
    _set_message("%s: heading %03d°" % [a.id, int(a.heading)])

func _altitude(change: int) -> void:
    var a := _selected()
    if a.is_empty():
        _set_message("Select an aircraft first.")
        return
    a.alt = clampi(int(a.alt) + change, 1000, 39000)
    _set_message("%s: altitude %d ft" % [a.id, int(a.alt)])

func _speed(change: int) -> void:
    var a := _selected()
    if a.is_empty():
        _set_message("Select an aircraft first.")
        return
    a.speed = clampi(int(a.speed) + change, 120, 420)
    _set_message("%s: speed %d kt" % [a.id, int(a.speed)])

func _taxi_start() -> void:
    var g := _selected_ground()
    if g.is_empty():
        _set_message("Select a ground aircraft first.")
        return
    g.moving = true
    _set_message("%s: taxi movement started in the simulation." % g.id)

func _taxi_hold() -> void:
    var g := _selected_ground()
    if g.is_empty():
        _set_message("Select a ground aircraft first.")
        return
    g.moving = false
    _set_message("%s: hold position." % g.id)

func _clearance(kind: String) -> void:
    var a := _selected()
    if a.is_empty():
        _set_message("Select an aircraft first.")
        return
    a.clearance = kind
    _set_message("%s: %s clearance recorded in this game." % [a.id, kind])

func _set_message(value: String) -> void:
    message_label.text = value
    queue_redraw()

func _update_status() -> void:
    var conflict := false
    for i in range(aircraft.size()):
        for j in range(i + 1, aircraft.size()):
            if aircraft[i].p.distance_to(aircraft[j].p) < 0.065:
                conflict = true
    if is_instance_valid(status_label):
        status_label.text = "STATUS: TRAFFIC ALERT" if conflict else "STATUS: NORMAL"
        status_label.add_theme_color_override("font_color", RED if conflict else GREEN)

func _refresh_panel() -> void:
    if not is_instance_valid(info_label):
        return
    var g := _selected_ground()
    var a := _selected()
    if not g.is_empty():
        info_label.text = "CALLSIGN: %s\nTYPE: GROUND\nDESTINATION: RWY %s\nSTATUS: %s" % [g.id, g.destination, "TAXIING" if g.moving else "HOLDING"]
    elif a.is_empty():
        info_label.text = "No aircraft selected\nClick a target on the map."
    else:
        info_label.text = "CALLSIGN: %s\nTYPE: %s\nASSIGNED RWY: %s\nHEADING: %03d°\nALTITUDE: %d ft\nSPEED: %d kt\nCLEARANCE: %s" % [
            a.id, a.kind, a.runway, int(a.heading), int(a.alt), int(a.speed), a.clearance
        ]
    if is_instance_valid(traffic_label):
        traffic_label.text = "TRAFFIC: %d aircraft\nSCORE: %d\nSESSION: %02d:%02d" % [
            aircraft.size() + ground_units.size(), score, int(elapsed) / 60, int(elapsed) % 60
        ]
