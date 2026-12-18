# VPM

VPMはVのパッケージレジストリで、それと対話するツールはコンパイラに同梱されています。別にインストールするものはありません：`v install`、`v search`、`v update`などはすべて`v`のサブコマンドです。パッケージはただのモジュールなので、使う様子は標準ライブラリのモジュールをインポートするのとまったく同じです。

## 基本

### インストール

```bash
v install PACKAGE
```

パッケージはVMODULES - グローバルのモジュールフォルダ - にダウンロードされます。正確な場所は`v env`で確認できます。Windowsではユーザープロファイルの下（`...\.vmodules`）で、`VMODULES`環境変数がそれを上書きします。

インストールしたら、モジュールを名前でインポートします：

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

ソースにパスは現れません。Vはモジュールの検索パス - まずプロジェクトのフォルダ、次に`vlib`、そしてVMODULES - を通して名前を解決します。

### 検索

```bash
v search json
```

`v search`はレジストリに問い合わせ、一致するパッケージを表示します。カタログは絶えず変わるので、覚えている名前を信じるのではなく、インストールする前に検索してください。

### インストール済みのものを管理する

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update`と`v remove`は、プロジェクトの中で実行したときはプロジェクトの`v.mod.lock`も書き換えるので、ロックファイルはインストールされているものと整合し続けます。

### v.modの依存関係

プロジェクトは必要なものを`v.mod`に記録します：

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

そこにパッケージが列挙されていれば、引数なしの`v install`がすべてをインストールします：

```bash
v install
```

依存関係の文字列はバージョンでも範囲でもよく、マニフェストは何をインストールするか以上のことを言えます：

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPMはすべての要件を満たすタグ付きリリースを選び、それらが衝突するときは古いリリースへバックトラックします。ルートのマニフェストの`dependency_overrides`は、グラフ全体で1つのパッケージのバージョンを強制できます。

解決されたコミットは`v.mod`の隣の`v.mod.lock`に記録されます。プロジェクトのすべてのチェックアウトが同じ依存関係のバージョンでビルドされるようにしたいときは、ロックファイルをコミットしてください。

## さらに深く

### ローカルインストール

`v install --local`はVMODULESではなく、プロジェクト自身のモジュールフォルダ - `v.mod`のあるフォルダ - にパッケージを入れます：

```bash
v install --local PACKAGE
```

これでプロジェクトが自己完結し、依存関係がチェックアウトの一部になります。`--locked`は`v.mod.lock`と違う解決を拒否し、CIがたいてい欲しがるのはこれです。

範囲を持つプロジェクトではより正確な更新ができます：`v update -p PACKAGE --precise REF`はすべての制約を確認しながら1つの正確なrefを選び、`v update --latest`は直接の要件を、最新の解決可能な安定リリースのためのキャレット範囲へ広げます。`v install --frozen`はロックファイルを書き換えずに使います。バージョンが*なぜ*選ばれたかを見るには、`v why PACKAGE`が各親の制約を表示し、`v mod graph`が依存関係の辺をバージョン付きで表示します。

### 開発中のモジュールをリンクする

編集中のモジュールはインストールされません - リンクされます。`v link`はカレントプロジェクトをVMODULESへシンボリックリンクし、その`v.mod`の`name`フィールドを使います：

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

ライブラリと利用側を同時に開発するときのワークフローです：ライブラリを編集し、利用側を実行し、変更をすぐ見る。

### このモジュールはなぜここにある？

2つのコマンドが、異なる情報源から似た問いに答えます：

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why`は実際の`import`文を読むので、ビルドを説明します。`v why`は`v.mod`のマニフェストを読み、ネットワークには決して触れず、宣言された依存関係を説明します - もう何もインポートしていないものも含めて。

### バージョン範囲と他の取得元

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

範囲はすべての要件を満たすタグを選び、必要ならリリースをまたいでバックトラックします。解決が失敗すると、インストール済みのものを変える前に要件の連鎖を表示します。

### ツールの実行

パッケージはライブラリではなくプログラムでもかまいません：

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME`はインポートと同じように名前を解決するので、同じ検索ルールが適用されます。モジュールの検索パスにあるコードをビルドして実行します - パッケージをインストールするときにすでに置いているのと同じ信頼です。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| インストールしていないモジュールをインポート | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| VMODULESのファイルを直接編集 | 次の更新で変更が消え、バージョン管理にも入っていない | フォルダで開発して`v link`する |
| `v.mod`への依存関係の記載忘れ | 別のマシンでビルドを再現できない | `dependencies`に加えて`v.mod.lock`をコミットする |
| `v why`がインポートを読むと思う | `v.mod`のマニフェストしか読まない | `v mod why`を使う |
| プロジェクト内で`v update`を実行しロックの差分を無視 | `v.mod.lock`が更新で変わる | ロックの変更を見直してコミットする |
| パッケージ名が空いていると思う | レジストリは変わる。名前が取られているかもしれない | 先に`v search`する |

## リファレンス

| コマンド | 目的 |
|---|---|
| `v install PACKAGE` | 1つのパッケージをVMODULESへインストール |
| `v install` | `v.mod`のすべてをインストール |
| `v install --local PACKAGE` | プロジェクトのフォルダへインストール |
| `v search TERM` | VPMを検索 |
| `v list` | インストール済みパッケージの一覧 |
| `v outdated` | 更新のあるパッケージの一覧 |
| `v show PACKAGE` | パッケージの詳細を表示 |
| `v update [PACKAGE]` | 1つまたはすべてを更新 |
| `v upgrade` | 古いモジュールをすべてアップグレード |
| `v remove [PACKAGE]` | 1つまたはすべてを削除 |
| `v link` / `v unlink` | カレントプロジェクトをVMODULESへ追加／削除 |
| `v mod why MODULE` | モジュールのインポート連鎖を表示 |
| `v why` | `v.mod`の依存関係グラフを表示 |
| `v tool [NAME]` | ツールモジュールを列挙または実行 |
| `v env` | VMODULES、VROOTなどのパスを表示 |

## 演習

1. 興味のあるトピックについて`v search`を実行し、パッケージをインストールして、使い捨ての
   プロジェクトでインポートしてください。
2. `v.mod`に依存関係を加え、引数なしの`v install`を実行して`v.mod.lock`が現れることを
   確認してください。
3. 小さなモジュールを作り、`v link`でVMODULESへリンクし、2つ目のプロジェクトから使い、
   それから`v unlink`してインポートが失敗するのを観察してください。

## 次へ

[第8章：コレクション](ch08-collections.md)
