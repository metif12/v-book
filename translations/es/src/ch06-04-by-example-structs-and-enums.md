# Structs, Enums y Match

Las tres formas de decir «una de estas cosas». Los capítulos [5](ch05-structs.md) y [6](ch06-enums-and-sum-types.md) los explican en detalle.

## Un struct con métodos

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

Un método con un receptor `mut` puede cambiar el struct; un receptor normal recibe una copia.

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

## Tipos suma y match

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

Dentro de una rama de `match` el valor se estrecha: `s.radius` solo es legal en la rama `Circle`.

## Siguiente

[Capítulo 7: Módulos y Paquetes](ch07-modules-and-packages.md).
