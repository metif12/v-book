# 디버깅과 스크립트

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### 진단: v doctor와 v env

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

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## 커버리지

커버리지는 두 단계입니다: `-coverage`로 컴파일하고, 실행한 뒤, 카운터를 읽습니다.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

실행 사이에 커버리지 디렉터리를 지우세요: 카운터가 덧붙여지므로, 낡은 디렉터리는 더 이상 존재하지 않는 커버리지를 보고합니다. 리플렉션으로만 도달하는 함수가 컴파일되고 계수되도록 `-no-skip-unused`가 때때로 필요합니다.

## 컴파일러 에러 줄이기

`v reduce`는 실패하는 프로그램을 에러를 여전히 재현하는 가장 작은 소스로 최소화합니다:

```bash
v reduce -m 'unknown function' bad.v
```

`-m`이 없으면 C 컴파일 에러만 찾으므로, 검사기 에러는 그 텍스트를 넘겨야 합니다. 결과는 현재 폴더의 `rpdc_<file>.v`에 떨어집니다. GitHub에 미리 채워진 이슈를 여는 `v bug`와 함께 쓰세요, 그러면 보고서가 편집하던 파일 대신 최소 재현자를 담습니다.

## 시간 재기와 반복

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

두 명령 중 어느 것이 실제로 더 싼지 궁금할 때 `v time`이 답입니다. `v repeat`는 명령을 여러 번 실행하고 평균과 분산을 보고하며, CI를 위해 `-w` 워밍업 실행, `-s` 시리즈, `-m`/`-f` 회귀 한계가 있습니다. `v retry`는 불안정한 네트워크 호출이나 사용 중인 포트를 위한 것입니다; `-r`과 `-t`가 한계를 바꾸고, 명령 앞의 `--`가 명령 자체의 플래그를 V의 파서에서 떼어 냅니다.

## 프로파일링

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
[성능과 벤치마킹](ch19-performance-and-benchmarking.md)에 그 패턴이 있습니다.

