# Hello, V!

もう少し興味深いプログラムです：

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

`hello.v`として保存し、実行します：

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## 文字列補間

シングルクォート文字列の中の`${expr}`は、式を評価してその結果をテキストに変換します：

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

名前だけでなく、任意の式が使えます：算術、関数呼び出し、フィールドアクセスなど。

単純な変数なら波括弧を省けます：

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name`は`${name}`の省略形です。それより複雑なものには波括弧が必要です。

## 補間は変換するが、`+`はしない

`+`は両辺が同じ型であることを要求するので、数値を文字列にくっつけることはできません：

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

補間が解決策です - 何でも変換してくれます：

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## 変数

`:=`は変数を宣言して初期化します。型は推論されます：

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

変数はデフォルトで不変です - `mut`については[変数と可変性](ch03-01-variables.md)を参照してください。

## 補間は`str()`を呼ぶ

structの場合、`${value}`は`str()`メソッドがあればそれを使います：

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

これがカスタム型を気持ちよく表示する方法です - [メソッド](ch05-02-methods.md)を参照してください。

## 次へ

[Hello World](ch01-04-by-example-hello-world.md)
