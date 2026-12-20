# パターンマッチング

`match`はVの多方向分岐です。値をパターンの並びと比較し、最初に合った分岐を実行します - そして多くの言語の`switch`と違い - 式なので、構文全体が値を生成できます。数値、文字列、rune、enum、option、sum型に働き、[第6章](ch06-enums-and-sum-types.md)の自然な相棒です。

## 基本

各分岐はパターンとそれに続くブロックです。`else`はどのパターンにも合わなかったものを受け取ります：

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

カンマは1つの分岐に複数の値を列挙し、`a...b`は両端を含む範囲です：`3...5`は`3`、`4`、`5`にマッチします。`else`分岐はパターンがカバーしない値を受け取ります - それがなければ、合わなかった`int`は静かにゼロ値を生みます。

同じ形は文字列にも働き、マッチした分岐の最後の式が`match`全体の値になります：

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## 条件に対するマッチ

`true`に対してマッチすると、`match`は`if - else if - else`の連鎖になります：

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

これはガード付きの分岐を書く慣用的な方法です - 分岐ごとに1つの条件を、優先順に。

## enum

enumでは`.variant`は`Enum.variant`の省略形で、分岐は状態機械のように読めます：

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## sum型

sum型へのマッチはバリアントの型を名指します。分岐の中では値がその型に絞り込まれます：

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

ここに`else`はなく、コンパイラはすべてのバリアントがカバーされることを強制します：欠けた分岐はエラーで、不要な`else`もエラーです。

## option

optionalの値は`none`にマッチし、それ以外はすべて`else`に行きます：

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

`else`分岐の中では`o`はまだ`?int`です - 値を使うには`if v := o { ... }`か`or`で展開してください。

## さらに深く

### 範囲は両端を含み、3つのドットを使う

`1...5`は`1`から`5`までにマッチします。排他的な形`1..5`は拒否されます：

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

範囲は`int`と`rune`（およびそれらの型の定数）に働きます：

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### enumへのmatchはチェックされないが、sum型へのmatchはチェックされる

enumへの`match`はバリアントが欠けていてもコンパイルされます。そのバリアントが実行時に現れると、式は未定義の結果を生みます - ある実行では空文字列、別の実行ではクラッシュ。常にすべてのバリアントを列挙するか、`else`を加えてください。

sum型への`match`はコンパイル時にチェックされるので、enumでの安全な習慣はそこでは不要です - そしてすべてをカバーしたら`else`は禁止されます。

### 配列は中身でマッチする

パターンは配列でもよく、要素ごとに比較します：

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### パターンになれないもの

- structリテラル：`Point{x: 1, y: 2}`はmatchの分岐では構文エラーです。
  代わりにフィールドをマッチするか、`if`を使ってください。
- optionの中の値：`match o { 5 { ... } }`は
  `` match expression with Option type only checks against `none` ``で拒否されます。
  先に展開してください。
- resultの`ok` / `err`分岐：Vにそのようなパターンはありません。`!T`は
  `or { ... }`か`!`で扱ってください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| 分岐での`1..5` | `` match only supports inclusive (`...`) ranges `` | `1...5`と書く |
| `else`なしでenumバリアントを欠く | コンパイルは通るが、実行時に未定義の結果 | すべてのバリアントをカバーするか`else`を加える |
| sum型のバリアントを欠く | `` match must be exhaustive `` | 分岐を加える |
| 網羅的なsum型matchへの`else` | `` match expression is exhaustive, `else` is unnecessary `` | `else`を削除する |
| optionを値とマッチ | `` only checks against `none` `` | `if v := o`で展開する |
| matchでの`ok` / `err` | `` undefined ident: `ok` `` | `or { ... }`か`!`を使う |
| パターンとしての`Point{x: 1}` | `` invalid expression: unexpected token `{` `` | `p.x`をマッチするか、`if`を使う |

## リファレンス

| パターン | マッチするもの |
|---|---|
| `5` | 正確な値 |
| `1, 2` | 複数の値のいずれか |
| `1...5` | 両端を含む範囲 |
| `'text'` | 文字列 |
| `.variant` | enumのバリアント |
| `Type { ... }` | sum型のバリアント、絞り込み付き |
| `none` | 空のoption |
| `else` | 上でマッチしなかったものすべて |
| `match true { cond { ... } }` | 真偽値の条件 |

## 演習

1. 範囲を使って`fn season(month int) string`を書き、無効な月には`else`を付けてください。
2. `?string`をマッチしてください：空の場合は`none`と表示し、そうでなければ値を展開してください。
3. `Shape`に`Square`バリアントを加え、`area`と、`else`を持たない新しい`match`の両方で扱ってください。

## 次へ

[struct、enum、match](ch06-04-by-example-structs-and-enums.md)
