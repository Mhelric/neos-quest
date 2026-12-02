extends RefCounted
## Names and tables shared by the map maker's scripts (one source of truth).

enum Mode { LAND, GROUND, FEATURES, DECALS, OBJECTS, TILES, PREFABS }
enum Tool { PENCIL, LINE, RECT, ELLIPSE, FILL, REPLACE, PAINT, SELECT, ERASE }

const TILE: int = 16
const MAP_DIR: String = "res://data/maps/"
const PREFAB_DIR: String = "res://data/maps/prefabs/"
const AUTOSAVE_EVERY: float = 20.0
const ZOOMS: Array[float] = [0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0]
const SHEET_DIRS: Array[String] = ["overworld_16px", "village_16px", "water_16px",
		"buildings_16px", "interior_16px"]
const LAYER_NAMES: Array[String] = ["Under Neo", "Solid", "Over Neo"]

const MODE_NAMES: Array[String] = ["Land", "Ground", "Features", "Decals", "Objects", "Tiles", "Prefabs"]
const MODE_HINTS: Array[String] = [
	"Paint height. Cliffs, rims and collision appear by themselves where high ground meets lower ground. Right-click paints grass.",
	"Paint what Neo walks on: grass, dirt, water (on any level), cobble, tilled soil. Edges round themselves. Right-click paints grass.",
	"Click a south-facing cliff: it snaps to the edge. Green fits, red doesn't (the reason shows below). Right-click removes.",
	"Small ground details. Right-click removes.",
	"Pick a sprite on the left. Place puts one, Paint scatters many, Select moves and edits, Erase removes.",
	"Pick a tile (or drag a block) from any sheet and stamp it. Solid tiles block Neo; Over tiles draw above him.",
	"Prefabs are saved pieces of map. Select an area (M), save it as a prefab, or click one here to stamp it.",
]

const TOOLS_BY_MODE: Dictionary = {
	Mode.LAND: [Tool.PENCIL, Tool.LINE, Tool.RECT, Tool.ELLIPSE, Tool.FILL, Tool.REPLACE, Tool.SELECT],
	Mode.GROUND: [Tool.PENCIL, Tool.LINE, Tool.RECT, Tool.ELLIPSE, Tool.FILL, Tool.REPLACE, Tool.SELECT],
	Mode.FEATURES: [],
	Mode.DECALS: [Tool.PENCIL, Tool.LINE, Tool.RECT, Tool.ELLIPSE, Tool.REPLACE, Tool.SELECT],
	Mode.OBJECTS: [Tool.PENCIL, Tool.PAINT, Tool.SELECT, Tool.ERASE],
	Mode.TILES: [Tool.PENCIL, Tool.LINE, Tool.RECT, Tool.ELLIPSE, Tool.REPLACE, Tool.SELECT],
	Mode.PREFABS: [Tool.SELECT],
}
const TOOL_NAMES: Dictionary = {
	Tool.PENCIL: "Brush", Tool.LINE: "Line", Tool.RECT: "Rect", Tool.ELLIPSE: "Oval", Tool.FILL: "Fill",
	Tool.REPLACE: "Swap", Tool.SELECT: "Select", Tool.PAINT: "Paint", Tool.ERASE: "Erase",
}
const TOOL_KEYS: Dictionary = {
	Tool.PENCIL: KEY_B, Tool.LINE: KEY_L, Tool.RECT: KEY_R, Tool.ELLIPSE: KEY_E, Tool.FILL: KEY_F,
	Tool.REPLACE: KEY_X, Tool.SELECT: KEY_M, Tool.PAINT: KEY_P, Tool.ERASE: KEY_T,
}
const TOOL_TIPS: Dictionary = {
	Tool.PENCIL: "Freehand. In Objects mode it places one sprite per click.",
	Tool.LINE: "Drag a straight line.",
	Tool.RECT: "Drag a rectangle (filled or outline).",
	Tool.ELLIPSE: "Drag an oval (filled or outline).",
	Tool.FILL: "Fill the connected area (limited to the selection if there is one).",
	Tool.REPLACE: "Click a cell: every matching cell in the map (or the selection) becomes the current pick.",
	Tool.SELECT: "Drag a box. Terrain modes select tiles, Objects mode selects sprites (Shift adds).",
	Tool.PAINT: "Hold and drag to scatter the picked sprite (or the brush set) like a spray brush.",
	Tool.ERASE: "Click or drag over sprites to remove them.",
}

const LAND: Array = [["0", "Grass", "ground level"], ["1", "Cliff 1", "walkable terrace"],
		["2", "Cliff 2", "high wall"], ["T", "Forest", "dense trees"]]
const GROUND: Array = [[".", "Grass", ""], ["d", "Dirt", "path"], ["~", "Water", "any level"],
		["c", "Cobble", "plaza"], ["t", "Soil", "tilled, plant crops"]]
## [key, label, hint]. S1-S3 stairs, W2/W3 falls, BV front bridge, BH side bridge.
const FEATURES: Array = [["S3", "Stairs 3", "3 wide"], ["S2", "Stairs 2", "2 wide"], ["S1", "Stairs 1", "1 wide"],
		["W2", "Fall 2", "waterfall, 2 wide"], ["W3", "Fall 3", "waterfall, 3 wide"],
		["G", "Cave", "picture only"], ["X", "Cracked", "cracked wall"],
		["BV", "Bridge front", "3 x 4, walks up and down"], ["BH", "Bridge side", "4 x 3, walks across"]]

## Tool-specific hints for the status bar, by mode then tool.
static func hint_for(mode: int, tool: int) -> String:
	if mode == Mode.OBJECTS:
		match tool:
			Tool.PENCIL:
				return "Place: click a sprite onto the map. Fences lay a line when dragged. Right-click removes."
			Tool.PAINT:
				return "Paint: drag to scatter. Radius, spacing and density are in the tool bar. Right-drag erases inside the circle."
			Tool.SELECT:
				return "Select: click or box-select sprites (Shift adds), drag to move, Ctrl+arrows nudge, Delete removes, Ctrl+D duplicates."
			Tool.ERASE:
				return "Erase: click or drag over sprites to remove them."
	if mode == Mode.FEATURES:
		return MODE_HINTS[Mode.FEATURES]
	if mode == Mode.PREFABS:
		return MODE_HINTS[Mode.PREFABS]
	match tool:
		Tool.SELECT:
			return "Select: drag a box of tiles. Ctrl+C copies, Ctrl+X cuts, Delete clears, Esc deselects."
		Tool.REPLACE:
			return "Swap: click a cell and every matching cell becomes the current pick (inside the selection if there is one)."
	return String(TOOL_TIPS.get(tool, ""))
