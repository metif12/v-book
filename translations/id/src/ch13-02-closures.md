# Closures

Closure adalah fungsi yang memakai variabel dari luar. V mengharuskan variabel itu didaftarkan di kurung siku setelah `fn`:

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

Tangkapan itu adalah **salinan**. `inc` memiliki `count`-nya sendiri dan menambahkannya, itulah sebabnya ia mencetak 1 dan 2 - sementara `count` di `main` tetap 0. Menangkap tidak membagikan state kembali.

Closure yang dikembalikan menjaga salinan tangkapannya tetap hidup:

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
