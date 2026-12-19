# The Build and the Assertion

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

## アサーションを保つ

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
