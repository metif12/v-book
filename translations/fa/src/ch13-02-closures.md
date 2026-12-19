# closureها

بسته تابعی است که متغیرهای بیرونی را استفاده می‌کند. V می‌خواهد آن‌ها در براکت مربع بعد از `fn` فهرست شوند:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

گرفتن یک **کپی** است. `inc` صاحب `count` خودش است و آن را افزایش می‌دهد، به همین دلیل ۱ و ۲ چاپ می‌کند - در حالی که `count` در `main` هنوز ۰ است. گرفتن، وضعیت را به عقب شریک نمی‌شود.

بسته‌ای که برگردانده می‌شود کپی گرفته‌شده‌اش را زنده نگه می‌دارد:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
