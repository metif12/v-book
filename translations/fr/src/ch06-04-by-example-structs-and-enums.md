# Structs, enums et match

Les trois façons de dire « une de ces choses ». Les chapitres [5](ch05-structs.md) et [6](ch06-enums-and-sum-types.md) les expliquent en détail.

## Une struct avec des méthodes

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

Une méthode avec un récepteur `mut` peut modifier la struct ; un récepteur simple reçoit une copie.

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

## Types somme et match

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

À l'intérieur d'une branche `match`, la valeur est restreinte : `s.radius` n'est légal que dans la branche `Circle`.

## Suivant

[Chapitre 7 : Modules et paquets](ch07-modules-and-packages.md).
