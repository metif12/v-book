# 付録A：キーワード

この48語はVコンパイラによって予約されています - 変数、関数、型の名前には使えません。それ以外のすべて、`string`や`map`のような語も含めて、普通の識別子か組み込み型の名前です。

| キーワード | 意味 |
|---|---|
| `as` | インポートのエイリアス：`import os as system` |
| `asm` | インラインアセンブリ |
| `assert` | 実行時に条件をチェックする |
| `atomic` | 並行アクセスのためのアトミック変数を宣言する |
| `break` | ループか`match`を抜ける |
| `const` | コンパイル時の定数 |
| `continue` | 次のループ反復へ飛ぶ |
| `defer` | 関数が戻るときに実行する |
| `dump` | 式をその値とともに表示する（デバッグ） |
| `else` | 代替の分岐 |
| `enum` | 列挙の宣言 |
| `false` | 真偽値の偽 |
| `fn` | 関数またはメソッドの宣言 |
| `for` | ループ |
| `global` | `__global`フィールドセクション／グローバルアクセス |
| `go` | 新しいgoroutineで関数を開始する |
| `goto` | ラベルへジャンプする |
| `if` | 条件分岐 |
| `import` | モジュールをファイルへ持ち込む |
| `in` | メンバーシップのテスト |
| `interface` | インターフェースの宣言 |
| `is` | 型テスト：`x is Type` |
| `isreftype` | コンパイル時の`$isreftype(...)`チェック |
| `likely` | 分岐ヒント：たいてい真 |
| `lock` | `shared`オブジェクトを書き込み用にロックする |
| `match` | パターンマッチング |
| `module` | モジュールの宣言 |
| `mut` | 変更を許す |
| `nil` | nullポインタ |
| `none` | optionの不在値 |
| `offsetof` | コンパイル時の`__offsetof(Struct, field)` |
| `or` | optionかresultの失敗を扱う |
| `pub` | モジュールからエクスポートする |
| `return` | 関数を抜ける、任意で値を伴う |
| `rlock` | `shared`オブジェクトを読み取り用にロックする |
| `select` | 複数のチャネル操作を待つ |
| `shared` | goroutine間で共有されるデータ |
| `sizeof` | 型のサイズ（バイト） |
| `spawn` | 並行の仕事を開始する（古い形。現在は`go`） |
| `static` | 静的変数 - 翻訳されたコードか`unsafe`コードでのみ |
| `struct` | structの宣言 |
| `true` | 真偽値の真 |
| `type` | 型の宣言またはエイリアス |
| `typeof` | `typeof(x)` - コンパイル時の値の型 |
| `union` | unionの宣言 |
| `unlikely` | 分岐ヒント：まれに真 |
| `unsafe` | 安全性のチェックを外す |
| `volatile` | ハードウェアや他のコードが変えうるメモリ |

## 知っておく価値のあるグループ

- **可変性と可視性：** `mut`、`pub`、`const`。
- **制御フロー：** `if`、`else`、`for`、`match`、`break`、`continue`、`return`、`goto`、`defer`。
- **並行性：** `go`、`spawn`、`shared`、`atomic`、`lock`、`rlock`、`select`。
- **型：** `struct`、`enum`、`union`、`interface`、`type`、`fn`、`module`、`import`、`pub`。
- **低レベルの抜け道：** `unsafe`、`asm`、`volatile`、`static`、`global`。
- **コンパイル時：** `sizeof`、`typeof`、`offsetof`、`isreftype`、`likely`、`unlikely`。

## キーワードではないもの：`$`の形

コンパイル時の構文は`$`で始まり、予約語ではありません：`$if`、`$else`、`$for`、`$d`、`$embed_file`、`$env`、`$tmpl`、`$isreftype`、`$offsetof`。それらは[第12章：高度な機能](ch12-advanced-features.md)でドキュメント化されています。

## 次へ

[付録B：演算子](appendix-b-operators.md)
