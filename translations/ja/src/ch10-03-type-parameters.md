# Type Parameters

Vに制約の構文はありません：`fn sum[T: int]`は構文エラーです。代わりに`T`は、それをインスタンス化する型がサポートすることを何でもできます：

- 演算子：`>`は`int`、`f64`、`string`に働くので`max[T]`はそれらで動きます。`>`を持たないstructはインスタンス化で失敗します。
- メソッド：ジェネリック関数は、呼ばれるすべての型が持っていれば、`T`のメソッドを呼べます：

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- 変換とリフレクション：`T(0)`はリテラルを変換し（数値型の場合）、`T.name`はコンパイル時の型の名前です：

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- コンパイル時の分岐：`$if T is int`はインスタンス化ごとに解決されます：

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```
