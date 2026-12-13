# sum型

sum型は、決まった型の集合のうちちょうど1つを保持する型です。インターフェースや型のない塊に頼らずに「この値は円か矩形のどちらか」に答えるVの方法です：コンパイラは可能なすべてのバリアントを知っており、`match`がそれぞれを正しいフィールドで扱えます。

## 基本

`type Name = A | B | C`でsum型を宣言します：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

`Shape`が期待される場所に`Circle`を渡すと暗黙に変換されます。`Circle`の分岐の中ではコンパイラが`s`を`Circle`に絞り込むので、`s.radius`は合法です。変換は明示的に書くこともできます：`Shape(c)`。

## `is`と`as`

`is`はバリアントをテストし、`if`の中では型を絞り込みます：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as`は、どれかすでに分かっているときにsumの値をバリアントへ変換します：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

間違ったバリアントへの`as`キャストはコンパイルエラーではなく実行時パニックです。パニックは`as cast: cannot cast main.Rectangle to main.Circle`と表示します。`match`か`is`チェックを優先してください。

## 1つの分岐に複数のバリアント

同じように扱うなら、分岐は複数の型を列挙できます：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

その分岐は単一のバリアントに絞り込まれないので、中でバリアント固有のフィールドは読めません。

## sum型のメソッド

メソッドは他の型と同じくsum型に結び付き、それぞれが`self`に対してmatchします：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## プリミティブと配列をバリアントに

バリアントはstructである必要はありません - プリミティブ、配列、参照を含む任意の型が使えます：

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## さらに深く

### matchは網羅的でなければならない

すべてのsum型のバリアントが`match`に現れなければ、コンパイラは拒否します：

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

すべてのバリアントをカバーした後は、`else`を加えること自体がエラーになります：コンパイラはmatchが網羅的で`else`は不要だと言います。`else`は本当に扱っていないバリアントがある間だけ使ってください。

### 等価と表示

sumの値はペイロードが比較できるとき`==`と`!=`で比較でき、バリアントを包んだsum型として表示されます：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### 1つの型だけの`type`宣言は別の型

`type One = Circle`はエイリアスではありません：唯一のバリアントが`Circle`である新しい名前付きの型で、`One(Circle{...})`と表示されます。

### sum型は参照を保持できる

バリアントは参照でもよく、再帰的な構造が子をコピーするのを防ぎます：

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `match`でバリアントを欠く | `` match must be exhaustive `` | 分岐か`else`を加える |
| すべてのバリアントをカバーした上での`else` | `` match expression is exhaustive, `else` is unnecessary `` | `else`を削除する |
| 絞り込みなしの`s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | `Circle`分岐か`if s is Circle`を使う |
| `Rectangle`への`s as Circle` | 実行時パニック：`as cast: cannot cast ...` | 先に`is`で確認するか、`match`を使う |
| `none`をバリアントに加える | `` named sum type cannot have none as its variant `` | optionalなsum型には`?Shape`を使う |
| インターフェースの動的ディスパッチを期待 | sum型は具体的な型の閉じた集合 | 開いたポリモーフィズムにはインターフェースを使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `type S = A ...` | sum型を宣言。バリアントは`|`で区切る |
| `S(a)` | バリアントをsum型へ変換 |
| `match s { A { ... } B { ... } }` | 各バリアントを絞り込みながら扱う |
| `s is A` | バリアントをテスト。`if`の中で絞り込む |
| `s as A` | バリアントへ変換。間違うとパニック |

## 演習

1. `type Expr = int | string`を定義し、`match`を使って`describe(e Expr) string`を書いてください。
2. `Shape`に`Square`バリアントを加え、すべてのバリアントを扱う`perimeter()`メソッドを書いてください。
3. 間違ったバリアントに`as`を1回呼び、パニックを読んでから`is`で書き直してください。

## 次へ

[パターンマッチング](ch06-03-pattern-matching.md)
