# Chapter 17: 도구

`v` 명령은 컴파일러만이 아니라 툴체인입니다. 이 장은 실제로 손이 가는 명령들, 각각이 하는 일, 그리고 무엇을 출력하는지를 다룹니다.


## 이 장의 내용

- [일상 명령어](ch17-01-everyday-commands.md)
- [디버깅과 스크립트](ch17-02-debugging-and-scripts.md)
- [표현식 덤프하기](ch17-03-dumping-an-expression.md)
- [GPU 셰이더](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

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

[Chapter 18: 크로스 컴파일과 배포](ch18-cross-compilation-and-deployment.md)
