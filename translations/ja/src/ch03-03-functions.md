# 関数

関数は名前の付いた仕事の単位です：名前、必要な値（パラメータ）、そして返すもの（戻り値の型）を与えます。Vには普通の関数と型に対するメソッドがあります - このページは普通の関数を扱い、メソッドは[Struct](ch05-structs.md)にあります。

## 宣言と呼び出し

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

シグネチャを左から右へ読むと：`fn`、名前、`名前 型`の組としてのパラメータ、そして戻り値の型。`main`は特別です：パラメータを取らず、何も返しません。

## パラメータは不変

すべての変数と同じく、パラメータはそう宣言しない限り読み取り専用です：

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut`が許されるのは配列、インターフェース、マップ、ポインタ、structだけです。数値なら代わりに新しい値を返してください：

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

引数がstructや配列のときは、`mut`によって関数が呼び出し側の値を変更できます - これは[所有権とメモリ](ch04-ownership-and-memory.md)で扱います。

## 値を返す

関数は何も返さないことも、1つ返すことも、複数返すこともできます：

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)`は戻り値の型のタプルです。呼び出し側ではすべてを分解して受け取ることも、`_`で1つ捨てることもできます：

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return`は関数を途中で止めるのにも使え、入れ子にするより明快なことがよくあります：

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## 可変長引数

`...T`と書いたパラメータは、型`T`の任意個の引数を受け取り、配列として束ねます：

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## 関数はホイストされる

関数はそれを宣言する行より前に呼び出せます：

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## 値としての関数

関数の型は`fn (int) int`と書きます - 括弧内がパラメータ、その後に戻り値の型。これで関数は他の値と同じように渡せます：

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

`fn (...) { ... }`で書く無名関数は[関数型機能](ch11-functional-features.md)でより詳しく扱います。

## 再帰

関数は自分自身を呼べます。基底ケースがそれを止めます：

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## 失敗しうる関数

戻り値の型が`?T`なら「値か、何もないか」、`!T`なら「値か、エラーか」を意味します。呼び出し側は値を使う前に失敗を処理しなければなりません：

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

これは[エラー処理](ch09-error-handling.md)の主題です。

## さらに深く

- 関数にはデフォルトのパラメータ値がなく、Vにはオーバーロードもありません：各名前は1回だけ宣言します。
- 関数の中で宣言されたものはすべてその関数にローカルです。戻り値（または`mut`引数）以外では外へ漏れません。
- `@[inline]`は小さな関数をインライン化するようコンパイラに頼みます - ホットパスへのヒントで、[パフォーマンス](ch19-performance-and-benchmarking.md)で扱います。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `int`パラメータへの`mut` | コンパイルエラー：可変引数は配列、インターフェース、マップ、ポインタ、structまたはそのエイリアスにのみ許される | 新しい値を返す |
| パラメータを変更 | コンパイルエラー：不変である | `mut`で宣言する（struct/配列）か値を返す |
| 戻り値の型を忘れる | 関数が値を返せない | パラメータの後に`int`、`string`などと書く |
| 同じ名前の2つの関数 | コンパイルエラー | 片方の名前を変える |

## 演習

1. 組み込みを使わずに`max(a int, b int) int`を書いてください。
2. `count_vowels(s string) int`を書き、`'naïve'`に対して表示してください。
3. 再帰的な`fib(n int) int`を書き、`fib(10)`を反復版と比較してください。

## 次へ

[コメント](ch03-04-comments.md)
