# 埋め込みstruct

埋め込みはフィールド名なしで1つのstructを別のstructに入れます。内側のstructのフィールドとメソッドが外側へ昇格され、Vが継承なしで「has a」の関係を表現する方法になります：`Circle`は`Point`と半径を持ち、点のフィールドを直接使えます。

## 値を埋め込む

外側のstructの中で、型名だけを1行に書きます：

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

埋め込まれたフィールドは型名を保つので、`p.Name.first`は常に明示的な形として使えます。昇格のおかげで`p.first`と書けるのです。

## 昇格されたフィールドの初期化

リテラルは内側のstructを手で作る代わりに、昇格された名前を直接設定できます：

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

どちらのスタイルも有効です。複数の埋め込みstructがフィールド名を共有するときは、明示的な`Name: Name{...}`の形がより明快です。

## メソッドのための埋め込み

埋め込むよくある理由はメソッドの昇格です。小さな再利用可能な型がその振る舞いを連れてきます：

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note`は自分自身の`text`と、`Timestamp`から来た`age_seconds`を持ち、何も宣言していません。

## 名前の衝突を解決する

2つの埋め込み型が同じ名前を公開すると、参照は曖昧になり、コンパイラはそれを拒否します：

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

修正は使う場所で明示することです：

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

外側のstruct自体に宣言されたフィールドは、同名の単一の埋め込みフィールドに勝ります：

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## さらに深く

### 外側のメソッドは昇格されたものを上書きする

外側の型が埋め込み型のメソッドと同じ名前のメソッドを宣言すると、直接の呼び出しでは外側が勝ちます。埋め込まれたメソッドはフィールド名を通して届いたままです：

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()`は昇格されたメソッド、`c.describe()`は`Child`のもの、`c.Base.describe()`は埋め込まれたものです。

### モジュールをまたぐと、エクスポートされたメンバーが昇格される

別のモジュールの`pub` structを埋め込むと、その`pub`フィールドと`pub`メソッドが昇格され、外側の型は自分のもののように使えます：

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### 埋め込みは継承ではない

埋め込まれたstructはstructの中の値であり、基底クラスではありません。仮想ディスパッチはありません：埋め込み値へのメソッド呼び出しは、その値自身のメソッドを実行します。そして`Note`は`Timestamp`が期待される場所に渡せません - 代わりに`note.Timestamp`を渡してください：

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

ポリモーフィズム - 1つの関数が複数の型を受け入れること - が必要なら、代わりにインターフェースかsum型を使ってください。[第6章](ch06-enums-and-sum-types.md)を参照。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| 2つの埋め込み`value`フィールドがある`o.value` | `` ambiguous field `value` `` | 修飾する：`o.Alpha.value` |
| 昇格されたフィールドをサブタイプだと思う | `Note`は`Timestamp`ではない | `note.Timestamp`を渡す |
| 埋め込みstructの初期化を忘れる | ゼロ値になる | `Name: Name{...}`か昇格フィールドを設定する |
| 外側のメソッドが仮想的に上書きされると思う | 外側のメソッドが名前で単に勝つ | 内側のものには`c.Base.describe()`を呼ぶ |

## リファレンス

| 形 | 意味 |
|---|---|
| `struct Outer { Inner }` | `Inner`を値として埋め込む |
| `Outer{Inner: Inner{...}}` | 埋め込まれた値を明示的に初期化 |
| `Outer{field: ...}` | 昇格されたフィールドを直接初期化 |
| `o.field` | 昇格されたフィールドアクセス |
| `o.Inner.field` | 明示的なフィールドアクセス |
| `o.method()` | 昇格または上書きされたメソッド呼び出し |
| `o.Inner.method()` | 埋め込み型のメソッドを明示的に呼ぶ |

## 演習

1. `Rect`を`Frame`に埋め込み、`Frame`で昇格されたメソッドを示してください。
2. 両方とも`Timestamp`を埋め込む2つのstructを書き、それぞれに`age_seconds`を呼んでください。
3. わざと名前の衝突を作り、呼び出し側で明示することで直してください。

## 次へ

[アクセス修飾子](ch05-04-access-modifiers.md)
