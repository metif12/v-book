# Working with Coding Agents

## コーディングエージェントと話す：v mcp

Vはコンパイラ自身をツールとして公開するModel Context Protocol（MCP）のサーバーを同梱しています。MCPはコーディングエージェントやエディタが話すプロトコルで、エージェントが推測する代わりにVへ問い合わせる手段がこのサーバーです。

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

ツールはコンパイラにしか答えられない問いに答えます：これは何のプロジェクトか（`v_project_info`）、ファイルが何を宣言するか（`v_symbols`）、ある位置に何があるか（`v_symbol_at`）、シンボルがどこで使われるか（`v_references`）、標準ライブラリのシグネチャ（`v_stdlib_doc`）、コードが型チェックを通るか（`v_check`）、テストが通るか（`v_test_run`）、vebアプリのルート（`v_veb_routes`）、さらにフォーマッタ、リネーム、ガード付き編集のツール（`v_format`、`v_rename_symbol`、`v_edit_replace`）。パーサとフォーマッタはプロセス内で動くので、まだコンパイルできないコードについても正しく答えます。`v_check`はコンパイラを実行するので、その答えはビルドが出すものと同じです。

クライアントのJSONを手で編集する代わりに、サーバーをクライアントへ登録します：

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

対応しているクライアント：

| クライアント | ユーザーファイル | プロジェクトファイル | キー |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zedの`settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

opencodeのエントリは、`v mcp install`が書く形では次のようになります：

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

他のクライアントは1つの`command`配列ではなく、`command`文字列と`args`配列を取ります。エントリはインストーラを実行したコンパイラをフルパスで名指すので、`PATH`が変わっても動き続けます。インストーラはファイルをテキストとして編集します：エントリの周りのコメントは残り、他の設定は触られず、不正なJSONは書き換えられるのではなく報告されます。トークンや資格情報は一切書きません - 認証するものは何もありません。

サーバーが接続された後の便利なループ：

1. 最初に`v_project_info`を1回、モジュールとコンパイラとルートを知るために。
2. ファイルを読む前に`v_symbols`。docコメントも運びます。
3. 変更のたびに`v_check`。ファイル、行、列を返します。
4. 振る舞いには`v_test_run` - `v_check`は間違った結果を捕まえられません。

サーバーはリソースも公開します：インストール済みのすべてのヘルプテキストは`v://help/<topic>`として読め、同梱のスキルは`skill://<name>/<path>`として読めます。

## エージェントスキル：v skills

コンパイラはエージェント向けのスキル - タスクがそれに一致したときにエージェントが読み込む短い指示セット - も運びます。スキルは`SKILL.md`を入口とするディレクトリで、コーディングエージェントがすでに読むレイアウトです。

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

プロジェクトのスキルは`.agents/skills/<name>/`に、グローバルのものは`~/.agents/skills/<name>/`に置かれます。仕事に必要なものだけをインストールしてください：エージェントは名前と説明をコンテキストに持ち、必要に応じてスキル全体を読み込めます。インストールは書いた内容をスキルのディレクトリの隣の`origin.json`に記録し、`update`が変わっていない古いコピー（`stale`）とローカルで編集されたもの（`edited or unrecorded`）を見分けられるのはこのためです。`--force`はローカルの編集を上書きし、`--dry-run`はプレビューし、`v up -skills`はVを更新するついでにグローバルのスキルを更新します。

## エージェントに優しいコンパイラ出力

コンパイラの出力を読むエージェントが欲しがるのは、ソースの抜粋ではなく構造です。それを制御する3つのフラグ：

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors`は各エラー、警告、通知を1行に1つのJSONオブジェクトとしてstderrへ出力し、`file`、`line`、`col`、`end_line`、`end_col`、`severity`、`message`を含みます。行と列は1から始まり、列はバイトを数えます。

`-agent-errors`は`-json-errors`を含意し、`error_code`（`E_CHECK_UNDEFINED_VAR`のような安定したコード）、`context_snippet`（問題のソース行）、`explanation`、`suggested_fix`、`doc_url`、`location`を加えます。コードはVリポジトリのルートの`SKILL.md`に文書化されています。`-ai-diagnostics`と`-agent-diagnostics`はエイリアスとして受け付けられます。`v mcp`は`v_check`と`v_test_run`のためにこの形式を自動的に要求するので、MCPサーバーを使うエージェントはフラグを渡さずに得られます。

`y`が未定義の`x := y + 1`を含むファイルに対して、`-agent-errors`はこれを出力します（ここでは整形してあります。コンパイラは1行で出力します）：

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color`と`-nocolor`はANSIの色付けを強制的にオンまたはオフにします。ログファイルやパイプには`-nocolor`が欲しいところです。`-W`は警告をエラーに変え、CIのジョブが欲しがるのはこれです。診断はstderrへ行くので、stdoutはプログラム自身の出力のためにきれいに保たれます。

## Next

[第18章：クロスコンパイルとデプロイ](ch18-cross-compilation-and-deployment.md)
