# インストール

Vはソースからビルドしてインストールします。Vのリポジトリにはそれを実行するビルドスクリプトが含まれており、出来上がるのは実行時に何もインストールしなくてよい単一の実行ファイルです。この章は[Vリポジトリ](https://github.com/vlang/v#installing-v-from-source)の公式手順に従っています。

## 必要なもの

- Cツールチェーン：`make`がTiny C Compilerをダウンロードしてくれるので、通常は動く`git`とシェルで十分です。UbuntuとDebianでは、先にビルドツールが必要かもしれません：

```bash
sudo apt install git build-essential make
```

- Windowsでは、`make`の代わりに`makev.bat`を実行します — CMDではそのまま、PowerShellでは`./makev.bat`。`makev.bat -msvc`はVisual Studioでビルドします。
- FreeBSD、OpenBSD、NetBSD、DragonFly、Solarisでは、GNUの`make`をインストールし、`gmake`として実行します。

## Vのインストール

推奨される方法です。Linux、macOS、Windows、BSD系、WSLのどれでも同じです：

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

数秒で終わります。完了すると、コンパイラはそのディレクトリ内の`v`実行ファイルになります。`[path to V repo]`はどこに置いてもかまいません。

最初の例を実行すれば、コンパイラが正しく動くことが証明されます：

```bash
./v run examples/hello_world.v
```

WindowsではCMDシェルで`v run examples/hello_world.v`、PowerShellでは`.\v run examples/hello_world.v`。

> **注意**
> ソースからのビルドはVのドキュメントが推奨する方法で、常に動くコンパイラが得られる方法です。ディストリビューションのパッケージは — `pkg`、`gmake`は別として — 遅れていることがあり、人が遭遇する問題はほぼすべて古いパッケージによるもので、ソースビルドの問題ではありません。

## VをPATHに通す

毎回フルパスを打つのは面倒なので、VをPATHに通しましょう。Vにはそのためのコマンドが同梱されています：`v symlink`。

Unixでは`/usr/local/bin`に`v`のシンボリックリンクを作ります：

```bash
sudo ./v symlink
```

別のディレクトリでもかまいません：`./v symlink ~/.local/bin`。

Windowsでは、管理者としてシェルを開き、Vのディレクトリに`cd`して次を実行します：

```bat
v symlink
```

そのあとシェルとエディタを再起動して、両方が新しいPATHを読み込むようにしてください。`v symlink`を再度実行する必要はありません — Vは`v up`や再起動を経てもPATH上に残ります。Vのリポジトリを移動したときだけ、もう一度実行してください。

## 成功したか確認する

```bash
v version
```

```console
V 0.5.3
```

`v version`はバージョンを表示して終了します。バージョンが表示されれば、コンパイラとCツールチェーンの両方が動いています。

より強力な確認には`v self`があります。たった今ビルドしたコンパイラで、コンパイラ自体をコンパイルします：

```bash
v self
```

## Vの更新

Vは頻繁に更新されます。`v up`は最新のソースを取得してその場で再ビルドし、同梱のTCCバイナリも更新します：

```bash
v up
```

あとでPATHを変更する必要はありません — シンボリックリンクは同じ実行ファイルを指したままです。

## うまくいかないとき

Vチームは[Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues)のディスカッションボードを運営しています。スレッドを立てる前に自分のOSで検索し、`v doctor`の出力を添えてください。コンパイラのバージョン、gitの状態、Cツールチェーンの詳細など、メンテナが必要とする情報が表示されます。

## 演習

1. ソースからVをインストールし、`v version`を実行してから`v up`を実行し、もう一度`v version`を実行してください。
2. `sudo ./v symlink`（Windowsでは`v symlink`）を実行し、シェルを再起動して、ホームディレクトリから`v`が動くことを確認してください。
3. 例の1つ、`v examples/word_counter/word_counter.v`をビルドし、付属のサンプルファイルに対して実行してください。
