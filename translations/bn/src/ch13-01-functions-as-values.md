# Functions as Values

ফাংশন টাইপ তার সিগনেচারের মতো লেখা হয় - `fn (int) int` হল "একটি ফাংশন যা
`int` নেয় এবং `int` ফেরত দেয়":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## অ্যানোনিমাস ফাংশন

ফাংশন লিটারালের নাম থাকে না:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```
