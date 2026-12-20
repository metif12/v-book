# 第5章：struct

structはフィールドの集まりに名前を付けたものです：既存の型から作る1つの新しい型。Vが点、ユーザー、設定、木のノードをモデル化する方法であり、プログラムのデータのほとんどが取る形です。Vにクラスはありません - structがデータを持ち、メソッドは型に結び付いた関数です - なので、この章はオブジェクトにまつわる話のすべてを扱います：structを定義し、メソッドを与え、埋め込みで組み合わせ、他のモジュールから何が見えるかを制御すること。

## 基本

structの宣言はフィールドを`名前 型`で列挙し、structリテラルは名前でそれらを埋めます：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

フィールドはドットで読みます。位置による形`Point{10, 20}`もあり、宣言順に従います - 短い型には便利で、順序が変わると危険です。

structのフィールドはデフォルトで不変で、structを保持する変数も同じです。フィールドを変えるには両方に`mut`が必要です：

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:`はセクションヘッダです：その下のすべてのフィールドは`mut`のインスタンスで可変になります。`pub:`、`pub mut:`、`pub mut d int`のようなインライン形は可視性を制御し、[アクセス修飾子](ch05-04-access-modifiers.md)で扱います。

## メソッド

メソッドは最初のパラメータがレシーバである関数です：

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

値レシーバはコピーに対して働き、`mut`レシーバは元を変更できます。`str()`は特別です：`println`と文字列補間がそれを呼ぶので、`p`はデフォルトのフィールドダンプではなく`(3, 4)`と表示されます。ポインタレシーバを含む詳細は[メソッド](ch05-02-methods.md)にあります。

## 埋め込みstruct

埋め込みはフィールド名なしでstructを別のstructに入れます。内側の型のフィールドとメソッドが外側へ昇格されます：

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

これは継承ではなく合成です：仮想ディスパッチはなく、`Circle`は`Point`ではありません。[埋め込みstruct](ch05-03-embedded-structs.md)を参照してください。

## アクセス修飾子

フィールドはデフォルトでモジュールにプライベートです。`pub`は他のモジュールから読めるようにし、`pub mut`は読めるが書き込みは親モジュール内だけにします：

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

完全な表に、メソッドと宣言の可視性も加えたものは[アクセス修飾子](ch05-04-access-modifiers.md)にあります。

## さらに深く：structのコピーは浅い

structを代入するとフィールドがコピーされます。スカラーのフィールドはそのままコピーされますが、配列、マップ、文字列のフィールドは共有データを指すヘッダなので、コピーはそのデータを共有します：

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n`は`1`のまま（内側のstructはコピーされた）ですが、`h.items`は変わります（配列のバッファは共有されている）。これは普通の変数と同じ値か参照かの分かれ目で、[変数と可変性](ch03-01-variables.md)で説明されています。

structの宣言は、リテラルがどう構築されるか、型がどう配置されるかを変える属性も受け付けます。最もよく使うのは`@[required]`（すべてのリテラルでフィールドを設定しなければならない）、`@[params]`（末尾のstruct引数を省略できる）、`@[noinit]`（モジュールの外では型を構築できない）、`@[packed]`（フィールド間にパディングなし、C相互運用向け）です。それぞれは[structの定義](ch05-01-defining-structs.md)で実演します。

## この章の中身

| ページ | 扱う内容 |
|---|---|
| [structの定義](ch05-01-defining-structs.md) | 宣言、リテラル、デフォルト値、更新構文、属性 |
| [メソッド](ch05-02-methods.md) | レシーバ、`str()`、ポインタレシーバ、チェーン |
| [埋め込みstruct](ch05-03-embedded-structs.md) | フィールドとメソッドの昇格、名前の衝突 |
| [アクセス修飾子](ch05-04-access-modifiers.md) | `pub`、`mut`、`pub mut`、モジュール境界 |
| [Struct Internals](ch05-06-struct-internals.md) | |

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `x int`と宣言されたフィールドに`p.x = 5` | `` field `x` of struct `Point` is immutable `` | フィールドを`mut:`の下で宣言し、変数も`mut`にする |
| `mut`でない変数を通してフィールドを変更 | 変数が不変 | `mut p := ...`と書く |
| structのコピーが配列を深くコピーすると思う | 両方のコピーが配列のバッファを共有する | フィールドをクローン：`h2.items = h.items.clone()` |
| 埋め込みを継承として扱う | `Point`が期待される場所で`Circle`は受け入れられない | `c.Point`を渡すか、インターフェースを使う |
| フィールドを並べ替えた後の位置リテラル | 値が間違ったフィールドに入る、または型エラー | 名前付きフィールドを使う：`Point{x: 1, y: 2}` |

## 演習

1. `title`、`author`、`tags []string`フィールドを持つ`Book`をモデル化し、`str()`メソッドで表示してください。
2. `Counter` structに`mut`レシーバの`increment()`メソッドを与え、3回呼んでください。
3. `Timestamp` structを`Note`に埋め込み、昇格されたメソッドを`Note`を通して呼んでください。

## 次へ

[第6章：enumとsum型](ch06-enums-and-sum-types.md)
