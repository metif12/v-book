# Closures

Eine Closure ist eine Funktion, die Variablen von außen verwendet. V verlangt, dass sie in eckigen Klammern nach `fn` aufgeführt werden:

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

Die Erfassung ist eine **Kopie**. `inc` besitzt sein eigenes `count` und erhöht es, deshalb gibt es 1 und 2 aus - während `count` in `main` noch 0 ist. Das Erfassen teilt keinen Zustand zurück.

Eine Closure, die zurückgegeben wird, hält ihre erfasste Kopie am Leben:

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
