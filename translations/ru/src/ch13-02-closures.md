# Замыкания

Замыкание - это функция, использующая переменные снаружи. V требует перечислить
их в квадратных скобках после `fn`:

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

Захват - это **копия**. `inc` владеет своим `count` и увеличивает его, поэтому
он печатает 1 и 2 - а `count` в `main` остаётся 0. Захват не делит
состояние обратно.

Возвращённое замыкание сохраняет захваченную копию живой:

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
