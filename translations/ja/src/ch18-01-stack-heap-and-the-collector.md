# Stack, Heap and the Collector

ローカルのスカラーと小さなstructはスタックに住みます。それらは安価です：割り当てはスタックポインタを動かすことで、解放は関数が戻るときに自動的に起きます。

ヒープのメモリは違います。必要に応じて割り当てられ、ポインタを通して共有され、別に解放されます。文字列、配列、マップはヒープに裏付けられ、アドレスが関数の外へ逃げるstructはコンパイラによってヒープへ昇格されます。

だから2つのグループでコピーの振る舞いが違うのです：

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

structは値です：`b := a`はそれをコピーするので`a`は変わりません。配列の変数は共有バッファを指す小さなヘッダです：`ys := xs`はヘッダをコピーするので、両方の名前が同じ要素を見ます。独立した配列が欲しいときは`.clone()`を使ってください。

## デフォルトのガベージコレクタ

デフォルトでVはガベージコレクタを同梱します：もう何も指していないヒープのメモリがあなたの代わりに回収されます。普通に割り当て、`free`は決して呼びません：

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

デフォルトのコレクタはBoehm-Demers-Weiserコレクタ（`-gc boehm`）です。プログラムがまだ到達できるものをトレースし、残りを回収します：何も指していないメモリは解放され、まだ到達可能なメモリは - 厳密に必要なより少し長く保持されても - 保持されます。

コレクタに何をしているか尋ねられます。`gc_heap_usage()`は`GCHeapUsage` structを返し、`gc_memory_use()`は使用中のバイト数を返します：

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

同じプログラムを`-gc none`でコンパイルすると`false`を3回表示します：コレクタがなければ報告するものはありません。
