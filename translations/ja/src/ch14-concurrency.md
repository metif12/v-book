# 第14章：並行性

ほとんどのプログラムは待つことに時間を使います：ディスク、ネットワークの応答、長い計算。並行性はその待ちの間にプログラムが別のことをできるようにします。Vはそのための道具を3つ与えます：

- `go`は関数をバックグラウンドで開始し、そのことを忘れます。
- `spawn`は関数をバックグラウンドで開始し、待つことのできるハンドルを返します。
- チャネルと`sync`モジュールが、動いている部分の間で値を運び、共有するメモリを保護します。

この章は単純な形から始まり、並行プログラムが正しいのか単に運が良いのかを決める詳細で終わります。

## 基本

### `go`で仕事を始める

関数呼び出しの前に`go`を置くと、その呼び出しはプログラムの残りと並行して走ります：

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go`はすぐに返ります。上の行の順序は固定されておらず、ワーカーが何か表示する前にプログラムが終わることさえあります。それがgoroutineの要点です：依存できる関数呼び出しではなく、独立した仕事です。

`go`の呼び出しは戻り値を捨てます。結果が必要なら`spawn`を使ってください。

### `spawn`で1つのタスクを合流させる

`spawn`も関数を開始しますが、スレッドのハンドルを返します。ハンドルの`wait()`を呼ぶと関数が終わるまでブロックし、その戻り値を与えます：

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()`はハンドルごとに1回しか呼べず（2回目は実行時に失敗します）、バックグラウンドのタスクを合流したタスクに変えるものです。クロージャも同じように使えます：

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

### `sync.WaitGroup`でグループを待つ

複数のgoroutineがすべて終わってからプログラムを続けたいときは、`sync.WaitGroup`を使います。各タスクを始める前にカウンタに1を加え、タスクが終わったら完了を印し、カウンタがゼロになるのを待ちます：

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

`defer`は、ワーカーが`return`で早く抜けても`done()`を保証します。`wait`が始まった後に`add`を呼ぶのはバグです：新しいタスクがまだ動いている間にwaitが返ることがあります。

### チャネル

チャネルはgoroutine間の型付きのパイプです。送信は`<-`を左に、受信は右に置きます：

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	println(<-ch)
	println(<-ch)
}
```
```output
1
2
```

`chan int{}`はバッファなしです：送信は誰かが受信するまでブロックします。`chan int{cap: 2}`は2つの値の余地があるので、上の送信はブロックしません。これは別のgoroutineに仕事を渡す古典的な方法です：

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

mainのgoroutineは送信側が42を入れるまで`<-ch`でブロックします。

### チャネルを閉じる

`close()`はもう値が送られないことを伝えます。閉じたチャネルからの受信は要素のゼロ値を返し、`or`の分岐が、本物の値が届いたのではなくチャネルが閉じたことを教えてくれます：

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	ch.close()
	for {
		x := <-ch or { break }
		println(x)
	}
	println('channel closed')
}
```
```output
1
2
channel closed
```

この`for` + `or { break }`の形がVでチャネルを空にする方法です：`for x in ch`の形はありません。

### ブロックしない送受信

`try_push`と`try_pop`は決してブロックしません。enumを返します：操作が起きたら`.success`、今はチャネルが値を受け取れないか供給できないなら`.not_ready`：

```v
fn main() {
	ch := chan int{cap: 1}
	println(ch.try_push(7))
	println(ch.try_push(8))
	mut out := 0
	println(ch.try_pop(mut out))
	println(out)
}
```
```output
success
not_ready
success
7
```

### 共有状態を保護する

調整なしで同じ変数に書き込む2つのgoroutineはデータレースを生みます：結果はタイミング次第です。`sync.Mutex`は、その値に触れるコードの区間を一度に1つのgoroutineだけが実行するようにします：

```v
import sync

struct Counter {
mut:
	mu    &sync.Mutex
	count int
}

fn (mut c Counter) add(n int) {
	c.mu.lock()
	c.count += n
	c.mu.unlock()
}

fn (c Counter) get() int {
	c.mu.lock()
	defer {
		c.mu.unlock()
	}
	return c.count
}

fn main() {
	mut c := &Counter{
		mu:    sync.new_mutex()
		count: 0
	}
	c.add(5)
	c.add(3)
	println(c.get())
}
```
```output
8
```

ロックした区間は短く保ってください：その中のすべて - 遅い`println`も含めて - が他のgoroutineを待たせます。

多くのgoroutineが読み、少ししか書かないときは、`sync.RwMutex`が読み手を同時に走らせながら、書き手に排他的なアクセスを与えます：

```v
import sync

struct Cache {
mut:
	mu   &sync.RwMutex
	data map[string]int
}

fn (mut c Cache) set(key string, value int) {
	c.mu.lock()
	c.data[key] = value
	c.mu.unlock()
}

fn (c Cache) get(key string) int {
	c.mu.rlock()
	defer {
		c.mu.runlock()
	}
	return c.data[key]
}

fn main() {
	mut c := &Cache{
		mu:   sync.new_rwmutex()
		data: map[string]int{}
	}
	c.set('a', 1)
	c.set('b', 2)
	println(c.get('a'))
	println(c.get('b'))
}
```
```output
1
2
```

`sync.Once`は3つ目の日常的なプリミティブです：複数のgoroutineが呼んでも、関数をちょうど1回だけ実行します：
```v
import sync

fn main() {
	mut once := sync.new_once()
	once.do(fn () {
		println('runs once')
	})
	once.do(fn () {
		println('never printed')
	})
}
```
```output
runs once
```

`sync.arc`は共有所有権のプリミティブです：`Arc[T]`は複数の所有者がそのクローンを持つ間、1つのヒープ上の値を生かし続け、最後の1つがドロップされたときに解放します。カウントはアトミックに更新されるので、クローンはgoroutineの境界を越えられます：

```v ignore
import sync.arc

struct Config {
	name string
}

fn main() {
	shared := arc.new(Config{ name: 'server' })
	copy := shared.clone()
	println(copy.get().name)       // both handles see the same value
	println(shared.strong_count()) // 2
}
```

これは所有権モード（`v -ownership run main.v`）を必要とします：所有権が追跡されると、コンパイラは各ハンドルがスコープを離れるときを知り、ドロップします。`Weak[T]`（`shared.downgrade()`、そして`weak.upgrade()`）はアロケーションを生かし続けずに観察できます。第18章が所有権モード自体を扱います。

### 共有変数

Vには言語レベルの`shared`の印もあります。共有変数は`lock`（書き込み）または`rlock`（読み取り）ブロックの中だけで触れ、コンパイラがそれを強制します：

```v
fn main() {
	shared total := 0
	lock total {
		total += 1
	}
	rlock total {
		println(total)
	}
}
```
```output
1
```

ロックブロックの外で`total`にアクセスするのは、実行時の驚きではなくコンパイルエラーです。同じ印はstructのフィールドにも働きます：

```v
struct Account {
mut:
	balance shared i64
}

fn (mut a Account) deposit(n i64) {
	lock a.balance {
		a.balance += n
	}
}

fn (a Account) total() i64 {
	rlock a.balance {
		return a.balance
	}
}

fn main() {
	mut a := Account{}
	a.deposit(10)
	a.deposit(5)
	println(a.total())
}
```
```output
15
```

### アトミック操作

1つの整数やポインタには、ロックは必要以上に重いです。`sync.stdatomic`はgoroutine間で安全なアトミック操作を提供します：

```v
import sync.stdatomic

fn main() {
	mut counter := stdatomic.new_atomic(u64(0))
	counter.add(1)
	counter.add(1)
	println(counter.load())
	println(counter.compare_and_swap(2, 10))
	println(counter.load())
}
```
```output
2
true
10
```

### `select`

`select`は複数のチャネル操作を一度に待ち、最初に準備できた分岐を実行します。タイムアウトの分岐は時間で書きます：

```v
import time

fn main() {
	ch := chan int{}
	select {
		x := <-ch {
			println('got ${x}')
		}
		50 * time.millisecond {
			println('timeout')
		}
	}
}
```
```output
timeout
```

`select`は送信もでき、何も準備できていないときは`else`分岐が走ります：

```v
fn main() {
	a := chan int{cap: 1}
	b := chan string{}
	select {
		a <- 42 {
			println('sent ${<-a}')
		}
		x := <-b {
			println('got ${x}')
		}
		else {
			println('nothing ready')
		}
	}
}
```
```output
sent 42
```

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
