# struct ها، enum ها و match

سه راه برای گفتن «یکی از این چیزها». فصل‌های [۵](ch05-structs.md) و [۶](ch06-enums-and-sum-types.md) آن‌ها را کامل توضیح می‌دهند.

## یک struct با متدها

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

یک متد با گیرنده `mut` می‌تواند struct را تغییر دهد؛ یک گیرنده معمولی یک کپی می‌گیرد.

## enum ها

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

## انواع جمع و match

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

داخل یک شاخه `match` مقدار باریک می‌شود: `s.radius` فقط در شاخه `Circle` مجاز است.

## بعدی

[فصل ۷: ماژول‌ها و بسته‌ها](ch07-modules-and-packages.md).
