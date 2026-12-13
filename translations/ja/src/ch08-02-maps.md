# マップ

マップはキーと値のペアのコレクションです：各キーは1回だけ現れ、キーの検索はマップがいくつのエントリを持っていても速く行えます。型は`map[K]V`で、`K`がキーの型、`V`が値の型です。

ものを数えたり、グループ化したり、名前の下に何かを覚えておいたりするとき、マップは正しい道具です。その反復順序は当てにすべきでない詳細であり、この1つの事実が他のすべてを合わせたより多くのバグを生みます。

## 基本

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

最初の行は空のマップを作ります。代入は挿入または置き換え、`.len`はエントリを数え、一度も設定されていないキーを読むと`V`のゼロ値 - ここでは`0` - を返します。この最後の振る舞いは意図的です：おかげでカウンタを事前チェックなしで`m[k]++`と書けます。

リテラルはマップを1つの式で埋めます：

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### キーは存在したか？

ゼロ値のせいで、存在しないキーと保存されたゼロを区別できません。それが問題になるときは、`in`でメンバーシップをテストするか、`or`で読みます：

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!`はパニックします - `V panic: map key does not exist` - `!`がキーの存在をアサートするからです。不在が普通なら`or`を、不在が聞きたいバグなら`!`だけを使ってください。

### 書き込み

書き込みには`mut`が必要です。既存のキーへの代入は値を置き換えます：

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### 反復

マップの反復はキーと値を生成します。両方を宣言しなければなりません - 不要な方には`_`を使ってください：

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m`はコンパイルエラーです：`declare a key and a value variable when ranging a map`。

**反復順序に頼らないでください。** Vのドキュメントは現在挿入順を説明していますが、その保証は明示的に変更が許されているので、どのキーが先かという論理を決して組み立てないでください。出力が安定していなければならないときは、キーを集めてソートします：

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### 削除とクリア

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## 任意の型の値

マップの値自体がコレクションでもよく、グループ化や数え上げは普通そう書きます：

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

存在しないキーの`words['a']`は空の配列として読め、`<<`がそれを埋めます - エントリは書き込みによって作られます。入れ子のマップも書き込みでは同じように振る舞います：

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

存在しない入れ子のキーの読み取りはやはりゼロ値を返すので、`m['missing']['x']`は`0`です。内側のマップを作るのは書き込みだけです。

## マップは参照

マップの変数は共有データを指し、V 0.5.3ではその参照を代入でコピーできません：

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

独立したコピーには`.clone()`を使うか、マップを関数に渡してください：

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

structに保存されたマップは、そのフィールドを読む者と共有されます：

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## キー

サポートされるキーの型には文字列、整数、真偽値、rune、enum、浮動小数点数があります：

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

structはサポートされるキーの型ではありません：`map key type 'Key' not supported`。配列は0.5.3ではキーとして受け入れられますが、内容ではなく同一性でハッシュされます - `[1, 2]`の下に保存して新しい`[1, 2]`リテラルで引いてもエントリは見つかりません。代わりに文字列、整数、enumのキーを使ってください。

## さらに深く

- **順序は頼るべきでない詳細。** 今日は挿入順に従いますが、ドキュメントはそれが変わりうることを
  許しているので、どんな順序も偶然として扱ってください。
- **`keys()`と`values()`はマップの反復順序に従う**ので、それを当てにしてはいけません。
  出力に使う前にソートしてください。
- **等価は内容を比較する。** `m == n`は両方のマップが同じキーと値 - 入れ子の値も含めて -
  を持つときtrueです：

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **反復中の削除や挿入**は間違えやすい。先にキーを集めてから、削除や更新をしてください。
- **`for k, mut v in m`は値をその場で編集する**ので、マップの正規化に便利です：

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **マップの検索はハッシュ検索。** 平均コストはエントリ数で増えないので、メンバーシップ
  のために配列を走査するよりマップが勝ります。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m`または`for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`を使うか、関数に渡す |
| マップの反復順序に頼る | ドキュメントは順序の変更を許している | 先にキーをソートする |
| 存在しないキーをエラーとして扱う | ゼロ値が得られる（`!`ならパニック） | `in`か`or`を使う |
| `m['missing']!` | `V panic: map key does not exist` | `or { ... }`を使う |
| キーにstruct | `map key type 'Key' not supported` | 文字列かenumを使う |
| 配列をキーにして内容の等価を期待 | 検索は同一性による。新しいリテラルは見つからない | 文字列のキーを使う |
| `mut`なしでマップに書き込む | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## リファレンス

| 形 | 意味 |
|---|---|
| `map[K]V{}` | 空のマップ |
| `{'a': 1, 'b': 2}` | リテラル（型は推論） |
| `m[k]` | 読み取り、なければゼロ値 |
| `m[k] = v` | 挿入または置き換え（`mut`が必要） |
| `m[k]++` | インクリメント、ゼロから開始 |
| `k in m`, `k !in m` | メンバーシップ |
| `m[k] or { default }` | フォールバック付きで読む |
| `m[k]!` | 読む、なければパニック |
| `m.len` | エントリ数 |
| `m.delete(k)`, `m.clear()` | 1つ／すべてを削除 |
| `m.keys()`, `m.values()` | キー／値（順序に頼らない） |
| `m.clone()` | 独立したコピー |
| `m == n` | 内容の等価 |
| `for k, v in m`, `for k, mut v in m` | 反復（順序に頼らない） |

## 演習

1. `fn invert(m map[string]int) map[int]string`を書いてください。
2. 文字列のスライスの中で最も多く現れる単語を報告する関数を書いてください。
3. 1つの配列の下に保存し、等しいリテラルで引いたとき`map[[]int]bool`がどうなるか予想し、
   それから確かめて結果を説明してください。

## 次へ

[文字列](ch08-03-strings.md)
