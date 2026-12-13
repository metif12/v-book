# 配列

配列はVの働き者のコレクションです。配列は1つの型の値の連続した成長可能な列で、`[]T`と書きます - プログラムのほとんどすべてのリストに使う型です。このページは動的配列、固定長配列、スライス、そしてそれらを快適に扱えるメソッドを扱います。

## 基本

配列リテラルは角括弧の中に要素を列挙します。`<<`は追加、`.len`は数え、`[i]`は要素を1つ読みます：

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

型はいつでも書き下せます：`[]int`、`[]string`、`[][]f64`（配列の配列）。要素の型はリテラルか、追加する値から推論されます。

### サイズを指定して作る

`[]T{len: n}`は`n`個のゼロ値を作り、`init:`はそれらを埋め、`cap:`は長さを変えずに場所を予約します：

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### 境界チェック

インデックスはチェックされます。末尾を越えた読み書きは、たまたまそこにあるメモリに触れるのではなくパニックします：

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

そのパニックが要点です：範囲外のインデックスは静かなバグではなく、大きな声のバグになります。

### 反復

`for v in a`は値を、`for i, v in a`はインデックスも、`for mut v in a`は各要素への可変の参照を生成します：

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## スライス

スライスは配列の要素への眺めで、範囲で書きます：

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

始点は含まれ終点は含まれないので、`data[1..4]`は要素1、2、3を持ちます。`a[n]`は最初の`n`個を捨て、`..n`は`n`で止まります。

### 負のインデックスと`#`の関門

素のインデックスは負の数を拒否します（`error: negative index -1`）。配列と括弧の間の`#`が末尾からの形を有効にします：

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]`は最後の要素、`a#[-3..]`は最後の3つ、`a#[..-3]`は最後の3つを捨てます。スライスでは`#`の形はクランプもします：10要素の配列に対する`a#[20..30]`はパニックではなく空の配列です。

### スライスはメモリを共有する

スライスは親のバッファを指します。それを通した書き込みは親を書き換えます：

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99`が`a[1]`を変えました。追加は違います：`s << 6`はスライスを成長させ、そのとき背後の記憶域を先にクローンするので、`a`はそのままです。`unsafe`ブロックは例を静かに保つためだけにあります - 可変の配列からスライスを取る（または可変の変数へ入れる）と、後で追加したときにクローンされるので、Vは注意を表示します。最初から独立したコピーが欲しいときは`.clone()`を使ってください：

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## 固定長配列

`[N]T`は長さが型の一部である配列です。成長せず、値です：代入すると全体がコピーされます。

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f`は`[1, 1, 1]`のままですが`g`は`[9, 1, 1]`になりました。サイズが仕様の一部であるバッファ - 4バイトのヘッダ、色の3つ組 - には固定長配列を、成長するすべてのものには`[]T`を使ってください。

引っかかりやすい2つの詳細：固定長配列は`{}`か`{init: value}`で初期化し、リストでは初期化しません（`[3]int{1, 2, 3}`はエラー：`array initializer elements must use square brackets`）。そしてそれをスライスすると普通の動的配列になります：`f[1..]`は`[]int`です。

## 覚えておく価値のあるメソッド

配列のメソッドは、プログラムがリストに対して行うことのほとんどをカバーします：

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it`は`filter`、`map`、`any`、`all`、`count`における現在の要素です。`sort()`は昇順、`sort(a > b)`は降順に並べます。`index`は値がなければ`-1`を返します。

挿入と削除は要素をずらします：

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop`は最後の要素、`pop_left`は最初、`delete(i)`は`i`の要素を削除します。`reverse()`は逆順にしたコピーを返し、`reverse_in_place()`は配列自体を逆順にします。

## arraysモジュール

標準ライブラリの`arrays`モジュールは、すべての配列に載せるべきでないアルゴリズムを保持します：検索、畳み込み、チャンク化、集合的な操作。

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

失敗しうる関数はresultを返すので`!`で展開します。完全なリストは`v doc arrays`にあります。

## さらに深く

- **配列の変数はデータではなくヘッダ。** ポインタ、長さ、容量を持ちます。`mut b := a`は
  ヘッダをコピーするので、`b[0] = 99`は`a`からも見えます。`.clone()`はバッファをコピーします。
- **Vの所有権チェックは安全でない別名を止める。** 不変の変数から`mut`の変数へ配列を
  コピーすると拒否されます：
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``。
- **容量は幾何級数的に伸びる。** 配列が満杯のときに追加すると容量が倍になります
  （2、4、8、16...）。だから`<<`は平均して安いのです：

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **配列の追加はその要素を追加する。** 両方とも`[]int`のとき`a << b`は`a`を`b`の
  すべてで拡張し、`[0, ...a, 5]`はリテラルの中で配列を展開します：

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join`は文字列用。** `['a', 'b'].join('-')`が動くのは要素の型が`string`だからで、
  `[1, 2].join('-')`は`unknown function: join`になります。先に`.map(it.str())`で
  変換してください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `a[a.len]`を読む | `V panic: array.get: index out of range` | `0 .. a.len - 1` の範囲だけでインデックスする |
| `a[-1]` | `error: negative index -1` | `a#[-1]`を使う |
| `[1, 2].join('-')` | `unknown function: join` | 先に文字列へmapする |
| 不変の配列への追加 | `a`は不変で、`mut`で宣言する必要がある | `mut a := ...` |
| `b := a`がコピーになると思う | 両方の名前がバッファを共有する | `a.clone()`を使う |
| スライスへ追加して親が伸びると思う | スライスはバッファをクローンする | 親を保つか、スライスの結果を使う |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}`を作ってから代入するか、`{init: 7}` |

## リファレンス

| 形 | 意味 |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | 動的配列を作る |
| `[N]T{}` / `[N]T{init: v}` | 固定長配列を作る |
| `a << v` | 要素を1つ追加（または配列の全要素） |
| `a[i]`, `a[i] = v` | チェック付きインデックス |
| `a#[-1]` | 末尾からのインデックス |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | スライス |
| `a#[..-3]`, `a#[-3..]` | 末尾からのスライス（クランプ付き） |
| `a.len`, `a.cap` | 長さと容量 |
| `a.clone()` | 独立したコピー |
| `for v in a`, `for i, v in a`, `for mut v in a` | 反復 |
| `a.sort()`, `a.sort(a > b)` | 昇順／比較関数付きでソート |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | 関数的なヘルパー |
| `a.contains(v)`, `a.index(v)` | 検索（`index`はなければ`-1`） |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | 位置による変更 |

## 演習

1. `sort`を使わずに`[]int`の最大の要素を返す関数を書いてください。
2. `[][]int`の行列を作り、それを転置する関数を書いてください。
3. `filter`と`map`だけを使って、`[1, 2, 3, 4, 5]`を`[4, 8]`にしてください。

## 次へ

[マップ](ch08-02-maps.md)
