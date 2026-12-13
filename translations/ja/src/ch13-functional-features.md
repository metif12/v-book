# 第13章：関数型機能

Vは関数型言語ではありませんが、コードを短くする部分だけを借りています：関数は値であり、他の関数に渡せ、書かれたスコープの変数を運べます。

## 関数は値

関数の型はそのシグネチャのように書きます - `fn (int) int`は「`int`を取り`int`を返す関数」です：

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## 無名関数

関数リテラルには名前がありません：

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## クロージャはコピーを捕捉する

クロージャは外側の変数を使う関数です。Vはそれらを`fn`の後の角括弧に列挙することを要求します：

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

捕捉は**コピー**です。`inc`は自分自身の`count`を所有してそれを増やすので、1と2を表示します - 一方`main`の`count`は0のままです。捕捉は状態を共有しません。

返されるクロージャは捕捉したコピーを生かし続けます：

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## 配列のメソッド

配列は関数を受け取れ、そうでなければループで書くことのほとんどをカバーできます：

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## 比較関数でソートする

`sort()`は比較可能な要素を並べますが、`sort_with_compare`はあなたに決めさせます。比較関数はポインタを受け取り、負、ゼロ、正を返します：

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## さらに深く

- 配列に`reduce`はありません - ループか自分自身のヘルパーを使ってください。
- 捕捉のリストは必須です：外側の変数を列挙せずに使うのはコンパイルエラーです。
- 捕捉はコピーなので、状態を共有するには参照的なもの（配列やマップ）を捕捉するか、メソッド付きのstructを使ってください。
- 関数の型はパラメータ、structのフィールド、戻り値の型として働きます - コールバックはそうやって作られます。
- クロージャの捕捉した値は、それを生成した関数が戻った後でも、クロージャ自身と同じだけ生きます。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| 外側の変数を列挙せずに使う | コンパイルエラー：inherited variableとして明示的に列挙しなければならない | `fn [x] () { ... }`と書く |
| 捕捉が書き戻すと思う | 外側の変数は変わらない | 値を返すか、共有のコンテナを捕捉する |
| `nums.reduce(...)`を呼ぶ | 未知の関数 | ループを使う |
| 比較関数が`&int`ではなく`int`を取る | 型の不一致 | `fn (a &int, b &int) int`を使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `fn (int) int` | 関数の型 |
| `fn (x int) int { ... }` | 無名関数 |
| `fn [x, mut y] () { ... }` | 捕捉付きのクロージャ |
| `arr.map(fn (x T) U { ... })` | 各要素を変換 |
| `arr.filter(fn (x T) bool { ... })` | 一致する要素を残す |
| `arr.any(...)` / `arr.all(...)` | 1つでも／すべて一致するか |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | カスタム順序 |

## 演習

1. `f`を配列にマップする`fn apply_all(xs []int, f fn (int) int) []int`を書いてください。
2. カウンタのクロージャを作り、外側の変数が変わらない理由を説明してください。
3. 文字列の配列を長さ順に`sort_with_compare`でソートしてください。

## 次へ

[第14章：並行性](ch14-concurrency.md)
