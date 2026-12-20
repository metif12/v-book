# Working with Coding Agents

## 与编程代理对话：v mcp

V 附带一个 Model Context Protocol（MCP）服务器，把编译器本身暴露为
工具。MCP 是编程代理和编辑器使用的协议；这个服务器就是代理向 V
提问、而不是靠猜的方式。

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

这些工具回答只有编译器能回答的问题：这是什么项目
（`v_project_info`）、文件声明了什么（`v_symbols`）、某个位置是什么
（`v_symbol_at`）、符号在哪里被使用（`v_references`）、某个标准库签名是什么
（`v_stdlib_doc`）、代码是否通过类型检查（`v_check`）、测试是否通过
（`v_test_run`）、某个 veb 应用的路由（`v_veb_routes`），以及
格式化、重命名和受保护编辑工具（`v_format`、`v_rename_symbol`、`v_edit_replace`）。
解析器和格式化器在进程内运行，所以它们对尚不能编译的代码也能给出
正确回答；`v_check` 运行编译器，所以它的回答就是构建会给出的回答。

把服务器注册到客户端，而不是手工编辑它的 JSON：

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

它认识的客户端：

| 客户端 | 用户文件 | 项目文件 | 键 |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed 的 `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

`v mcp install` 写出的 opencode 条目是这样的：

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

其他客户端接受一个 `command` 字符串加一个 `args` 数组，而不是单个
`command` 数组。条目按完整路径写明运行安装器的那个编译器，
所以当 `PATH` 变化时它仍然有效。安装器以文本方式编辑文件：
条目周围的注释会保留，其他设置不受影响，无效的 JSON 会被报告
而不是被重写。它不写入任何令牌或凭据——没有什么需要认证。

服务器连接后一个有用的循环：

1. `v_project_info` 一次，了解模块、编译器和根目录。
2. 读取文件前先 `v_symbols`；它携带文档注释。
3. 每次改动后 `v_check`；它返回文件、行和列。
4. 行为用 `v_test_run` 验证——`v_check` 抓不到错误的结果。

服务器还发布资源：每份已安装的帮助文本都可以通过
`v://help/<topic>` 读取，随附的技能可以通过
`skill://<name>/<path>` 读取。

## 代理技能：v skills

编译器还携带代理技能——代理在任务匹配时加载的简短指令集。
一个技能是一个带有 `SKILL.md` 入口点的目录，也就是编程代理已经
熟悉的布局。

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

项目技能位于 `.agents/skills/<name>/`，全局技能位于
`~/.agents/skills/<name>/`。只安装工作需要的东西：代理可以在上下文中
携带名称和描述，并按需加载完整技能。
安装会把写入的内容记录在技能目录旁的 `origin.json` 中，
`update` 正是靠它区分未变化的旧副本（`stale`）和本地编辑过的副本
（`edited or unrecorded`）。`--force` 覆盖本地修改，`--dry-run` 预览，
`v up -skills` 在更新 V 的同时刷新全局技能。

## 便于代理使用的编译器输出

代理读取编译器输出时想要的是结构，而不是源码片段。三个
标志控制这一点：

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` 把每个错误、警告和提示作为每行一个 JSON 对象打印到
stderr，包含 `file`、`line`、`col`、`end_line`、`end_col`、`severity` 和
`message`。行和列从 1 开始，列按字节计数。

`-agent-errors` 隐含 `-json-errors`，并额外加入 `error_code`（一个稳定的
代码，如 `E_CHECK_UNDEFINED_VAR`）、`context_snippet`（出错的源码行）、
`explanation`、`suggested_fix`、`doc_url` 和 `location`。这些代码记录在
V 仓库根目录的 `SKILL.md` 中。`-ai-diagnostics` 和
`-agent-diagnostics` 被接受为别名。`v mcp` 会自动为
`v_check` 和 `v_test_run` 请求这种形式，所以使用 MCP 服务器的代理
无需传入该标志就能得到它。

对于一个包含 `x := y + 1`（其中 `y` 未定义）的文件，`-agent-errors`
会打印如下内容（这里做了美化；编译器在一行内打印它）：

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

`-color` 和 `-nocolor` 强制打开或关闭 ANSI 着色；日志文件或管道
需要 `-nocolor`。`-W` 把警告变成错误，这正是 CI 任务想要的。
诊断信息输出到 stderr，所以 stdout 保持干净，留给程序自己的输出。

## Next

[第 18 章：交叉编译与部署](ch18-cross-compilation-and-deployment.md)
