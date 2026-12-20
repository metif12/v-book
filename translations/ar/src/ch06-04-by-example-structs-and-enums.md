# Structs وEnums والمطابقة

الطرق الثلاث لقول "أحد هذه الأشياء". يشرحها الفصلان [5](ch05-structs.md) و
[6](ch06-enums-and-sum-types.md) بالتفصيل.

## Struct بدوال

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

الدالة المرتبطة (method) ذات المستقبِل `mut` تستطيع تغيير الـ struct؛ أما المستقبِل
العادي فيحصل على نسخة.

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

## أنواع الجمع والمطابقة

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

داخل فرع `match` يُضيَّق النوع: `s.radius` قانوني فقط في
فرع `Circle`.

## التالي

[الفصل 7: الوحدات والحزم](ch07-modules-and-packages.md).
