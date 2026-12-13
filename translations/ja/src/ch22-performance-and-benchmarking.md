# パフォーマンスとベンチマーク

測ったものを最適化し、測定が止めてよいと言ったら止める。この章はVのプログラムをどう測るか、数値がたいてい何を指すか、そしてほとんど常にやる価値のある変更は何かを見せます。

2つのルールが全体を通ります。第一に、速くなったプログラムも同じ答えを計算しなければならない - ここにあるすべてのベンチマークはアサーションを保ちます。第二に、1回の実行の数値はノイズです：時間はマシン、ビルド、そして天候で変わるので、この本は特定の高速化を約束せず、あなた自身のものを見つける方法だけを約束します。

## 基本

### マイクロベンチマーク

ストップウォッチ、ループ、そしてタイマーのノイズが消えるだけの反復：

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()`が時計を始め、`sw.elapsed()`は`nanoseconds()`、`microseconds()`、`milliseconds()`のアクセサを持つ`time.Duration`を返します。このブロックが`v no_run`なのは出力が時間のデータだからです - 自分で何度か実行してください。

何度か実行し、平均ではなく最良の数値を取ってください：ノイズは時間を足すことしかないので、最小値が真実に最も近いのです。

### ビルドはコードより大事

単一の最大の利益はふつうリリースビルドです：

```bash
v -prod -o bench bench.v
```

2つ目はより小さなつまみ、`-gc`で選ぶガベージコレクタです。デフォルトは標準モードのBoehmで、`v help build-c`が変種を列挙します：

| モード | ヘルプの言うこと |
|---|---|
| （デフォルト）`-gc boehm` | デフォルトのガベージコレクタ |
| `-gc boehm_full` / `boehm_full_opt` | 完全回収、任意で最適化 |
| `-gc boehm_incr` / `boehm_incr_opt` | インクリメンタル／世代別、任意で最適化 |
| `-gc boehm_leak` | デバッグ用のリーク検出モード |
| `-gc none` | ガベージコレクタなし |

コードに一行も触れる前に、その順序で得られる数値を比較してください：

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

### アサーションを保つ

間違った答えを速く計算するベンチマークは無価値です。2つの実装を比較するすべての例は`assert`で終わります：

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```

## さらに深く

### 時間はたいていどこへ行くか

Vのプログラムの遅い経路のほとんどは4つで説明できます：

1. **ループの中の割り当て。** すべての`s += 'x'`、ループ内のすべての配列リテラル、コンパイラが指摘する文字列補間は割り当てます。
2. **うっかり渡されたコピー。** `&`なしで渡された大きなstructは呼び出しごとにコピーされます。
3. **線形だがルックアップにできる検索。** マップのキーはハッシュ検索、スライスの走査は`O(n)`です。
4. **使うたびに作り直されるコレクション。** 同じスライスを2回ソートする、同じファイルを再パースする。

### 文字列：`+=`と`strings.Builder`

`slow += part`は反復ごとに新しいバッファを割り当てて古い中身をコピーすることがあります。`strings.Builder`は代わりに単一のバッファを成長させます：

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)`は初期容量を取り、`write_string`は追加し、`str()`は完成した文字列を返します。同じ形が配列にも当てはまります。

### スライスと容量

配列は容量が尽きると再割り当てしてコピーすることで成長します。前もって予約すれば、多くの小さな再割り当てが1つになります：

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len`は保存されている要素数、`cap`はバッファが成長する前に収まる数です。`[]T{cap: n}`は`len`を変えずに予約します。最終的なサイズが分かっているときに使ってください - 10 000件のレコードのリストを作るなら10 000を予約するべきです。

### コピーの代わりに参照

数十バイトのstructはコピーが安価ですが、配列、マップ、長い文字列を持つstructはそうではありません。参照を渡せば、不変性を諦めずに呼び出しを安く保てます：

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report`は読み取り専用です：呼ばれた関数は呼び出し側の値を変えられないので、コピーは可変性のリスクなしに消えます。`mut`レシーバはその反対側の半分です - こちらも参照で渡され、だから`add`は呼び出しごとにスライスをコピーしないのです。

### まずアルゴリズム

コレクションが大きいときはマップのルックアップが線形の走査に取って代わります：

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

マップの版は一度マップを作る代償を払い、その後は定数時間で答えます。線形の版は問い合わせごとに払います。1回の検索なら走査が勝ち、多くの検索ならマップが勝ちます - まさに、直感ではなく測定が決めるべき種類の判断です。

### コンパイラに助けてもらう

`-warn-about-allocs`はソースに現れない割り当てを警告します：配列の初期化、文字列補間、文字列の連結、インターフェースへのキャスト、アドレスが逃げるためにヒープへ移されるローカル：

```bash
v -warn-about-allocs main.v
```

リリースの前に一度リストを読んでください。各警告は行と種類（`allocation (array initialization)`、`allocation (string interpolation)`）を名指し、多くは無害です。狙いはループの中にあるものを見ることです。

`-profile file.txt`はプログラムの実行後に関数ごとのプロファイルを書きます。各行には呼び出し回数、合計時間、呼び出しあたりの平均、関数名があり、名前順に並びます：

```bash
v -profile profile.txt main.v
```

平均ではなく合計時間で読んでください：全体で最も時間を消費した関数が手を入れる価値のあるものです。プロファイラはスレッドセーフではないので、並行プログラムのプロファイルは疑ってかかってください。`-profile -`は標準出力へ書き、`-profile-fns a,b`はレポートを選んだ関数とそれらが呼ぶものに限定します。

### 助けになる属性 - 慎重に

2つの属性を知っておく価値があります：

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]`は小さな関数をインラインするようコンパイラに頼みます。`@[direct_array_access]`はその関数の中の境界チェックを切り、だから範囲内に確実に収まるコードだけを含めるべきなのです。コンパイラの`-no-bounds-checking`フラグは同じことを全体に対して行い、ヘルプは境界チェックの性能への影響はたいてい3%未満だと述べています - つまりこれはプロファイリングの後の最後の手段で、最初の一手ではありません。

### 正直にベンチマークする

- ウォームアップしてから測る：最初の反復はキャッシュと遅延初期化の分を払います。
- 入力を固定する：実行の間でデータを変えるベンチマークはデータを測っています。
- 準備ではなく仕事を計る：入力を組み立てた後にストップウォッチを始める。
- 同じビルドモードと同じマシンを比較する。
- アサーションを計測するプログラムの中に保つ。
- 変更がノイズの外に現れないなら、それは起きていない。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| デバッグビルドを計る | 数値が間違ったバイナリを説明する | `-prod`のビルドを比較する |
| 1回の実行、1つの数値 | ノイズが「勝者」を決める | 何度か実行し、最良を取る |
| 計測範囲に準備を含める | パースが計測対象のコードを圧倒する | 準備の後にストップウォッチを始める |
| アサーションのないベンチマーク | 速いが間違った答え | 結果を`assert`する |
| `arr.len`を容量として使う | 予期しない再割り当て | `[]T{cap: n}`で予約する |
| プロファイリングの前に最適化 | 使われないコードに時間を費やす | `-profile`してから上位に手を入れる |
| TinyCCで`-prod` | `tcc is not allowed with -prod` | gccかclangを使う |
| 安全でないコードへの`@[direct_array_access]` | 範囲外アクセスが捕まらなくなる | インデックスを自分で検証する |

## リファレンス

| 項目 | 意味 |
|---|---|
| `time.new_stopwatch()` | タイマーを開始 |
| `sw.elapsed()` | `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Durationのアクセサ |
| `strings.new_builder(cap)` | 成長可能な文字列バッファ |
| `b.write_string(s)` / `b.str()` | 追加／完成 |
| `[]T{cap: n}` | 容量を予約した配列 |
| `-prod` | リリースビルド |
| `-gc none` | ガベージコレクタなし |
| `-profile file.txt` | 関数ごとのプロファイル |
| `-profile-fns a,b` | プロファイリングを関数に限定 |
| `-warn-about-allocs` | コードが割り当てる場所を警告 |
| `-no-bounds-checking` | 境界チェックを全体で無効化 |
| `@[inline]` | インラインを提案 |
| `@[direct_array_access]` | その関数では境界チェックなし |

## 演習

1. スライスの線形探索をベンチマークし、次に同じ仕事をマップで行って比較してください - 入力サイズがいくつでマップが勝ちますか？
2. `s += part`のループを`strings.Builder`で書き直し、`assert`で結果が同一であることを確認してください。
3. 自分のプログラムに`v -profile out.txt`を実行し、合計時間の最も大きい3つの関数を名指してください。
