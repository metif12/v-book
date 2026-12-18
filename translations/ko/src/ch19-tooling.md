# Chapter 19: 도구

`v` 명령은 컴파일러만이 아니라 툴체인입니다. 이 장은 실제로 손이 가는 명령들, 각각이 하는 일, 그리고 무엇을 출력하는지를 다룹니다.

## 기초

### v fmt

V 소스를 포맷합니다. `v fmt`는 포맷된 소스를 표준 출력에 쓰므로, 파일을 바꾸는 것은 `-w`입니다:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify`와 `-c` 모두 검사하며, `-c`가 더 빠르고 `-verify`가 더 정확합니다. 저장할 때 원하는 것은 `-w`입니다. 코드 블록을 쓴 그대로 두려면 `// vfmt off`와 `// vfmt on`으로 감싸세요.

기본적으로 `v fmt`는 제거된 `json` 모듈을 `json2`로 마이그레이션하기도 합니다; 임포트를 그대로 두려면 `-no-migrate-json2`를 넘기세요.

### v vet

의심스러운 코드 구성을 보고합니다. 컴파일이 아니라 정확성과 모양에 관한 것이므로, `v test` 전에 실행하세요:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

공백 들여쓰기 같은 스타일 실수도 표시하므로, 아직 `v fmt`를 거치지 않은 파일에 대한 값싼 두 번째 눈이 됩니다.

### v test

디렉터리나 파일의 `_test.v` 파일들을 실행합니다:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` 함수들은 자동으로 호출되고, 그 안의 `assert`는 실패를 위치와 함께 기록합니다.

#### 특정 테스트 실행

`-run-only`는 글롭 패턴을 받고, 맞는 `test_` 함수만 실행합니다. 맞는 함수가 없는 파일은 건너뜁니다:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

글롭은 `*`와 `?`를 지원합니다 - 정규식이 아닙니다. 패턴의 오타는 아무것도 맞지 않고, V는 여전히 성공을 보고하므로, 총계를 확인하세요.

#### 더 많은 테스트 옵션

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

문서 주석에서 모듈의 문서를 생성합니다. 모듈은 가리키는 것이 아니라 이름으로 지정합니다:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs`는 모든 표준 라이브러리 모듈의 문서를 한 번에 렌더링합니다. `-all`은 비공개 선언도 포함하고, `-os cross`는 모든 플랫폼의 심볼을 문서화하며, `-check-examples`는 문서 주석의 예제를 실행하지 않고 컴파일합니다.

## 더 깊이 들어가기

### 컴파일러를 통해 코드 읽기

세 명령이 모든 파일을 읽지 않고도 코드베이스에 대한 질문에 답합니다:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p` 없는 `v ast`는 출력 대신 `site/main.json`을 씁니다. `v where`는 종류(`fn`, `struct`, `method`, `enum`, `const`, ...)와 이름을 받고, `-mod main`이 프로젝트로 제한하지 않는 한 vlib도 검색합니다. `v mod why`는 프로젝트에서 질문한 모듈까지 한 줄에 하나의 모듈을 출력합니다; 아무것도 임포트하지 않는 모듈이면 그렇다고 말해 주며, 그 경우가 조치할 가치가 있는 경우입니다.

### 커버리지

커버리지는 두 단계입니다: `-coverage`로 컴파일하고, 실행한 뒤, 카운터를 읽습니다.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

실행 사이에 커버리지 디렉터리를 지우세요: 카운터가 덧붙여지므로, 낡은 디렉터리는 더 이상 존재하지 않는 커버리지를 보고합니다. 리플렉션으로만 도달하는 함수가 컴파일되고 계수되도록 `-no-skip-unused`가 때때로 필요합니다.

### 컴파일러 에러 줄이기

`v reduce`는 실패하는 프로그램을 에러를 여전히 재현하는 가장 작은 소스로 최소화합니다:

```bash
v reduce -m 'unknown function' bad.v
```

`-m`이 없으면 C 컴파일 에러만 찾으므로, 검사기 에러는 그 텍스트를 넘겨야 합니다. 결과는 현재 폴더의 `rpdc_<file>.v`에 떨어집니다. GitHub에 미리 채워진 이슈를 여는 `v bug`와 함께 쓰세요, 그러면 보고서가 편집하던 파일 대신 최소 재현자를 담습니다.

### 프로젝트 위생

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify`는 문서가 빠졌을 때 0이 아닌 코드로 종료하며, CI 형태가 그것입니다. `v check-md`는 마크다운 파일의 V 예제를 컴파일하고 - 이 책의 `tools/code_check.vsh`와 같은 아이디어입니다 - 깨졌거나 포맷되지 않은 블록을 보고합니다. `v bump`는 `v.mod`(또는 지정한 파일들)에서 버전처럼 보이는 첫 줄을 찾아 증가시킵니다.

### 파일 임베드

`v bin2v`는 임의의 파일을 V 상수로 바꾸므로, 프로그램이 이미지와 폰트를 디스크에서 읽는 대신 품을 수 있습니다:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

생성된 파일은 `logo_png`와 `logo_png_len`을 담습니다(비공개 상수이므로, 그것들을 쓰는 모듈로 생성하세요). `-w`가 없으면 소스가 stdout으로 갑니다. 파일 하나라면 `$embed_file('logo.png')`가 컴파일 시점에 같은 일을 합니다.

### 시간 재기와 반복

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

두 명령 중 어느 것이 실제로 더 싼지 궁금할 때 `v time`이 답입니다. `v repeat`는 명령을 여러 번 실행하고 평균과 분산을 보고하며, CI를 위해 `-w` 워밍업 실행, `-s` 시리즈, `-m`/`-f` 회귀 한계가 있습니다. `v retry`는 불안정한 네트워크 호출이나 사용 중인 포트를 위한 것입니다; `-r`과 `-t`가 한계를 바꾸고, 명령 앞의 `--`가 명령 자체의 플래그를 V의 파서에서 떼어 냅니다.

### 코딩 에이전트와 대화하기: v mcp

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

### 에이전트 스킬: v skills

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

### 에이전트 친화적인 컴파일러 출력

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

### 빌드 검사하기

`-check`는 빌드 플래그입니다: 바이너리를 만들지 않고 모든 함수를 스캔, 파싱, 검사합니다.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

"이게 아직 컴파일되나"에 대한 빠른 답이고, 에디터가 저장할 때 실행하는 것입니다. C 컴파일이나 링크 단계에서만 나타나는 에러는 잡지 못합니다 - 그건 실제 빌드가 필요합니다.

### 크로스 컴파일

V는 한 기계에서 다른 운영체제와 아키텍처를 위한 코드를 컴파일할 수 있습니다:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

프로덕션 빌드와 릴리스 파이프라인은
[크로스 컴파일과 배포](ch21-cross-compilation-and-deployment.md)에서 다룹니다.

### 프로파일링

프로파일링은 명령이 아니라 빌드 플래그입니다. `-profile`은 프로그램에 계측을 넣고, 종료할 때 프로파일을 쓰며, `-prof`는 더 짧은 표기입니다:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

보고서는 다섯 열입니다: 호출 횟수, 총 시간, 독점 시간, 평균 시간, 함수 이름. 프로그램이 실제로 어디에 시간을 쓰는지 보여 주는 것은 독점 시간 열이고, 정렬 기준은 그것입니다:

```bash
sort -n -k3 profile.txt | tail
```

유용한 동반자들:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

빠른 측정에는 프로그램 안의 스톱워치로 충분할 때가 많습니다 -
[성능과 벤치마킹](ch22-performance-and-benchmarking.md)에 그 패턴이 있습니다.

### 진단: v doctor와 v env

`v doctor`는 버그 보고서에 필요한 세부 정보를 출력합니다: 컴파일러 버전, git 상태, 환경, 그리고 찾은 C 툴체인. `v` 실행 파일에 속하지 않는 `vlib`나, V가 빌드된 커밋에 있지 않은 체크아웃도 표시합니다.

```bash
v doctor
```

`v env`는 컴파일러가 쓰는 설정을 한 줄에 하나씩, 변수가 설정되지 않았을 때 V가 대신 쓸 값과 함께 출력합니다 - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. 이름 하나를 주면 그 값만 나오고, 셸 치환이 원하는 것이 그것입니다. `-json`은 전부를 하나의 객체로 줍니다:

```bash
v env
v env VMODULES
v env -json
```

### 최신 유지: v up과 v clean

`v up`은 GitHub에서 V 컴파일러를 업데이트하고, 포함된 TinyCC의 업데이트를 확인하며, 무언가 바뀌면 낡은 캐시를 지웁니다:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

빌드는 실행 파일을 소스 옆에, 소스 이름을 따라 남깁니다. `v clean`은 정확히 그 이름만 지우고 다른 것은 건드리지 않습니다:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

빌드는 기본적으로 모듈별로 캐시됩니다: 바뀌지 않은 모듈은 파싱된 선언과 네이티브 객체를 재사용하므로, 프로젝트의 두 번째 빌드가 훨씬 빠릅니다. `-nocache`는 한 번의 빌드에 대해 그것을 끄고, `v wipe-cache`는 캐시가 낡았다고 의심될 때 캐시를 제거합니다. (옛 `-usecache` 플래그는 사라졌습니다: 캐싱은 그냥 켜져 있습니다.)

## 패키지와 도구

모듈은 [VPM](https://vpm.url4e.com)에서 `~/.vmodules`로 설치됩니다:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

프로젝트를 위해 해석된 의존성은 `v.mod.lock`에 기록되고, `v install --locked`는 그것들을 다르게 해석하는 것을 거부합니다.

`v link`는 현재 프로젝트를 `~/.vmodules`에 심볼릭 링크하며, 모듈을 개발하면서 동시에 사용하는 방법입니다. `v unlink`가 그것을 되돌립니다.

`v tool NAME`은 임포트가 해석하듯 이름으로 도구 모듈을 빌드하고 실행합니다 - 기억할 경로가 없습니다:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `v fmt`를 실행하고 파일이 바뀌길 기대 | 포맷된 소스가 출력됨 | `v fmt -w` 사용 |
| `v fmt -c`를 유일한 CI 게이트로 사용 | `-verify`보다 빠르지만 덜 정확 | CI에서는 `-verify` 사용 |
| `-run-only`의 오타 | 아무것도 맞지 않고, V는 테스트 0개로 성공을 보고 | 패턴과 총계를 확인 |
| `v -check`가 C 에러를 잡는다 기대 | V 코드만 파싱되고 검사됨 | 실제 빌드도 실행 |
| CI 파이프라인 안에서 `v up` | 빌드 아래에서 컴파일러를 바꿈 | 버전을 고정 |
| 버그 보고서에서 `v doctor`를 선택 사항으로 여김 | vlib/컴파일러 불일치 경고를 담고 있음 | 통째로 붙여 넣기 |
| 스크립트에서 `v watch` 실행 | 계속 실행되며 바뀔 때마다 다시 실행 | 터미널에서 실행 |
| 커버리지 디렉터리 재사용 | 카운터가 덧붙여져 보고서가 낡음 | 실행 사이에 삭제 |
| 스크립트에서 색상 있는 진단 파싱 | ANSI 이스케이프가 텍스트를 오염시킴 | `-nocolor`, 또는 구조가 필요하면 `-json-errors` |
| `v mcp install`에 토큰이 필요하다 기대 | 항목은 컴파일러만 지목하고 그 밖에는 없음 | 설정할 것이 없음 |

## 레퍼런스

| 명령 | 답하는 것 |
|---|---|
| `v fmt` | 소스가 포맷되었나? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | 의심스러운 것이 있나? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | 테스트가 통과하나? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | 이 모듈은 무엇을 문서화하나? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | 이 파일의 모양은? (`-p`로 stdout에 JSON) |
| `v where` | 이 심볼은 어디에 선언되나? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | 이 모듈을 임포트하는 것은? |
| `v reduce` | 여전히 실패하는 가장 작은 소스는? |
| `v cover` | 테스트 실행이 무엇을 실행했나? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | 어떤 공개 함수에 문서 주석이 없나? (`-p`, `--verify`) |
| `v check-md` | 이 Markdown의 V 블록이 컴파일되나? |
| `v bump` | `v.mod`의 버전을 앞으로 옮기기 (`--patch`, `--minor`, `--major`) |
| `v bin2v` | 이 파일들을 V 상수로 임베드 |
| `v time`, `v repeat`, `v retry` | 얼마나 걸리나, 불안정한가? |
| `v mcp` | 코딩 에이전트가 이 컴파일러와 어떻게 대화하나? (`serve`, `tools`, `install`) |
| `v skills` | 이 컴파일러는 어떤 에이전트 스킬을 배포하나? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | V 코드가 아직 컴파일되나? |
| `v -json-errors`, `v -agent-errors` | 도구가 진단을 JSON으로 읽을 수 있나? (에이전트 형식은 JSON 형식을 함축한다) |
| `v -color`, `v -nocolor` | 진단이 ANSI 색상을 유지해야 하나? |
| `v -profile` | 프로그램은 어디에 시간을 쓰나? |
| `v doctor`, `v env` | 이 설치는 무엇을 하고 있나? |
| `v up`, `v clean` | 컴파일러 업데이트, 빌드 잔여물 제거 |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | 패키지 관리 |
| `v link`, `v unlink` | 로컬 체크아웃을 설치된 모듈처럼 사용 |
| `v tool` | 이름으로 도구 모듈 실행 |

## 연습 문제

1. 프로젝트에서 `v fmt -l .`을 실행하고, 목록에 있는 파일 하나를 `-w`로 포맷한 뒤, 목록에서 사라지는지 확인해 보세요.
2. `test_` 함수 두 개를 추가하고, 하나를 실패하게 만든 뒤, `-run-only`로 다른 하나만 실행해 보세요.
3. 작은 프로그램을 `-profile profile.txt`로 컴파일한 뒤, 보고서를 독점 시간으로 정렬하고 가장 느린 함수의 이름을 말해 보세요.

## 다음

[Chapter 20: 최종 프로젝트: 웹 애플리케이션](ch20-final-project.md)
