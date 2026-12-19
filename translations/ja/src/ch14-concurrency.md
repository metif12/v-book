# 第14章：並行性

ほとんどのプログラムは待つことに時間を使います：ディスク、ネットワークの応答、長い計算。並行性はその待ちの間にプログラムが別のことをできるようにします。Vはそのための道具を3つ与えます：

- `go`は関数をバックグラウンドで開始し、そのことを忘れます。
- `spawn`は関数をバックグラウンドで開始し、待つことのできるハンドルを返します。
- チャネルと`sync`モジュールが、動いている部分の間で値を運び、共有するメモリを保護します。

この章は単純な形から始まり、並行プログラムが正しいのか単に運が良いのかを決める詳細で終わります。


## In this chapter

- [Starting Tasks](ch14-01-starting-tasks.md)
- [Channels](ch14-02-channels.md)
- [Shared State and Locks](ch14-03-shared-state-and-locks.md)
- [Atomics and select](ch14-04-atomics-and-select.md)
- [Structured Concurrency](ch14-05-structured-concurrency.md)

## さらに深く

### チャネルを閉じることが実際にすること

`close()`の後、バッファが空になるまで受信はゼロ値で成功し続け、その後はすぐにゼロ値を返します。それを検出するのが`or`の分岐です：

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	x := <-ch
	println('received ${x}')
	println('closed: ${ch.closed}')
}
```
```output
received 0
closed: true
```

閉じたチャネルへの送信は実行時パニックです（`V panic: push on closed channel`）。送信側が閉じる側と競合しうるときは、送信の`or`の形を使ってください：

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	ch <- 1 or { println('send failed: ${err}') }
	println('still running')
}
```
```output
send failed: channel closed
still running
```

`ch.closed`は読めるプロパティで、`ch.len`はバッファされている値の数を報告します。

`close()`はエラーも取れます。受信側はそれを`or`の分岐で見ることができ、チャネルをプロデューサがなぜ止まったかを報告する手段に変えます：

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch.close(error('producer finished'))
	for {
		x := <-ch or {
			println('stopped: ${err}')
			break
		}
		println(x)
	}
}
```
```output
1
stopped: producer finished
```

### 知っておく価値のあるチャネルのルール

Vのチャネルは双方向です。送信専用や受信専用のチャネル型はないので、これはコンパイルできません：

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

チャネルは反復可能でもありません。これはコンパイルエラーです：

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

代わりに`for { x := <-ch or { break } }`を使ってください。チャネルはstructや関数の値さえ運べます：

```v
fn main() {
	ch := chan fn (){cap: 1}
	ch <- fn () {
		println('called from a channel')
	}
	f := <-ch
	f()
}
```
```output
called from a channel
```

### クロージャは明示的に捕捉する

クロージャは使うすべての外側の変数を角括弧に列挙しなければなりません。コンパイラは暗黙の捕捉を拒否します：

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

修正は`fn [msg] () {`です。ループの中では、ループ変数を捕捉して反復ごとのコピーを得ます：

```v
fn main() {
	mut fns := []fn ()
	for i in 0 .. 3 {
		fns << fn [i] () {
			println(i)
		}
	}
	for f in fns {
		f()
	}
}
```
```output
0
1
2
```

リストの中の`i`を捕捉すると各クロージャが独自のコピーを持つので、3つの関数は`0 1 2`を表示します。

### `go`、`spawn`、メソッドのレシーバ

`go`と`spawn`は関数にもメソッドにも働きますが、`mut`の値レシーバを持つメソッドはこの方法で開始できません：

```v ignore
struct Counter {
mut:
	n int
}

fn (mut c Counter) inc() {
	c.n++
}

fn main() {
	mut c := Counter{}
	go c.inc() // error: method in `spawn` statement cannot have non-reference mutable receiver
}
```

参照レシーバ（`fn (c &Counter) read()`）を使うか、データを明示的に渡してください。`go`の呼び出しは戻り値も静かに捨てます。それを保つのは`spawn`の形です：

```v
fn work() int {
	return 1
}

fn main() {
	go work() // the 1 is thrown away
	t := spawn work()
	println(t.wait())
}
```

### プロセスは`main`とともに終わる

`main`が戻ると、goroutineがまだ動いていてもプロセスは終了します：

```v
import time

fn main() {
	go fn () {
		time.sleep(5 * time.second)
		println('never printed')
	}()
	println('main returns now')
}
```

だから`WaitGroup.wait()`や`handle.wait()`が重要なのです：合流がなければ、バックグラウンドのタスクは仕事の途中で殺されるかもしれません。

### ワーカープール

チャネルとWaitGroupを組み合わせると標準的なワーカープールになります：プロデューサがジョブを送り、ワーカーがそれらを消費し、ジョブのチャネルを閉じるとワーカーが終わります。

```v
import sync

fn worker(jobs chan int, results chan int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 10}
	results := chan int{cap: 10}
	mut wg := sync.new_waitgroup()
	for _ in 0 .. 3 {
		wg.add(1)
		go worker(jobs, results, mut wg)
	}
	for i in 1 .. 6 {
		jobs <- i
	}
	jobs.close()
	wg.wait()
	results.close()
	mut sum := 0
	for {
		r := <-results or { break }
		sum += r
	}
	println(sum)
}
```

合計は常に55（`1 + 4 + 9 + 16 + 25`）ですが、どのワーカーがどの二乗を計算するかは固定されていません。

### 共有変数とクロージャ

`shared`の変数はクロージャに捕捉してそこでロックすることはできません：捕捉はそれをコピーし、コピーはもう共有ではありません。コンパイラは`` `counter` must be declared as `shared` variable to be locked ``と言います。共有データは`shared`パラメータで宣言した関数に渡すか、goroutine 間の仕事にはミューテックスで保護したstructを使ってください。

### `goroutines`モジュール

標準ライブラリにはREADMEでexperimentalと記された`goroutines`モジュールもあります。Go風のGMPスケジューラ（OSスレッド上に多重化されたgoroutine）を説明しており、`import goroutines`は普通の`go`構文と並んでコンパイルできます。experimentalなので、この章で示した`go`と`spawn`の形が頼るべきものです。

### レースを見つける

サポートされているプラットフォームでは、`-race`でコンパイルするとThreadSanitizerの下で実行されます：

```bash
v -race run main.v
```

レースビルドは競合するアクセスをスタックトレース付きで報告します。遅くメモリも多く使い、すべてのターゲットで使えるわけではありません - Windowsで`v -race`はサポートされるプラットフォームのリストを報告します。CIで使い、デフォルトのビルドにはしないでください。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `main`が`go`を待つと思う | goroutineが走る前にプロセスが終わることがある | `sync.WaitGroup`か`spawn(...).wait()`を使う |
| ロックなしで共有データに触る | データレース：結果はタイミング次第 | `sync.Mutex`、または`shared` + `lock`/`rlock` |
| クロージャで変数を暗黙に捕捉 | コンパイルエラー：inherited variableとして明示的に列挙しなければならない | `fn [x] () {`と書く |
| `mut`値レシーバへの`go c.inc()` | コンパイルエラー：非参照の可変レシーバ | `&T`レシーバを使うか値を渡す |
| `for x in ch` | コンパイルエラー：`chan T`はインデックスできない | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | コンパイルエラー：チャネルは双方向 | 素の`chan T`を使う |
| `or`なしで閉じたチャネルへ送信 | 実行時パニック：push on closed channel | `ch <- v or { ... }` |
| コピーされた`shared`変数をロック | コンパイルエラー：クロージャのコピーは共有ではない | `shared`パラメータとして渡すか、ミューテックスを使う |

## リファレンス

| 操作 | 意味 |
|---|---|
| `go f()` | `f`を並行に開始し、結果を捨てる |
| `t := spawn f()` | `f`を開始し、ハンドルを保つ |
| `t.wait()` | 終わるまでブロックし、結果を返す |
| `ch := chan T{}` | バッファなしチャネル |
| `ch := chan T{cap: n}` | `n`個の値の余地があるバッファ付きチャネル |
| `ch <- v` | 送信（満杯またはバッファなしでブロック） |
| `x := <-ch` | 受信（空でブロック） |
| `x := <-ch or { ... }` | 受信、閉じたチャネルの分岐付き |
| `ch <- v or { ... }` | 送信、閉じたチャネルの分岐付き |
| `ch.close()` | これ以上の送信なし |
| `ch.closed` / `ch.len` | 閉じたフラグ／バッファされた値 |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | 非ブロッキング、`.success`か`.not_ready`を返す |
| `select { ... }` | 最初に準備できたチャネル操作が勝つ |
| `lock x { ... }` / `rlock x { ... }` | `shared`変数への排他／共有アクセス |

| `sync`の項目 | 用途 |
|---|---|
| `sync.WaitGroup` | タスクのグループを待つ |
| `sync.Mutex` | 一度に1つの書き手 |
| `sync.RwMutex` | 多くの読み手か1つの書き手 |
| `sync.Once` | 関数をちょうど1回実行 |
| `sync.stdatomic` | ロックフリーの整数とポインタの操作 |

## 演習

1. それぞれ自分のidを表示する3つのgoroutineを開始し、`WaitGroup`で合流させ、その後に`done`を表示してください。
2. チャネルのパイプラインを作ってください：1つのgoroutineが1から10の数値を送り、2つ目がそれらを二乗し、mainのgoroutineが結果を合計します。
3. `sync.Mutex`付きの`Counter`を書き、それぞれ1を千回加える10個のgoroutineを走らせ、最終値が10000であることを確認してください。それからロックを外して、結果がまだ10000か見てください。

## 次へ

[第15章：Veb Webフレームワーク](ch15-veb-web-framework.md)
