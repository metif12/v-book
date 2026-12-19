# Functions as Values

関数の型はそのシグネチャのように書きます - `fn (int) int`は「`int`を取り`int`を返す関数」です：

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

## 無名関数

関数リテラルには名前がありません：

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
