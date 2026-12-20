# struct, enum এবং match

"এগুলোর একটি" বলার তিনটি উপায়। অধ্যায় [5](ch05-structs.md) আর [6](ch06-enums-and-sum-types.md) এগুলো পুরোপুরি ব্যাখ্যা করে।

## মেথডসহ struct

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

`mut` রিসিভারওয়ালা মেথড struct বদলাতে পারে; সাধারণ রিসিভার একটি কপি পায়।

## enum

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

## sum type এবং match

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

`match` শাখার ভেতরে মানটির টাইপ সংকুচিত হয়: `s.radius` কেবল `Circle` শাখাতেই বৈধ।

## পরবর্তী

[অধ্যায় 7: module এবং প্যাকেজ](ch07-modules-and-packages.md)।
