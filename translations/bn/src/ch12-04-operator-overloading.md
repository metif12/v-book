# Operator Overloading

## অপারেটর ওভারলোডিং

V ইচ্ছাকৃতভাবে অপারেটর ওভারলোডিং নিয়ে রক্ষণশীল, কিন্তু ব্যবহারকারী-সংজ্ঞায়িত টাইপে অল্প কিছু অপারেটরের জন্য অনুমোদন করে। অপারেটর হল এমন মেথড যার নামই অপারেটর:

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

`+` সংজ্ঞায়িত করলে `+=`-ও তৈরি হয়, আর `==` ও `<` সংজ্ঞায়িত করলে `!=`, `>`, `<=` আর `>=` তৈরি হয় - এজন্যই ওই চারটি নিজে লেখা যায় না:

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

ইনডেক্সিং `[]` দিয়ে ওভারলোড হয়, আর ইনডেক্স দিয়ে অ্যাসাইনমেন্ট `[]=` দিয়ে:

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

[Chapter 13: Formal Verification and V](ch13-formal-verification.md)
