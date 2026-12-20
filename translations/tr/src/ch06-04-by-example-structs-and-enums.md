# Struct'lar, Enum'lar ve Match

"Bunlardan biri" demenin üç yolu. Bölüm [5](ch05-structs.md) ve [6](ch06-enums-and-sum-types.md) bunları tam olarak açıklar.

## Metotları olan bir struct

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

`mut` alıcılı bir metot struct'ı değiştirebilir; düz alıcı bir kopya alır.

## Enum'lar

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

## Toplam tipler ve match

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

Bir `match` dalının içinde değer daraltılır: `s.radius` yalnızca `Circle` dalında geçerlidir.

## Sonraki

[Bölüm 7: Modüller ve Paketler](ch07-modules-and-packages.md).
