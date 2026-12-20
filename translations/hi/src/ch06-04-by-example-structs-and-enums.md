# Structs, Enums और Match

"इनमें से एक" कहने के तीन तरीके। अध्याय [5](ch05-structs.md) और [6](ch06-enums-and-sum-types.md) इन्हें पूरी तरह समझाते हैं।

## मेथड्स वाला एक struct

```v
struct Point {
mut:
	x int
	y int
}

fn (p Point) sum() int {
	return p.x + p.y
}

fn (mut p Point) shift(dx int, dy int) {
	p.x += dx
	p.y += dy
}

fn main() {
	mut p := Point{ x: 1, y: 2 }
	println(p.sum())
	p.shift(10, 20)
	println('${p.x}, ${p.y}')
}
```

`mut` रिसीवर वाला मेथड struct को बदल सकता है; सादा रिसीवर कॉपी पाता है।

## Enums

```v
enum Direction {
	north
	south
	east
	west
}

fn opposite(d Direction) Direction {
	return match d {
		.north { .south }
		.south { .north }
		.east { .west }
		.west { .east }
	}
}

fn main() {
	println(opposite(.north) == .south)
	println(opposite(.east) == .west)
}
```
```output
true
true
```

## Sum Types और match

```v
struct Circle {
	radius f64
}

struct Square {
	side f64
}

type Shape = Circle | Square

fn area(s Shape) f64 {
	return match s {
		Circle { 3.14159 * s.radius * s.radius }
		Square { s.side * s.side }
	}
}

fn main() {
	println(area(Shape(Circle{ radius: 1.0 })))
	println(area(Shape(Square{ side: 2.0 })))
}
```
```output
3.14159
4.0
```

`match` ब्रांच के अंदर वैल्यू का दायरा सिकुड़ जाता है: `s.radius` सिर्फ़ `Circle` ब्रांच में वैध है।

## अगला

[अध्याय 7: मॉड्यूल और पैकेज](ch07-modules-and-packages.md)।
