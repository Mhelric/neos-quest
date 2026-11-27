class_name StairSlope
extends Area2D
## A diagonal flight of carved steps down the side of a plateau (the 3x4
## hillside slopes in cliff_stairs_16px.png).
##
## On the steps Neo walks a "lane": the full height of the planks, from the
## lowest plank's top down to their bottom edge (the grass lip at the ends),
## as a band that follows the diagonal. Left and right walk him along it: each px sideways also moves him
## the stairs' slope up or down, so his height in the lane never changes and
## walking back brings him exactly to where he started (no drift, no centring).
## Up and down move him within the lane; its edges are plain walls, and a
## fresh push past one mid-flight hops him off (down: onto the ground in front
## of the cliff, up: onto the ground behind the steps). He steps on at either
## end, from the plateau at the top or from the ground at the foot, anywhere
## across the lane's height: the lane runs flat for APRON px past each end.
## Only left / right climbs: up or down never pulls him onto the steps.
##
## Behind the steps (ground level): Neo walks down to a straight "behind"
## line just above the plateau's front edge (one step lower at the lowest
## plank) and stops there like at any wall, without sliding. The planks are
## redrawn as solid, Y-sorted overlay slices, so they hide exactly the part
## of him they cover. That line and the plateau edge above it are on the
## StairSide layer (10), switched off for Neo while he's on the stairs. The
## solid cliff under the flight (layer 1) blocks everyone, peas included.

## Collision layer 10: walls that only block Neo while he's off the stairs.
const STAIR_SIDE: int = 1 << 9
## Speed on the steps compared with walking.
const SPEED_SCALE: float = 0.95
## The lane, as vertical offsets (px) from the diagonal through the two ends:
## from the lowest plank's top down to the grass lip under the planks.
const LANE_TOP: float = -11.0
const LANE_BOTTOM: float = 13.0
## Along the flight his boots stay on the planks: the lane's bottom rises to
## this offset. The planks' bottom edge (their green lip) is a sawtooth 7.7 to
## 12.9 px below the diagonal; with his boots 3 px each side of his feet, the
## uphill boot reaches over the next plank's lip unless his feet stay 5 px
## below the diagonal or less.
const FLIGHT_BOTTOM: float = 5.0
## At the foot the lane's bottom eases from LANE_BOTTOM at the apron's outer
## edge up to FLIGHT_BOTTOM this far (px) onto the planks: stepping on low
## lifts him onto the steps as he walks in, instead of blocking him.
const BOTTOM_EASE_END: float = 1.0
## At the top the plateau keeps the full LANE_BOTTOM (as before), and so does
## the flight up to TOP_EASE_START px from its top end; from there it follows
## the top plank's flat lip down to FLIGHT_BOTTOM at TOP_EASE_END px.
const TOP_EASE_START: float = 2.0
const TOP_EASE_END: float = 12.0
## Walking up along the planks' bottom edge, his feet follow the top plank's
## edge down to this offset: the lowest spot on the plateau there (its front
## edge keeps him a little above LANE_BOTTOM).
const TOP_FOLLOW_LOW: float = 12.0
## How fast (px/s) he's lifted when he's lower than the lane's bottom there.
const LIFT_SPEED: float = 180.0
## The cliff under the flight starts this far below the diagonal, so Neo's
## feet (4 px each side of him) clear it anywhere in the lane.
const FACE_DROP: float = 17.0
## The lane runs flat this far (px) past each end, where Neo steps on and off.
const APRON: float = 6.0
## Hops off only this far (px, sideways) from either end of the flight.
const HOP_MARGIN: float = 9.0
## Thickness of the StairSide line behind the steps.
const BEHIND_DEPTH: float = 4.0

var top: Vector2
var bottom: Vector2
var half_width: float = 8.5
## Unit vector from the top end down to the bottom end.
var axis: Vector2 = Vector2.DOWN
var length: float = 1.0
var under_to_y: float = 0.0
## dy/dx of the flight.
var slope: float = 0.0
var _overlays: Array[Sprite2D] = []
## Column x (parent coordinates, left edge) -> the behind line's y there.
var _behind: Dictionary = {}
var _captured: Node2D = null
## A hop needs a fresh up/down press on the flight: holding down from the top
## end doesn't throw Neo off the cliff when he reaches the lane's edge.
var _hop_armed: bool = false
var _candidates: Array[Node2D] = []
## How low he was when the top plank's edge lifted him (-INF: it didn't).
## Walking up along the planks' bottom edge he follows the top plank's edge
## down onto the plateau as before, to no lower than this when it's set, so
## he's back on the plateau exactly as low as he left it.
var _top_low: float = -INF


## `art` / `art_region`: the slope block's pixels (48x64) at `block_origin`
## (parent coordinates), used for the overlay and the behind line.
## `behind_y`: the behind line's y (a little above the plateau's front edge);
## `edge_x`: the plateau's side edge, where the behind line ends.
static func make(parent: Node, node_name: String, top_end: Vector2, bottom_end: Vector2, hw: float,
		under_y: float, art: Texture2D, art_region: Rect2i, block_origin: Vector2,
		behind_y: float, edge_x: float) -> StairSlope:
	var s := StairSlope.new()
	s.name = node_name
	s.top = top_end
	s.bottom = bottom_end
	s.half_width = hw
	s.under_to_y = under_y
	s._build()
	s._build_planks(art, art_region, block_origin, behind_y, edge_x)
	parent.add_child(s, true)
	return s


## The diagonal's y at `x` (flat past either end).
func path_y(x: float) -> float:
	var xc: float = clampf(x, minf(top.x, bottom.x), maxf(top.x, bottom.x))
	return top.y + (xc - top.x) * slope


## Neo's height in the lane: px below the diagonal (LANE_TOP..LANE_BOTTOM).
func lane_offset(pos: Vector2) -> float:
	return pos.y - path_y(pos.x)


## The lane's bottom edge at `x`: FLIGHT_BOTTOM along the planks, easing
## to LANE_BOTTOM across the foot's apron and over the top plank.
func lane_bottom(x: float) -> float:
	var ub: float = (x - bottom.x) * _inward()
	var ut: float = (top.x - x) * _inward()
	var at_foot: float = lerpf(LANE_BOTTOM, FLIGHT_BOTTOM, clampf((ub + APRON) / (APRON + BOTTOM_EASE_END), 0.0, 1.0))
	var at_top: float = lerpf(LANE_BOTTOM, FLIGHT_BOTTOM, clampf((ut - TOP_EASE_START) / (TOP_EASE_END - TOP_EASE_START), 0.0, 1.0))
	return maxf(at_foot, at_top)


## +1 when the top end is to the right of the bottom end (a west slope).
func _inward() -> float:
	return signf(top.x - bottom.x)


## The outer edges of the top and bottom aprons (x).
func top_apron_x() -> float:
	return top.x + _inward() * APRON


func bottom_apron_x() -> float:
	return bottom.x - _inward() * APRON


func _build() -> void:
	axis = (bottom - top).normalized()
	length = top.distance_to(bottom)
	slope = (bottom.y - top.y) / (bottom.x - top.x)
	y_sort_enabled = true
	collision_layer = 0
	collision_mask = 2  # Player body
	monitorable = false
	# Sensor: the lane and its aprons, a few px larger all round.
	var grow: float = 3.0
	var ta: float = top_apron_x() + _inward() * grow
	var ba: float = bottom_apron_x() - _inward() * grow
	var poly := CollisionPolygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(ba, bottom.y + LANE_TOP - grow), Vector2(bottom.x, bottom.y + LANE_TOP - grow),
		Vector2(top.x, top.y + LANE_TOP - grow), Vector2(ta, top.y + LANE_TOP - grow),
		Vector2(ta, top.y + LANE_BOTTOM + grow), Vector2(top.x, top.y + LANE_BOTTOM + grow),
		Vector2(bottom.x, bottom.y + LANE_BOTTOM + grow), Vector2(ba, bottom.y + LANE_BOTTOM + grow)])
	add_child(poly)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	# The cliff under the flight, from FACE_DROP below the diagonal down to
	# the ground line (blocks everyone). It starts just past the lowest step,
	# so the foot is free, and reaches a few px onto the plateau's corner,
	# where the plateau's own face takes over.
	var face := StaticBody2D.new()
	face.name = "Face"
	face.collision_layer = 1
	face.collision_mask = 0
	var x0: float = bottom.x + _inward() * 4.5
	var x1: float = top.x + _inward() * 5.0
	var fill := CollisionPolygon2D.new()
	fill.polygon = PackedVector2Array([
		Vector2(x0, path_y(x0) + FACE_DROP), Vector2(top.x, top.y + FACE_DROP), Vector2(x1, top.y + FACE_DROP),
		Vector2(x1, maxf(top.y + FACE_DROP, under_to_y)), Vector2(x0, maxf(path_y(x0) + FACE_DROP, under_to_y))])
	face.add_child(fill)
	add_child(face)


## Reads the plank pixels of the slope block: builds the overlay slices (each
## column copied solid from its first plank pixel down, so nothing of Neo
## shows through gaps) and the behind line (StairSide), which runs at
## `behind_y`, or at the plank top where a low plank starts lower.
func _build_planks(art: Texture2D, region: Rect2i, origin: Vector2, behind_y: float, edge_x: float) -> void:
	if art == null:
		return
	var src: Image = art.get_image()
	if src.is_compressed():
		src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	var img: Image = Image.create(region.size.x, region.size.y, false, Image.FORMAT_RGBA8)
	var grass: Array[Color] = [Color8(109, 163, 94), Color8(143, 199, 116), Color8(78, 130, 76), Color8(184, 222, 144), Color8(51, 94, 67)]
	var west: bool = axis.x < 0.0
	var n: Vector2 = axis.orthogonal()
	var low: Vector2 = n if n.y > 0.0 else -n
	var col_line: Array[float] = []
	var firsts: Array[int] = []
	var lasts: Array[int] = []
	for x: int in region.size.x:
		var first: int = -1
		var last: int = -1
		for y: int in region.size.y:
			var p := origin + Vector2(x + 0.5, y + 0.5)
			var rel: Vector2 = p - top
			var u: float = rel.dot(axis)
			if u < -2.0 or u > length + 3.0 or absf(rel.dot(low)) > half_width + 2.5:
				continue
			var c: Color = src.get_pixel(region.position.x + x, region.position.y + y)
			if c.a < 0.5:
				continue
			var is_grass: bool = false
			for g: Color in grass:
				if c.is_equal_approx(g):
					is_grass = true
					break
			if not is_grass:
				if first < 0:
					first = y
				last = y
		var cx: float = origin.x + x
		var off_plateau: bool = (cx + 1.0 <= edge_x) if west else (cx >= edge_x)
		if first < 0 or not off_plateau:
			col_line.append(-1.0)
		else:
			col_line.append(maxf(behind_y, origin.y + first))
		firsts.append(first)
		lasts.append(last)
		if first < 0:
			continue
		for y: int in range(first, last + 1):
			var c: Color = src.get_pixel(region.position.x + x, region.position.y + y)
			if c.a >= 0.5:
				img.set_pixel(x, y, c)
	# The planks' outline: the green caps on their tops and the edges down
	# their sides share the grass's colours, so they are found as anything
	# but plain grass within EDGE px of a plank. They hide Neo too, so the
	# steps keep their outline when he's behind them. Each edge column sorts
	# with the plank next to it (it gets no wall of its own).
	const EDGE: int = 3
	var col_sort: Array[float] = []
	for x: int in region.size.x:
		var lo: int = region.size.y
		var hi: int = -1
		var near_line: float = -1.0
		var near_dx: int = EDGE + 1
		for dx: int in range(-EDGE, EDGE + 1):
			var xx: int = x + dx
			if xx < 0 or xx >= region.size.x or firsts[xx] < 0:
				continue
			lo = mini(lo, firsts[xx] - EDGE)
			hi = maxi(hi, lasts[xx])
			if col_line[xx] >= 0.0 and absi(dx) < near_dx:
				near_dx = absi(dx)
				near_line = col_line[xx]
		col_sort.append(col_line[x] if col_line[x] >= 0.0 else (near_line if firsts[x] < 0 and near_line >= 0.0 else behind_y))
		for y: int in range(maxi(lo, 0), mini(hi, region.size.y - 1) + 1):
			if firsts[x] >= 0 and y >= firsts[x] and y <= lasts[x]:
				continue
			var c: Color = src.get_pixel(region.position.x + x, region.position.y + y)
			if c.a >= 0.5 and not c.is_equal_approx(grass[0]):
				img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	var wall := StaticBody2D.new()
	wall.name = "Behind"
	wall.collision_layer = STAIR_SIDE
	wall.collision_mask = 0
	add_child(wall)
	# One wall piece per run of plank columns with the same line.
	var x0: int = 0
	while x0 < region.size.x:
		var line: float = col_line[x0]
		var x1: int = x0 + 1
		while x1 < region.size.x and col_line[x1] == line:
			x1 += 1
		if line >= 0.0:
			for x: int in range(x0, x1):
				_behind[int(origin.x) + x] = line
			var shape := CollisionShape2D.new()
			var box := RectangleShape2D.new()
			box.size = Vector2(x1 - x0, BEHIND_DEPTH)
			shape.shape = box
			shape.position = Vector2(origin.x + (x0 + x1) * 0.5, line + BEHIND_DEPTH * 0.5)
			wall.add_child(shape)
		x0 = x1
	# One overlay slice per run of columns that sort at the same y.
	x0 = 0
	while x0 < region.size.x:
		var sort_y: float = col_sort[x0]
		var x1: int = x0 + 1
		while x1 < region.size.x and col_sort[x1] == sort_y:
			x1 += 1
		var slice := Sprite2D.new()
		slice.name = "Steps%d" % x0
		slice.texture = tex
		slice.region_enabled = true
		slice.region_rect = Rect2(x0, 0, x1 - x0, region.size.y)
		slice.centered = false
		slice.position = Vector2(origin.x + x0, sort_y)
		slice.offset = Vector2(0, origin.y - sort_y)
		add_child(slice)
		_overlays.append(slice)
		x0 = x1


## The behind line's y at `x` (INF where there is none).
func behind_line_y(x: float) -> float:
	return float(_behind.get(floori(x), INF))


func is_captured(body: Node2D) -> bool:
	return _captured == body


## Called by Player every physics frame while he's on the flight. Turns his
## own velocity (walk, run or roll) into lane movement.
func guide(player: Node2D, velocity: Vector2, input: Vector2) -> Vector2:
	var p: Vector2 = player.global_position
	var lo_x: float = minf(top.x, bottom.x)
	var hi_x: float = maxf(top.x, bottom.x)
	if absf(input.y) < 0.5:
		_hop_armed = true
	# Pushing up or down past the lane's edge mid-flight hops him off.
	var d: float = lane_offset(p)
	var mid_flight: bool = p.x > lo_x + HOP_MARGIN and p.x < hi_x - HOP_MARGIN
	var state: Variant = player.get(&"state")
	var free_state: bool = not (state is int) or int(state) <= 1  # IDLE or MOVE
	if _hop_armed and mid_flight and free_state and absf(input.y) >= 0.8 and absf(input.x) < 0.35:
		var down: bool = input.y > 0.0
		if (down and d >= lane_bottom(p.x) - 0.5) or (not down and d <= LANE_TOP + 0.5):
			var land: Vector2 = _hop_target(player, down)
			if land != Vector2.INF and player.has_method(&"ledge_hop"):
				_release(player)
				# Both edges are ground level: the field in front, the grass behind.
				player.call(&"ledge_hop", land, 0)
				return Vector2.ZERO
	var dt: float = get_physics_process_delta_time()
	if dt <= 0.0:
		return Vector2.ZERO
	# Sideways speed walks the diagonal at the same pace (slower sideways
	# where it climbs); the step follows the diagonal exactly, so his height
	# in the lane stays put. Up/down speed moves him within the lane.
	var hx: float = velocity.x * SPEED_SCALE
	var ahead: float = p.x + signf(velocity.x) * 0.5
	if ahead > lo_x and ahead < hi_x:
		hx /= sqrt(1.0 + slope * slope)
	var rise: float = (path_y(p.x + hx * dt) - path_y(p.x)) / dt
	var v := Vector2(hx, rise + velocity.y * SPEED_SCALE)
	var nxt: Vector2 = p + v * dt
	# Off either end of the lane: back to plain walking.
	if (nxt.x - top_apron_x()) * _inward() > 0.0 or (bottom_apron_x() - nxt.x) * _inward() > 0.0:
		_release(player)
		return velocity
	var nd: float = nxt.y - path_y(nxt.x)
	var nb: float = lane_bottom(nxt.x)
	if nd < LANE_TOP or nd > nb:
		var on_apron: bool = nxt.x <= lo_x or nxt.x >= hi_x
		if on_apron and absf(velocity.y) > 1.0 and _clear_off(player, p + velocity * dt):
			# Up or down off an apron steps him off onto the plateau or the
			# ground there, where nothing (a plank, the plateau's rim) is in
			# the way.
			_release(player)
			return velocity
		# Anywhere else the lane's edge is a plain wall: no sliding.
		# Lower than the bottom edge (he stepped on low at an end): he's
		# lifted onto the planks smoothly as he walks in.
		var target: float = clampf(nd, LANE_TOP, nb)
		if nd > nb:
			target = maxf(nb, minf(nd, d - LIFT_SPEED * dt))
			if (top.x - nxt.x) * _inward() < TOP_EASE_END:
				_top_low = maxf(_top_low, nd)
		v.y = (path_y(nxt.x) + target - p.y) / dt
	elif absf(velocity.y) < 1.0 and d >= lane_bottom(p.x) - 0.25 and nb > nd 			and (top.x - nxt.x) * _inward() < TOP_EASE_END:
		# Walking up along the planks' bottom edge: over the top plank his
		# feet follow its edge down, as low as before on the plateau.
		var low: float = minf(_top_low, TOP_FOLLOW_LOW) if _top_low > -INF else TOP_FOLLOW_LOW
		if low > nd:
			v.y = (path_y(nxt.x) + minf(nb, low) - p.y) / dt
	return v


## True when the player's feet at `pos` would touch nothing he collides with
## off the stairs (the StairSide walls included).
func _clear_off(player: Node2D, pos: Vector2) -> bool:
	var feet: CollisionShape2D = player.get_node_or_null(^"FeetCollision") as CollisionShape2D
	if feet == null or feet.shape == null or not (player is CollisionObject2D):
		return true
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = feet.shape
	q.transform = Transform2D(0.0, pos + feet.position)
	q.collision_mask = (player as CollisionObject2D).collision_mask | STAIR_SIDE
	q.exclude = [(player as CollisionObject2D).get_rid()]
	for hit: Dictionary in get_world_2d().direct_space_state.intersect_shape(q, 4):
		if not (hit.get("collider") is CharacterBody2D):
			return false
	return true


## Where a hop off the side lands: on the ground in front of the cliff
## (down) or just behind the behind line (up). INF when that spot is blocked.
func _hop_target(player: Node2D, down: bool) -> Vector2:
	var p: Vector2 = player.global_position
	var land: Vector2
	if down:
		land = Vector2(p.x, maxf(under_to_y, p.y) + 7.0)
	else:
		var line: float = behind_line_y(p.x)
		if line == INF:
			return Vector2.INF
		land = Vector2(p.x, minf(line - 6.0, p.y - 8.0))
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var q := PhysicsPointQueryParameters2D.new()
	q.position = land
	q.collision_mask = 1 | STAIR_SIDE
	q.exclude = [(player as CollisionObject2D).get_rid()] if player is CollisionObject2D else []
	for hit: Dictionary in space.intersect_point(q, 4):
		if not (hit.get("collider") is CharacterBody2D):
			return Vector2.INF
	return land


func _physics_process(_delta: float) -> void:
	# Someone already on the sensor (standing on an apron) steps onto the
	# lane once a capture rule allows it.
	for body: Node2D in _candidates:
		if is_instance_valid(body) and _captured == null and _can_step_on(body):
			_capture(body)


## Neo steps on at an end of the lane, anywhere across its height: on the top
## apron from the plateau, or on the bottom apron from the ground. Never from
## behind the steps or from the cliff in front (they aren't at the ends).
func _can_step_on(body: Node2D) -> bool:
	var p: Vector2 = body.global_position
	var d: float = lane_offset(p)
	if d < LANE_TOP or d > LANE_BOTTOM:
		return false
	var height: Variant = body.get(&"ground_height")
	var on_top: bool = (p.x - top.x) * _inward() >= -1.0 and (p.x - top_apron_x()) * _inward() <= 0.0
	var on_bottom: bool = (bottom.x - p.x) * _inward() >= -1.0 and (bottom_apron_x() - p.x) * _inward() <= 0.0
	if on_top:
		return not (height is int) or height == 1
	if on_bottom:
		return not (height is int) or height == 0
	return false


func _capture(body: Node2D) -> void:
	_captured = body
	_hop_armed = false
	_top_low = -INF
	if body is CollisionObject2D:
		(body as CollisionObject2D).collision_mask &= ~STAIR_SIDE
	body.set(&"stairs", self)
	for o: Sprite2D in _overlays:
		o.visible = false


func _release(body: Node2D) -> void:
	if _captured != body:
		return
	_captured = null
	if is_instance_valid(body):
		if body is CollisionObject2D:
			(body as CollisionObject2D).collision_mask |= STAIR_SIDE
		if body.get(&"stairs") == self:
			body.set(&"stairs", null)
		# Off the top end he's on the plateau, off the bottom on the ground.
		if body.get(&"ground_height") is int:
			var p: Vector2 = body.global_position
			body.set(&"ground_height", 1 if absf(p.x - top.x) < absf(p.x - bottom.x) else 0)
	for o: Sprite2D in _overlays:
		o.visible = true


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return
	_candidates.append(body)
	if _captured == null and _can_step_on(body):
		_capture(body)


func _on_body_exited(body: Node2D) -> void:
	_candidates.erase(body)
	_release(body)
