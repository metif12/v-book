# Vektörler

A position, a velocity and a distance are all the same pair of numbers. Give
them operators and the physics reads like the math:

```v
import math

struct Vec2 {
	x f64
	y f64
}

fn (a Vec2) + (b Vec2) Vec2 {
	return Vec2{a.x + b.x, a.y + b.y}
}

fn (v Vec2) scaled(k f64) Vec2 {
	return Vec2{v.x * k, v.y * k}
}

fn (v Vec2) length() f64 {
	return math.sqrt(v.x * v.x + v.y * v.y)
}

fn (v Vec2) normalized() Vec2 {
	l := v.length()
	if l == 0 {
		return Vec2{}
	}
	return Vec2{v.x / l, v.y / l}
}

// str is what println prints for a struct: V looks for this method first.
fn (v Vec2) str() string {
	return '(${v.x}, ${v.y})'
}

fn main() {
	pos := Vec2{10, 20}
	velocity := Vec2{3, 4}
	println(pos + velocity.scaled(2.0))
	println(velocity.length())
	println(velocity.normalized())
}
```
```output
(16.0, 28.0)
5.0
(0.6, 0.8)
```

`normalized` is the direction without the length: multiply it by a speed to
move at that speed in that direction, whatever the original vector measured.
