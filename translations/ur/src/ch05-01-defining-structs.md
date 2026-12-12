# structs کی تعریف

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
}
```
```output
(10, 20)
```

## ابتدائی قدر

```v
struct Point {
    x int
    y int
}

p := Point{x: 10, y: 20}
p2 := Point{10, 20}
```

## اگلا

[میتھڈز](ch05-02-methods.md)
