# Memory Strategies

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

## Autofree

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
