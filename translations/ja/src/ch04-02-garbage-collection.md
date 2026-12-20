# ガベージコレクション

すべてのヒープ割り当てには、それを解放する誰かが必要です。Vのデフォルトの答えはガベージコレクタです：もう何も指していないメモリを見つけて回収します。ほとんどのプログラムはそのデフォルトのまま、何も考えません。

## デフォルトのコレクタ

別のモードを求めない限り、VはBoehm-Demers-Weiser保守的ガベージコレクタを使います。「保守的」とは、ポインタに見えるものは何でもポインタとして扱うという意味です：オブジェクトを必要以上に少し長く生かすことはありますが、まだ到達可能なものを決して解放しません。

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

このために`free()`を呼ぶことはありません。代償はトレースのための少しのCPUと、望むより遅く返されるかもしれないメモリです。

## モードを選ぶ

| モード | フラグ | 誰が解放するか | 向いているもの |
|---|---|---|---|
| Boehm GC（デフォルト） | `-gc boehm`または指定なし | コレクタ | 普通のプログラム、サーバー、長時間動くもの |
| コレクタなし | `-gc none` | あなた、または終了時にOS | 短命のツール、コンパイラ、バッチジョブ |
| アリーナ | `-prealloc` | 終了時にすべて一度に | 単発・シングルスレッドのバッチ処理 |
| Autofree | `-autofree` | コンパイラが解放を挿入 | コレクタを動かしてはいけないプログラム |

## -gc none

```bash
v -gc none main.v
```

何も回収されません。メモリはあなたが解放するかプロセスが終了するまで残ります。一度動いて終わるツール - コンパイラ、変換器、スクリプト - では、これはしばしば大きな利益です：トレースもポーズもなく、終了時にOSがすべて回収します。

手放すもの：参照サイクルはリークし、長時間動くプログラムは`unsafe { ptr.free() }`で手動解放しない限り無限に成長します（[メモリ管理](ch04-ownership-and-memory.md)を参照）。

## -prealloc

```bash
v -prealloc main.v
```

割り当ては大きなアリーナから行われ、プロセス終了時にすべて解放されます。短命でシングルスレッドのバッチ的なプログラムに向いており、サーバーには向きません。

## -autofree

コンパイラは値が使われなくなった場所に解放を挿入します。コレクタより厳格です：コンパイラが追えない形での共有は、リークさせるのではなく拒否します。[Autofree](ch04-03-autofree.md)で扱います。

## 0.5.xの新機能

V 0.5.2で、知っておく価値のあるメモリ機能が2つ追加されました：

- **VGC** - Vで書かれた（Goから翻訳された）並行トライカラーのマークアンドスイープコレクタで、上の古典的なモードと並んで使えます。
- **`-ownership`** - moveされた後の値の使用を拒否する、任意のコンパイル時チェッカ：

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## レースビルド

`-race`はデフォルトのコレクタを必要とします：`-gc none`と`-prealloc`は割り当てをThreadSanitizerから隠してしまいます。レーステストしたいプログラムは、GCの下で動かすプログラムです。

## さらに深く

- Boehmはトレース中に世界を止めます。レイテンシに敏感なホットループは割り当てを少なくすべきです。さもないとポーズがテールに出ます。
- メモリはOSにすぐ返されないので、急増の後もプロセスのRSSが高いままになることがあります。コレクタとしては普通のことです。
- `v -stats run main.v`は割り当てを報告します - モードを変える前に測ってください。

## リファレンス

| フラグ | 効果 |
|---|---|
| （デフォルト）/ `-gc boehm` | Boehmトレーシングコレクタ |
| `-gc none` | コレクタなし。手動かOSによる片付け |
| `-prealloc` | アリーナ割り当て、終了時に解放 |
| `-autofree` | コンパイラが挿入する解放 |
| `-ownership` | コンパイル時のmoveチェック（コレクタではない） |
| `-race` | レース検出器。デフォルトのコレクタが必要 |

## 演習

1. 同じプログラムをデフォルトのGCと`-gc none`でビルドし、`v -stats run`の出力を比較してください。
2. サーバーを`-prealloc`でビルドすべきでない理由を説明してください。
3. `-race`はなぜ`-gc none`では動かないのでしょうか？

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

## アリーナ割り当て：`-prealloc`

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

## 次へ

[Autofree](ch04-03-autofree.md)
