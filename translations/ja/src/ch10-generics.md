# 第10章：ジェネリクス

ジェネリクスは任意の型で動くコードを書けるようにします。型パラメータ - `[T]`の`T` - は呼び出し側が選ぶ具体的な型の代わりで、1つの`Stack`定義が`Stack[int]`、`Stack[string]`、その他すべての要素型に静的型付けを諦めずに使えます。

Vはコンパイル時にジェネリクスを解決します。使う型ごとにコンパイラはコードの具体的な版を生成します - `max[int]`と`max[f64]`を呼ぶプログラムのC出力には、型ごとに1つ、2つの別々の関数が含まれます。

## この章の内容

- [ジェネリック関数](ch10-01-generic-functions.md)
- [ジェネリック構造体](ch10-02-generic-structs.md)
- [型パラメータ](ch10-03-type-parameters.md)
- [ジェネリクスとコンパイル時](ch10-04-by-example-generics-and-comptime.md)

## さらに深く

**推論は引数から働き、左辺からは働かない。** `Stack{}`は「could not infer generic type `T` in generic struct `Stack[T]`」で失敗します。`Stack[int]{}`と書いてください。

**ジェネリック関数は合成できる。** 関数は別の関数を取り、型パラメータが流れていきます：

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**ジェネリックなマップのヘルパーには2つのパラメータが要る。** キーと値の型は独立です：

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**メソッドは独自のパラメータを加えられる。** レシーバの`T`とメソッドの`U`は別です：

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**ジェネリックstructはoptionを保持できる**ので、コンテナが空のスロットを表現する方法になります：

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**他のジェネリックの形もある**：インターフェース（`interface Speaker[T]`）、sum型のエイリアス（`type Value[T] = Foo | Bar`）、普通のエイリアス（`type List[T] = []T`）：

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**ジェネリックstructに対するリフレクション**はコンパイル時に使えます：

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `Stack{}` | コンパイルエラー：ジェネリック型`T`を推論できなかった | `Stack[int]{}` |
| `fn f[T: int]` | 構文エラー：予期しないトークン`:` | Vに制約はない。必要な操作を使う |
| structの`T`に`a > b` | インスタンス化時のコンパイルエラー | 型にその操作を持たせるか、別の型を使う |
| `hello()`を持たない`T`に`x.hello()`を呼ぶ | インスタンス化時のコンパイルエラー | 実装している型だけを渡す |
| structリテラルで型を忘れる | 推論エラー | `Stack[int]{}`と書く |

## リファレンス

| 形 | 意味 |
|---|---|
| `fn f[T](x T) T` | ジェネリック関数 |
| `f[int](x)` | 明示的なインスタンス化 |
| `struct S[T] { }` | ジェネリックstruct |
| `S[int]{}` | それをインスタンス化 |
| `fn (s S[T]) m() T` | ジェネリックstructのメソッド |
| `fn (s S[T]) m[U](...)` | 独自のパラメータを持つメソッド |
| `interface I[T] { }` | ジェネリックインターフェース |
| `type L[T] = []T` | ジェネリックエイリアス |
| `T(0)`, `sizeof(T)`, `T.name` | ジェネリックコードの中の操作 |
| `$if T is int { }` | コンパイル時の型分岐 |
| `$for field in T.fields { }` | コンパイル時のフィールドリフレクション |

## 演習

1. `min[T]`を書き、`int`、`f64`、`string`の値で呼んでください。
2. `push`と`pop() ?T`を持つジェネリックな`Queue[T]`を書き、`none`を返すまで空にしてください。
3. `==`を使って`contains[T](items []T, x T) bool`を書いてください。どの型で呼べますか、なぜですか？
