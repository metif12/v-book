# Working with Coding Agents

## 코딩 에이전트와 대화하기: v mcp

V는 컴파일러 자체를 도구로 노출하는 Model Context Protocol (MCP) 서버를 함께 배포합니다. MCP는 코딩 에이전트와 에디터가 사용하는 프로토콜이며, 에이전트가 추측하는 대신 V에 질문하는 통로가 바로 이 서버입니다.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

이 도구들은 컴파일러만이 답할 수 있는 질문에 답합니다: 이것이 어떤 프로젝트인지(`v_project_info`), 파일이 무엇을 선언하는지(`v_symbols`), 특정 위치에 무엇이 있는지(`v_symbol_at`), 심볼이 어디서 쓰이는지(`v_references`), 표준 라이브러리 시그니처(`v_stdlib_doc`), 코드가 타입 검사를 통과하는지(`v_check`), 테스트가 통과하는지(`v_test_run`), veb 앱의 라우트(`v_veb_routes`), 그리고 포매터, 이름 바꾸기, 가드된 편집 도구(`v_format`, `v_rename_symbol`, `v_edit_replace`)입니다. 파서와 포매터는 프로세스 안에서 실행되므로 아직 컴파일되지 않는 코드에 대해서도 올바르게 답합니다; `v_check`는 컴파일러를 실행하므로 그 답은 빌드가 줄 답과 같습니다.

클라이언트의 JSON을 직접 편집하는 대신 서버를 등록하세요:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

아는 클라이언트:

| 클라이언트 | 사용자 파일 | 프로젝트 파일 | 키 |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed의 `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

opencode 항목은 `v mcp install`이 쓰는 그대로라면 이렇게 생겼습니다:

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

다른 클라이언트들은 하나의 `command` 배열 대신 `command` 문자열과 `args` 배열을 받습니다. 항목은 설치 프로그램을 실행한 컴파일러를 전체 경로로 지목하므로, `PATH`가 바뀌어도 계속 동작합니다. 설치 프로그램은 파일을 텍스트로 편집합니다: 항목 주변의 주석은 살아남고, 다른 설정은 건드리지 않으며, 잘못된 JSON은 다시 쓰지 않고 보고합니다. 토큰이나 자격 증명은 쓰지 않습니다 - 인증할 것이 없습니다.

서버가 연결된 뒤의 유용한 루프:

1. `v_project_info`를 한 번, 모듈과 컴파일러와 루트를 알기 위해.
2. 파일을 읽기 전에 `v_symbols`; 문서 주석을 담고 있습니다.
3. 각 변경 후 `v_check`; 파일, 줄, 열을 반환합니다.
4. 동작은 `v_test_run` - `v_check`는 잘못된 결과를 잡지 못합니다.

서버는 리소스도 게시합니다: 설치된 모든 도움말 텍스트는 `v://help/<topic>`으로 읽을 수 있고, 함께 배포되는 스킬은 `skill://<name>/<path>`로 읽을 수 있습니다.

## 에이전트 스킬: v skills

컴파일러에는 에이전트 스킬 - 작업이 맞으면 에이전트가 불러오는 짧은 지침 집합 - 도 들어 있습니다. 스킬은 `SKILL.md` 진입점을 가진 디렉터리이며, 코딩 에이전트가 이미 읽는 배치입니다.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

프로젝트 스킬은 `.agents/skills/<name>/`에, 전역 스킬은 `~/.agents/skills/<name>/`에 삽니다. 필요한 것만 설치하세요: 에이전트는 이름과 설명을 컨텍스트에 담고 필요할 때 전체 스킬을 불러올 수 있습니다. 설치는 자신이 쓴 것을 스킬 디렉터리 옆의 `origin.json`에 기록하며, `update`가 그것으로 바뀌지 않은 옛 복사본(`stale`)과 로컬에서 편집된 것(`edited or unrecorded`)을 구별합니다. `--force`는 로컬 편집을 덮어쓰고, `--dry-run`은 미리 보여 주며, `v up -skills`는 V를 업데이트하면서 전역 스킬을 새로 고칩니다.

## 에이전트 친화적인 컴파일러 출력

컴파일러 출력을 읽는 에이전트는 소스 발췌가 아니라 구조를 원합니다. 세 가지 플래그가 그것을 제어합니다:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors`는 각 에러, 경고, 안내를 stderr에 한 줄에 하나의 JSON 객체로 출력하며, `file`, `line`, `col`, `end_line`, `end_col`, `severity`, `message`를 담습니다. 줄과 열은 1에서 시작하고 열은 바이트를 셉니다.

`-agent-errors`는 `-json-errors`를 함축하고 `error_code`(`E_CHECK_UNDEFINED_VAR` 같은 안정적인 코드), `context_snippet`(문제의 소스 줄), `explanation`, `suggested_fix`, `doc_url`, `location`을 더합니다. 코드는 V 저장소 루트의 `SKILL.md`에 문서화되어 있습니다. `-ai-diagnostics`와 `-agent-diagnostics`도 별칭으로 받아들여집니다. `v mcp`는 `v_check`와 `v_test_run`에 이 형식을 자동으로 요청하므로, MCP 서버를 쓰는 에이전트는 플래그를 넘기지 않고도 그것을 얻습니다.

`y`가 정의되지 않은 상태에서 `x := y + 1`을 담은 파일이라면, `-agent-errors`는 이것을 출력합니다(여기서는 예쁘게 들여 썼지만; 컴파일러는 한 줄로 출력합니다):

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

`-color`와 `-nocolor`는 ANSI 색상 처리를 켜거나 끕니다; 로그 파일이나 파이프에는 `-nocolor`가 맞습니다. `-W`는 경고를 에러로 바꾸며, CI 작업이 원하는 것이 그것입니다. 진단은 stderr로 가므로, stdout은 프로그램 자체 출력을 위해 깨끗하게 남습니다.

## Next

[Chapter 18: 크로스 컴파일과 배포](ch18-cross-compilation-and-deployment.md)
