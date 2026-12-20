# 参照

参照 - `&T`と書く - は、別の値を指す値です。日常的な使い道は2つ：大きなデータのコピーを避けること、そして関数が呼び出し側の値を変更できるようにすることです。

## アドレスとデリファレンス

`&x`は`x`のアドレス、`*p`はアドレス`p`にある値を読みます：

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p`は`&int`、`q`は`&Point`です。型が向こう側に何があるかを示します。

## パラメータとしての参照

ポインタのパラメータは大きなstructのコピーを避けます。その向こうの値を変更するには、パラメータと引数の両方を`mut`で印す必要があります：

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

普通の形は、呼び出し側で`&`を書かない同じ発想です：`mut`のstructパラメータはどのみち参照で渡されます：

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut`が許されるのは配列、インターフェース、マップ、ポインタ、structとそのエイリアスだけです。数値は可変で渡せません - 新しい値を返してください：

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## 配列はすでに参照的

配列の変数はバッファを指すヘッダを持つので、`mut`の配列パラメータを持つ関数は呼び出し側の要素を変更します：

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## ポインタレシーバのメソッド

メソッドはレシーバ付きの関数です。レシーバの`mut`も同じように働きます（[Struct](ch05-structs.md)を参照）：

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## 寿命：参照はその値を超えて生きてはならない

参照はそれが指す値が生きている間だけ有効です。ローカル変数のアドレスを返すのはバグです - 呼び出し側が読むときにはフレームはもうありません：

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

VにはRust風の寿命注釈はありません。コンパイル時にチェックできることはチェックし、残りはあなたの責任です。

## さらに深く

- ローカルのアドレスはスタックのアドレスです。`&x`は安全なコードでも許されますが、変数の寿命を超えて保存するのは安全ではありません。
- ポインタの算術（`p + 1`）は`unsafe`の中でのみ使えます - [第12章：高度な機能](ch12-advanced-features.md)を参照。
- C相互運用は生のポインタ（`voidptr`）を境界の向こうへ渡します。それらを生かし続けるルールは[C相互運用](ch15-c-interop.md)にあります。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `fn f(mut x int)` | コンパイルエラー：可変引数は配列、インターフェース、マップ、ポインタ、structまたはそのエイリアスにのみ許される | 新しい値を返す |
| `fn bump(mut c Counter)`への`bump(c)` | コンパイルエラー：引数が可変ではない | `bump(mut c)`と呼ぶ |
| 古いポインタを通して読む | 未定義の動作 | 所有者を生かしておく |
| `&`がコピーすると思う | 指すだけで、複製しない | コピーには`.clone()`を使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `&x` | `x`のアドレス |
| `p := &T{}` | 新しいstructの値へのポインタ |
| `*p` | `p`が指す値 |
| `p.field` | ポインタを通したフィールドアクセス（自動デリファレンス） |
| `fn f(x &T)` | ポインタを通して読む |
| `fn f(mut x &T)` + `f(mut &x)` | ポインタを通して変更する |
| `fn f(mut x T)` + `f(mut x)` | struct引数を変更する普通の方法 |

## 演習

1. `fn swap(mut a int, mut b int)`を書いてください - それからなぜコンパイルできないか説明し、代わりに`swap(a int, b int) (int, int)`を書いてください。
2. `inc()`と`reset()`メソッドを持つ`Counter` structを作り、両方を呼んでください。
3. `&Point`に対して`println(*q)`が何を表示するか予想してから、確認してください。

## 次へ

[Memory Internals](ch04-05-memory-internals.md)
