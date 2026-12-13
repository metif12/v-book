# 第18章：メモリ管理の詳細

プログラムのすべての値はどこかに住んでいます：関数のスタックフレームの中か、それを生んだフレームより長生きできるヒープの上か。その後でヒープのメモリを誰が解放するか - ガベージコレクタか、コンパイラか、あなたか - がこの章の主題です。Vのデフォルトの答えはほとんどすべてのプログラムに合います。この章の残りは別の答えが必要な場合のためのものです。

## 基本

### スタックとヒープ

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

### デフォルトのガベージコレクタ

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

### コレクタを切る：`-gc none`

`-gc none`はコレクタを完全に無効にします。メモリはあなたが解放するかプロセスが終了するまで割り当てられたままです：

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

短命のツール - コンパイラ、変換器、スクリプト - にはこれはしばしば利益です：トレースもポーズもなく、終了時にOSがすべて回収します。長時間動くプログラムには、注意して解放しない限りリークです。

`free()`はポインタにも組み込みのコンテナにも働きます。`unsafe`ブロックに属します - 外で呼ぶとコンパイラが警告します：

```bash
v -gc none main.v
```

### Autofree

`-autofree`は値の寿命が終わる場所にコンパイラが`free`呼び出しを挿入するので、コレクタに届くオブジェクトが減ります：

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

コンパイラは死んでいると証明できるものを解放し、残りはGCに任せるので、autofreeはコレクタを取り除くスイッチではなく補完です。まだwork-in-progressとされており、デフォルトのコレクタが安全な選択のままです。`-manualfree`は挿入される解放を、ビルド単位で、または`@[manualfree]`で関数単位で切ります。

### アリーナ割り当て：`-prealloc`

`-prealloc`は大きなアリーナから割り当て、まとめて解放します。短命でシングルスレッドのバッチ的なプログラム - `-gc none`と同じニッチを、手動の解放なしで - 狙っています：

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v`は`arena allocation`と表示します。`$if prealloc`の条件でライブラリのコードがモードに適応できます。

プログラム内のスコープ付きアリーナには`arena`モジュールをインポートします。アリーナがスレッドに積まれている間、そのスレッドの割り当てはそこから来てまとめて解放されます：

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

`clone()`は`reset()`がメモリを再利用する前に、各結果をアリーナの外へコピーします。アリーナは`-gc none`でビルドした長時間動くプログラムのメモリを抑えておきます。

## さらに深く

### VGC：V自身のコレクタ

VはVで書かれた独自のコレクタ`-gc vgc`も同梱しています。並行マークを伴う並行トライカラーのマークアンドスイープコレクタで、サイズクラス割り当てを行い、Vのコードと1つの小さなプラットフォームヘッダでできているのでクロスコンパイルでも動きます。明示的に選びます：

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

デフォルトはまだBoehmで、`-gc vgc`はオプトインです。利用可能なモードはリファレンスに列挙しています。

### 所有権のチェック：`-ownership`

VにはRustに触発された任意の所有権システムがあり、move後の使用をコンパイル時に捕まえます。デフォルトではオフで、`-ownership`で有効になります。所有された値 - `.to_owned()`や`.clone()`で作った文字列、所有フィールドを含む集約 - を追跡し、moveされた後の使用を拒否します：

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

所有された値の代入はそれをmoveし、値で関数に渡すのもmoveします。`.clone()`は代わりに独立したコピーを作り、`&`はmoveせずに借用します：

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

所有権モードは`ownership`のコンパイル時フラグを定義するので、コードが適応できます：

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

これはチェッカであり、コレクタの代わりではありません：プログラムは`-ownership`と任意のGCモードでビルドできます。すでに動くプログラムに実行して、報告されたものを直すか - ほとんどのプログラムがそうするように - オフのままにしてください。

### structの配置：`sizeof`、パッキング、ヒープ配置

`sizeof`と`__offsetof`はコンパイラが型について決めたことを明らかにします：

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

これらの数は64ビットビルドのものです。structは各フィールドが整列したオフセットから始まるようにパディングされ、だから`Mixed`はフィールドの合計より大きいのです。`@[packed]`はサイズが速度より大事なときにパディングを取り除きます：

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]`は逆方向です：structを常にヒープに割り当てるようコンパイラに伝え、それへの参照がそれを生んだ関数より長生きしなければならないときに重要です：

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### struct of arrays：`@[soa]`

フィールドごとに走査されるデータ - パーティクル、エンティティ、表の列 - では、structの配列はキャッシュを無駄にします：各要素がすべてのフィールドを引きずるからです。`@[soa]`はCバックエンドにstructのための構造体配列（struct-of-arrays）の相棒型を生成させます：フィールドごとに1つの配列、加えて`len`と`cap`、`_new`、`_push`、`_get`、`_free`などのヘルパー付き。相棒はCレベルの型なので、C相互運用を通して触ります：

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

すべての`id`を歩くことは`id`の配列だけに触れます - それがこの配置の要点です。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `byte`を使う | `byte(65)`は`unknown function: byte` | `u8`を使う。`sizeof(u8) == 1` |
| 長時間動くプログラムでの`-gc none` | メモリが無限に成長 | コレクタを保つか、`-autofree`を使うか、手動で解放 |
| サーバーでの`-prealloc` | アリーナはリクエストごとではなくまとめて解放される | コレクタか`arena`のスコープ付きアリーナを使う |
| `-ownership`で所有された文字列を2回渡す | コンパイルエラー：moveされた値の使用 | `.clone()`するか`&s`を渡す |
| `free()`の後に値を使う | 未定義の動作 - メモリは再利用されうる | もう使わないものだけを解放 |
| `[]int`の代入がコピーになると思う | 両方の名前がバッファを共有 | `.clone()`を呼ぶ |
| アドレスが安定しているかのように表示 | 実行やビルドの間で変わる | 表示したアドレスを決して比較しない |

## リファレンス

### コレクタとメモリのフラグ

| フラグ | 効果 |
|---|---|
| （デフォルト）/ `-gc boehm` | Boehm保守的コレクタ |
| `-gc boehm_full`, `-gc boehm_incr` | 完全／インクリメンタル世代別の回収 |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | 2つの最適化版 |
| `-gc boehm_leak` | `gc_check_leaks()`のためのリーク検出モード |
| `-gc none` | コレクタなし。手動で解放するかOSに任せる |
| `-gc vgc` | V自身の並行マークアンドスイープコレクタ |
| `-autofree` | 値が死ぬ場所に解放を挿入 |
| `-manualfree` | それらを挿入しない |
| `-prealloc` | 短命のバッチプログラム用のアリーナ割り当て |
| `-ownership` | コンパイル時のmove/借用チェック |
| `-race` | レース検出器。GCも`-prealloc`も使わない |

### 割り当ての属性

| 属性 | 効果 |
|---|---|
| `@[heap]` | structを常にヒープに割り当てる |
| `@[packed]` | フィールド間のパディングを取り除く |
| `@[soa]` | struct-of-arraysの相棒型を生成する |

### 実行時の関数

| 関数 | 意味 |
|---|---|
| `gc_collect()` | 今すぐ回収を実行（コレクタがあれば） |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | 現在使用中の割り当てブロックのバイト数 |
| `gc_check_leaks()` | `-gc boehm_leak`の下でリークを報告。そうでなければ何もしない |
| `free(ptr)` | ポインタを解放（`unsafe`内） |
| `container.free()` | 配列、マップ、文字列を解放（`unsafe`内） |

### コンパイル時の条件

| 条件 | 真になるのは |
|---|---|
| `prealloc` | `-prealloc`でビルドしたとき |
| `autofree` | `-autofree`でビルドしたとき |
| `ownership ?` | `-ownership`でビルドしたとき |
| `gcboehm` | Boehmを使うとき |
| `vgc ?` | VGCを使うとき |

## 演習

1. ヒープ使用量の例をデフォルトのGCと`-gc none`で実行し、各真偽値を説明してください。
2. 文字列フィールドを持つstructを書き、`-ownership`の下でそれを値で関数に2回渡し、エラーを読んでから`&`のパラメータで直してください。
3. `u8`と`int`を持つstructに`@[packed]`を加え、付けた場合と付けない場合の`sizeof`を比較してください。

## 次へ

[第19章：ツール](ch19-tooling.md)
