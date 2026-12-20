# 일상 명령어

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

## v vet

의심스러운 코드 구성을 보고합니다. 컴파일이 아니라 정확성과 모양에 관한 것이므로, `v test` 전에 실행하세요:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

공백 들여쓰기 같은 스타일 실수도 표시하므로, 아직 `v fmt`를 거치지 않은 파일에 대한 값싼 두 번째 눈이 됩니다.

## v test

디렉터리나 파일의 `_test.v` 파일들을 실행합니다:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` 함수들은 자동으로 호출되고, 그 안의 `assert`는 실패를 위치와 함께 기록합니다.

### 특정 테스트 실행

`-run-only`는 글롭 패턴을 받고, 맞는 `test_` 함수만 실행합니다. 맞는 함수가 없는 파일은 건너뜁니다:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

글롭은 `*`와 `?`를 지원합니다 - 정규식이 아닙니다. 패턴의 오타는 아무것도 맞지 않고, V는 여전히 성공을 보고하므로, 총계를 확인하세요.

### 더 많은 테스트 옵션

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### 최신 유지: v up과 v clean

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

## v doc

문서 주석에서 모듈의 문서를 생성합니다. 모듈은 가리키는 것이 아니라 이름으로 지정합니다:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs`는 모든 표준 라이브러리 모듈의 문서를 한 번에 렌더링합니다. `-all`은 비공개 선언도 포함하고, `-os cross`는 모든 플랫폼의 심볼을 문서화하며, `-check-examples`는 문서 주석의 예제를 실행하지 않고 컴파일합니다.
## 컴파일러를 통해 코드 읽기

세 명령이 모든 파일을 읽지 않고도 코드베이스에 대한 질문에 답합니다:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p` 없는 `v ast`는 출력 대신 `site/main.json`을 씁니다. `v where`는 종류(`fn`, `struct`, `method`, `enum`, `const`, ...)와 이름을 받고, `-mod main`이 프로젝트로 제한하지 않는 한 vlib도 검색합니다. `v mod why`는 프로젝트에서 질문한 모듈까지 한 줄에 하나의 모듈을 출력합니다; 아무것도 임포트하지 않는 모듈이면 그렇다고 말해 주며, 그 경우가 조치할 가치가 있는 경우입니다.

## 프로젝트 위생

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify`는 문서가 빠졌을 때 0이 아닌 코드로 종료하며, CI 형태가 그것입니다. `v check-md`는 마크다운 파일의 V 예제를 컴파일하고 - 이 책의 `tools/code_check.vsh`와 같은 아이디어입니다 - 깨졌거나 포맷되지 않은 블록을 보고합니다. `v bump`는 `v.mod`(또는 지정한 파일들)에서 버전처럼 보이는 첫 줄을 찾아 증가시킵니다.

## 파일 임베드

`v bin2v`는 임의의 파일을 V 상수로 바꾸므로, 프로그램이 이미지와 폰트를 디스크에서 읽는 대신 품을 수 있습니다:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

생성된 파일은 `logo_png`와 `logo_png_len`을 담습니다(비공개 상수이므로, 그것들을 쓰는 모듈로 생성하세요). `-w`가 없으면 소스가 stdout으로 갑니다. 파일 하나라면 `$embed_file('logo.png')`가 컴파일 시점에 같은 일을 합니다.

## 빌드 검사하기

`-check`는 빌드 플래그입니다: 바이너리를 만들지 않고 모든 함수를 스캔, 파싱, 검사합니다.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

"이게 아직 컴파일되나"에 대한 빠른 답이고, 에디터가 저장할 때 실행하는 것입니다. C 컴파일이나 링크 단계에서만 나타나는 에러는 잡지 못합니다 - 그건 실제 빌드가 필요합니다.

## 크로스 컴파일

V는 한 기계에서 다른 운영체제와 아키텍처를 위한 코드를 컴파일할 수 있습니다:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

프로덕션 빌드와 릴리스 파이프라인은
[크로스 컴파일과 배포](ch18-cross-compilation-and-deployment.md)에서 다룹니다.

