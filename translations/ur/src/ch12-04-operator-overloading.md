# Operator Overloading

## آپریٹر اوور لوڈنگ

V آپریٹر اوور لوڈنگ کے بارے میں جان بوجھ کر قدامت پسند ہے، لیکن صارف کی بنائی ٹائپس پر
مختصر فہرست آپریٹرز کے لیے اجازت دیتا ہے۔ آپریٹر وہ میتھڈ ہے جس کا نام آپریٹر ہے:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

`+` تعریف کرنا `+=` بھی پیدا کرتا ہے، اور `==` اور `<` تعریف کرنا `!=`،
`>`، `<=` اور `>=` پیدا کرتا ہے - اسی لیے وہ چار خود نہیں لکھے جا سکتے:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

انڈیکسنگ `[]` سے اوور لوڈ ہوتی ہے، اور انڈیکس کے ذریعے اسمائنمنٹ `[]=` سے:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Next

[باب ۱۳: رسمی تصدیق اور V](ch13-formal-verification.md)
