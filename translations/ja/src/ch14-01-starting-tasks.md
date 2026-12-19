# Starting Tasks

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

## `spawn`で1つのタスクを合流させる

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

## `sync.WaitGroup`でグループを待つ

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
