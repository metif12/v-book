# Struct, Enum과 Match

"이것들 중 하나"를 말하는 세 가지 방법. [5장](ch05-structs.md)과 [6장](ch06-enums-and-sum-types.md)이 그것을 자세히 설명합니다.

## 메서드가 있는 struct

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

`mut` 리시버를 가진 메서드는 struct를 바꿀 수 있고, 평범한 리시버는 복사본을 받습니다.

## Enum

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

## Sum type과 match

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

`match` 분기 안에서 값은 좁혀집니다: `s.radius`는 `Circle` 분기에서만 합법입니다.

## 다음

[Chapter 7: 모듈과 패키지](ch07-modules-and-packages.md).
