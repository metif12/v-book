# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON とデータ形式](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## インポート

| 形 | インポートするもの |
|---|---|
| `import os` | モジュール全体 |
| `import net.http` | サブモジュール |
| `import os as system` | エイリアス付き |
| `import os { input }` | 特定のシンボルだけ |

定数は常にモジュールの接頭辞を付けて書きます（選択的インポートの後でも`math.pi`）。

```v
import strings

fn main() {
    mut sb := strings.new_builder(16)
    sb.write_string('hello')
    sb.write_string(', world')
    println(sb.str())
}
```
```output
hello, world
```

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.pi)
}
```
```output
4.0
3.141592653589793
```

## 言語の核心とランタイム

| モジュール | 何か |
|---|---|
| `builtin` | 常に利用可能：`println`、配列、マップ、文字列 |
| `runtime` | ランタイムの内部 |
| `arrays` | 配列アルゴリズムのヘルパー |
| `maps` | マップのヘルパー |
| `strings` | 文字列の組み立てとヘルパー |
| `strconv` | 文字列と数値の間の変換 |
| `math` | 定数と数値関数 |
| `time` | 日付、期間、フォーマット |
| `rand` | 乱数 |
| `semver` | セマンティックバージョン |
| `uuid` | UUID |
| `cmp` | 比較のヘルパー |
| `bytes` | バイトバッファのヘルパー |
| `bitfield` | ビットフィールド |
| `datatypes` | ジェネリックなコンテナ（集合、スタック、キュー） |
| `sync` | `Mutex`、`RwMutex`、`WaitGroup`、`Once`、`Pool`、`arc`（`Arc`、`Weak`、`Atomic`） |
| `pool` | オブジェクトプール |
| `arena`, `dlmalloc` | アロケータ |
| `coroutines`, `goroutines` | コルーチンのヘルパー |
| `eventbus` | パブリッシュ／サブスクライブ |
| `context` | リクエストのコンテキスト、期限、キャンセル |
| `metrics`, `trace` | 可観測性 |
| `benchmark` | 時間の計測 |

## OS、I/O、ターミナル

| モジュール | 何か |
|---|---|
| `os` | ファイル、ディレクトリ、プロセス、環境 |
| `io` | リーダ、ライタ、バッファ付きストリーム |
| `flag` | コマンドラインのフラグ |
| `log` | ロギング |
| `term` | ターミナルの色と制御 |
| `readline` | 対話的な行入力 |
| `clipboard` | システムのクリップボード |
| `path` | パスの操作 |
| `mime` | MIMEタイプ |
| `config` | 設定のヘルパー |
| `debug` | デバッグのヘルパー |
| `dl` | 動的ライブラリの読み込み |

## データ形式とテキスト

| モジュール | 何か |
|---|---|
| `json2` | JSONのエンコードとデコード |
| `toml`, `yaml` | 設定の形式 |
| `regex` | 正規表現 |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | エンコーダとデコーダ |
| `hash` | ハッシュのヘルパー |
| `archive`, `compress` | アーカイブと圧縮 |

## Web、ネットワーク、データベース

| モジュール | 何か |
|---|---|
| `net.http` | HTTPクライアントとサーバー（HTTP/2。`-d http3`でHTTP/3クライアント） |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | 関連するネットワークの部品 |
| `veb` | この本で使うWebフレームワーク |
| `fasthttp` | 低レベルのHTTPプリミティブ |
| `mcp` | Model Context Protocol（0.5.2で追加。`v mcp`がこれを介してコンパイラを提供） |
| `ratelimit` | レート制限 |
| `db`, `orm` | データベースアクセスとORM |

## 暗号

| モジュール | 何か |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | ハッシュ |
| `crypto.aes`, `crypto.chacha20`... | 暗号 |
| `crypto.rand` | 暗号学的な乱数 |
| `crypto.x509` | 証明書 |

## プラットフォームとグラフィックス

| モジュール | 何か |
|---|---|
| `js` | JSバックエンドのためのJavaScript APIのラッパー |
| `wasm` | WebAssemblyのヘルパー |
| `ios`, `macos` | Objective-CなしのAppleプラットフォームAPI（0.5.2で追加） |
| `gg` | 2Dグラフィックス |
| `sokol`, `fontstash`, `stbi` | ウィンドウ、フォント、画像 |
| `ncurses` | ターミナルUI |
| `simd` | 固定長のSIMDベクトル型 |

## `x` - それ以外すべて

`vlib/x/`はコミュニティと実験的なモジュールで、Vに同梱されています。同じようにインポートし（`import x.foo`）、標準のモジュールより自由に変わりうるものです。

## モジュールを見つける

1. この地図をタスクから出発点にする：ファイル → `os`、JSON → `json2`、HTTP → `net.http`。
2. ソースとその`*_test.v`の例のために`vlib/<module>/`を見る。
3. 完全なAPIは`https://modules.vlang.io/`を確認する。

## 演習

1. `strings`の例をビルダの代わりに`+`で書き直し、どちらが繰り返しのコピーを避けるか説明してください。
2. `math`を選択的にインポートし、`sqrt(2)`を表示してください。

