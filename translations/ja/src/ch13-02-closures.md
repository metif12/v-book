# Closures

クロージャは外側の変数を使う関数です。Vはそれらを`fn`の後の角括弧に列挙することを要求します：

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

捕捉は**コピー**です。`inc`は自分自身の`count`を所有してそれを増やすので、1と2を表示します - 一方`main`の`count`は0のままです。捕捉は状態を共有しません。

返されるクロージャは捕捉したコピーを生かし続けます：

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
