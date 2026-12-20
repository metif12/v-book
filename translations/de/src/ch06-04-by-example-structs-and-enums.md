# Structs, Enums und Match

Die drei Arten, „eines dieser Dinge" zu sagen. Die Kapitel
[5](ch05-structs.md) und [6](ch06-enums-and-sum-types.md) erklären sie
vollständig.

## Ein Struct mit Methoden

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

Eine Methode mit `mut`-Empfänger kann das Struct ändern; ein einfacher
Empfänger bekommt eine Kopie.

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

## Sum Types und match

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

Innerhalb eines `match`-Zweigs wird der Wert verengt: `s.radius` ist nur im
`Circle`-Zweig erlaubt.

## Weiter

[Kapitel 7: Module und Pakete](ch07-modules-and-packages.md).
