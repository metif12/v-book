# Die Grundlagen

Decoding turns a JSON string into a V value, and the target type is the generic argument:

```v
import json2

struct Point {
	x int
	y int
}

fn main() {
	p := json2.decode[Point]('{"x": 1, "y": 2}') or {
		eprintln('bad json: ${err}')
		return
	}
	println(p.x + p.y) // 3
}
```

Encoding is the other direction, and returns a string:

```v
import json2

struct Point {
	x int
	y int
}

fn main() {
	println(json2.encode(Point{x: 1, y: 2})) // {"x":1,"y":2}
}
```

Arrays, maps and nested structs work the same way: `json2.decode[[]Point](text)` returns a `[]Point`, and `json2.encode(map[string]int{})` writes a JSON object.
