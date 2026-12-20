# 制御フロー

プログラムは判断し、繰り返します。Vにはそのための道具が3つあります：`if`、`for`、`match`（`match`は[enumとsum型](ch06-enums-and-sum-types.md)で独自のページを持ちます）。

## If

条件は`bool`でなければならず、波括弧は常に必要で、C風の言語の丸括弧は任意です：

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

真偽値的な解釈はありません：`if 1 {`や`if 'text' {`はコンパイルできません。明示的に比較してください - `if items.len {`の代わりに`if items.len > 0 {`。

## 式としてのIf

`if`は値を生成するので、変数を初期化したり、他の式の中に入れたりできます：

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

両方の分岐は同じ型を生成しなければなりません。

## For

Vのループキーワードは`for`の1つだけで、いくつかの形があります：

| 形 | 反復対象 |
|---|---|
| `for {}` | 永遠に - `break`で抜ける |
| `for i := 0; i < n; i++ {}` | C風カウンタ |
| `for i in 0 .. n {}` | 範囲、`n`は含まない |
| `for x in arr {}` | 配列の値 |
| `for i, x in arr {}` | 配列のインデックスと値 |
| `for k, v in m {}` | マップのキーと値 |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3`は`0, 1, 2`です：上限は含まれません。

自分で制御するカウンタが必要なときはC風の形があります：

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Breakとcontinue

`break`はループを抜け、`continue`は次の反復へ飛びます：

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

これは1と3を足し、4で止まります：合計は4です。

`break`付きの無限ループは「〜まで繰り返す」を書く普通の方法です：

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

`match`は値によって分岐を選び、enumに対しては網羅性がチェックされます：

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

パターンでの範囲、型、sum型については[パターンマッチング](ch06-03-pattern-matching.md)を参照してください。

## `in`演算子

`in`は配列のメンバーシップやマップのキーをテストします：

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## さらに深く

- `a > b`の範囲`a .. b`は0回実行されるので、`for i in 0 .. n`は`n == 0`でも安全です。
- マップの反復順序は保証されません。順序が重要ならキーをソートしてください。
- `for x in arr`は各要素を`x`にコピーします。配列自体を変更するには、インデックスを使う（`for i in 0 .. arr.len { ... arr[i] ... }`）か、`mut`要素の形を使います - 詳細は[コレクション](ch08-collections.md)にあります。

## よくある間違い

| 間違い | なぜ | 修正 |
|---|---|---|
| 数値で`if x {` | Vに真偽値の解釈はない | `if x != 0 {` |
| `if x = 1 {` | `=`は代入で、条件にはboolが必要 | `if x == 1 {` |
| `0 .. 5`が5を含むと思う | 終端は含まれない | `0 .. 6`を使う |
| マップの順序に頼る | 反復順序は変わりうる | キーをソートする |

## 演習

1. 範囲ループで0から20までの偶数を表示してください。
2. 配列の中で7で割り切れる最初の数値を、`break`を使って見つけてください。
3. C風ループを範囲ループに書き換え、C風の形がまだ必要なのはどんなときか説明してください。

## 次へ

[変数と型](ch03-06-by-example-variables-and-types.md)
