extends RefCounted

# A row is one checkpoint. Four beats share the same lighting and landmark.
# Terrain: meadow, gap, step, ledge, terrace, bridge, ridge, descent, roots.
# Pots: push to climb, pull to plate, press forward, twin, reuse, shade.
# Light: sweep, reverse, paired, stairs in shadow. Gallery and chase use terrain only.
const SPAN := 100
const ACTS := [
	[
		"meadow gap step meadow", "step gap step ledge", "gap bridge step meadow",
		"ledge descent gap terrace", "step ridge bridge meadow", "terrace gap descent ledge",
		"bridge ridge terrace step", "ledge meadow descent bridge", "ridge terrace gap ridge",
		"descent bridge ledge terrace", "terrace ridge meadow bloom"
	], [
		"step push meadow terrace", "ledge gap push bridge", "pull step meadow push",
		"bridge press ledge pull", "push descent ridge press", "socket terrace twin gap",
		"ridge push bridge reuse", "press step pull descent", "terrace twin push meadow",
		"reuse bridge gap pull", "twin descent press ridge", "relay step socket push", "push pull reuse terrace"
	], [
		"bleach meadow sweep step", "sweep bridge reverse meadow", "step sweep ledge reverse",
		"reverse terrace sweep bridge", "paired step ridge sweep", "stairs gap reverse paired",
		"shade bridge sweep meadow", "reverse shade terrace pull", "stairs paired step shade",
		"pull sweep shade ridge", "paired press stairs bridge", "shade reverse push sweep",
		"reuse stairs paired descent", "eclipse reverse stairs shade", "twin shade reverse ledge"
	], [
		"gallery step gallery descent", "terrace gallery bridge gallery", "gallery ridge gallery ledge",
		"socket stairs reuse sweep", "reverse shade twin step", "press paired ridge reuse",
		"shade push stairs pull", "relay reverse shade terrace", "reuse stairs paired push",
		"relay paired eclipse stairs", "gallery descent ridge gallery", "bridge ledge meadow terrace", "step gallery bridge meadow",
		"step gap step bridge", "bridge step gap descent", "gap terrace step meadow",
		"ledge bridge gap step", "descent step ridge gap", "gap step bridge crack"
	], [
		"meadow roots step meadow", "roots gap terrace bloom", "step roots bridge descent",
		"bloom terrace roots ledge", "roots ridge meadow bloom", "bridge bloom descent roots",
		"bloom meadow roots terrace", "step roots bloom vista"
	]
]

var rows: Array = []
var starts: Array[int] = []
var finish: int
var pursuit: int

func _init():
	for chapter in ACTS.size():
		starts.append(rows.size() * SPAN)
		for line in ACTS[chapter]:
			rows.append(line.split(" "))
	finish = rows.size() * SPAN - 9
	pursuit = starts[4] - 600

func chapter_at(x: float) -> int:
	for i in range(4,0,-1):
		if x >= starts[i]: return i
	return 0

func bounds(index: int) -> Array:
	var a := 20 + (index * 7) % 11
	var b := 46 + (index * 5) % 9
	var c := 70 + (index * 3) % 10
	return [0,a,b,c,SPAN]
