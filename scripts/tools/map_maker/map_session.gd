extends RefCounted
## What survives the trip from the editor to play mode and back.

static var data: RefCounted = null
static var path: String = ""
static var dirty: bool = false
static var camera_pos := Vector2.ZERO
static var zoom: float = 2.0
static var undo: Array[Dictionary] = []
static var redo: Array[Dictionary] = []
## Where play mode drops Neo when the map has no "neo_start" (map px).
static var play_from := Vector2.ZERO
## True for "Play here": Neo starts at `play_from` instead of his start marker.
static var play_here: bool = false
## Folder for the autosave and the maker's settings (tests point it elsewhere).
static var store_dir: String = "user://"
