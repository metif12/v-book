# 结构体、枚举与 match

三种表达“其中之一”的方式。第 [5](ch05-structs.md) 章和第 [6](ch06-enums-and-sum-types.md) 章有完整讲解。

## 带方法的结构体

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

带 `mut` 接收者的方法可以修改结构体；普通接收者拿到的是副本。

## 枚举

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

## 和类型与 match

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

在 `match` 分支内部，值会被收窄：`s.radius` 只在 `Circle` 分支中合法。

## 下一步

[第 7 章：模块与包](ch07-modules-and-packages.md)。
