# Everyday Commands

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

## v doc

문서 주석에서 모듈의 문서를 생성합니다. 모듈은 가리키는 것이 아니라 이름으로 지정합니다:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs`는 모든 표준 라이브러리 모듈의 문서를 한 번에 렌더링합니다. `-all`은 비공개 선언도 포함하고, `-os cross`는 모든 플랫폼의 심볼을 문서화하며, `-check-examples`는 문서 주석의 예제를 실행하지 않고 컴파일합니다.
