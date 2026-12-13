# Chapter 12: I/O 프로젝트: CLI 도구 만들기

명령줄 도구는 실제 프로그램의 가장 작은 쓸모 있는 모양입니다: 인자를 읽고, 파일을 열고, 에러를 처리하고, 출력을 쓰고, 셸이 반응할 수 있는 종료 코드를 반환합니다. 이 장은 하나를 만듭니다 - `wc`의 작은 클론인 `wordcount` - 그리고 앞 장들의 모든 것을 한꺼번에 연습합니다.

완성된 도구는 파일이나 표준 입력에서 줄, 단어, 문자를 세고, `-l`, `-w`, `-c` 플래그를 받으며, 파일 하나가 없어도 계속 진행하고, 무언가 실패했으면 0이 아닌 코드로 종료합니다. 모든 조각은 완전한 프로그램으로 제시되므로, 읽으면서 각각을 실행해 볼 수 있습니다.

## 우리가 만드는 것

```
wordcount/
  v.mod
  main.v
```

이 정도 크기의 도구에는 파일 하나로 충분합니다. `main.v`가 세는 로직, 인자 파서, `fn main`을 담고, 테스트 파일은 나중에 옆에 놓입니다.

## 프로젝트 설정

`v init`은 모듈 파일과 hello-world `main.v`를 만듭니다:

```bash
mkdir wordcount
cd wordcount
v init
```

프로젝트 이름이 담긴 `v.mod`와, `Hello World!`를 출력하는 `main.v`를 씁니다. 이제부터 `main.v`를 우리 코드로 바꾸고 `v run .`으로 실행합니다.

## 기초

### Step 1: 인자 읽기

`os.args`는 프로세스 인자 목록입니다. 인덱스 `0`은 실행 파일 자신이므로, 사용자의 인자는 `1`부터 시작합니다:

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

아무 인자 없이 실행하면 사용법 줄이 나옵니다. `wordcount notes.txt`로 실행하면 `os.args[1]`은 `notes.txt`입니다.

### Step 2: 파일 읽기

`os.read_file`은 `!string`을 반환합니다: 파일 내용이거나 에러입니다. 결과를 반드시 처리해야 합니다 - V는 에러가 무시된 호출을 컴파일하지 않습니다:

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

`or { ... }` 블록은 실패할 때만 실행되고, `err`는 그 안의 에러 값입니다. `panic(err)`는 프로그램을 멈추고 메시지를 출력합니다; 진짜 CLI는 대신 친절한 줄을 출력하고 종료하는데, Step 5에서 그렇게 합니다.

### Step 3: 줄, 단어, 문자 세기

순진한 버전은 흥미로운 두 가지 방식으로 틀립니다. `split('\n')`은 개행으로 끝나는 파일에서 줄을 하나 더 세고, `split(' ')`은 공백 두 개가 이어진 것을 빈 단어로 취급합니다:

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()`는 줄바꿈에서 나누고 빈 마지막 줄을 만들어 내지 않습니다. `fields()`는 공백이 이어진 곳 - 스페이스, 탭, 개행 - 어디서든 나눕니다. 문자열의 `len`은 필드입니다: 바이트 수.

카운터들을 struct로 감싸면 나머지 프로그램이 하나의 값으로 넘길 수 있습니다:

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

`replace`는 세기 전에 Windows 줄바꿈을 정규화합니다. 겉치레가 아닙니다: `split_into_lines()`는 `\r`을 떼지만 `fields()`는 떼지 않으므로, CRLF 파일은 각 단어 끝에 `\r`이 붙은 채 남을 것입니다.

### Step 4: 여러 파일, 그리고 실행을 멈추지 않는 에러

`for` 루프와 `or` 블록의 `continue`가 보통의 CLI 동작을 만듭니다: 나쁜 파일은 보고하고, 좋은 파일은 계속 처리합니다:

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

에러에 대해서는 `exit(1)`이 프로덕션에서의 선택이겠지만, 중간에 종료하면 남은 파일들을 건너뛰게 되므로, 도구는 실패를 기록해 두고 마지막에 종료합니다.

### Step 5: stdin과 종료 코드

파일 인자가 없으면 Unix 필터답게 표준 입력을 읽습니다. `os.get_raw_stdin()`은 원시 바이트를 반환하고, `bytestr()`이 그것을 문자열로 바꿉니다. 이 블록은 입력이 끝나기를 기다리므로 `v no_run`입니다 - 대화식이 아니라 파이프로 실행하세요:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

`echo 'one two' | wordcount` 같은 파이프 입력이 그것에 먹입니다. `get_raw_stdin`은 입력이 끝나기를 기다린다는 점에 유의하세요 - 파이프와 리다이렉트를 위한 것이지 프롬프트를 위한 것이 아닙니다. 대화식 질문에는 `os.input('name? ')`이 있습니다.

종료 코드는 CLI가 셸에 성공을 보고하는 방법입니다. `exit(0)`은 성공, 0이 아닌 값은 실패를 뜻하고, 셸이 그 숫자를 봅니다: V 프로그램의 `exit(3)`은 `$LASTEXITCODE`(PowerShell) 또는 `$?`(sh)를 3으로 만듭니다. `exit` 뒤의 코드는 도달할 수 없고, 컴파일러가 경고합니다.

### Step 6: 플래그

실제 도구는 경로뿐 아니라 옵션도 읽습니다. 작은 도구에는 각 인자에 대한 `match`면 충분합니다:

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

표준 라이브러리에는 GNU 스타일 파서를 위한 `flag` 모듈도 있습니다; 옵션 목록이 몇 개를 넘어가면 쓰는 것이 좋습니다.

### Step 7: 완성된 도구

조각들을 합칩니다 - 인자, 파일 또는 stdin, 에러 보고, 종료 코드:

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

이 블록은 인자 없이 시작하면 stdin을 읽기 때문에 `v no_run`으로 표시했습니다 - 테스트 하네스에서 실행하면 입력을 영원히 기다릴 것입니다. 그래도 CI가 컴파일하며, 직접 실행할 수도 있습니다:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln`은 표준 에러에 쓰므로, 에러 줄이 표준 출력의 카운트와 섞이지 않습니다 - 카운트는 파이프로 넘길 수 있는 채로 남습니다.

## 세는 코드 테스트하기

작은 함수에게 `assert`가 테스트 프레임워크 전부입니다:

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

프로젝트에서는 각 `test_` 함수가 `_test.v` 파일에 살고 `v test .`가 그것들을 실행합니다:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

여기서 두 가지가 중요합니다. 이 V 버전에서 테스트 파일은 `module main`을 선언해야 같은 폴더의 다른 파일에 있는 함수를 볼 수 있습니다 - 선언이 없으면 `v test .`는 `unknown function: word_count`를 보고합니다. 그리고 테스트 파일에는 `fn main`이 없습니다; `v test`가 러너를 제공합니다.

```bash
v test .
```

## 더 깊이 들어가기

**바이트는 문자가 아닙니다.** `text.len`은 UTF-8 바이트를 세므로 `'héllo'`는 6바이트지만 5문자입니다. `len_utf8()`은 코드 포인트를 셉니다:

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

`wc -c` 클론에는 바이트가 맞습니다; UI의 "문자"에는 `len_utf8()`을 쓰세요. 둘 다 자소 클러스터(grapheme cluster)는 세지 않습니다 - 피부색 수정자가 붙은 이모지는 코드 포인트 여러 개입니다 - 그래서 `graphemes()`가 존재합니다.

**줄바꿈.** `split_into_lines()`는 `\n`, `\r\n`, `\r`을 받아들이고 종결자를 버립니다. `fields()`는 스페이스, 탭, 개행만 공백으로 취급하므로, 떠도는 `\r`은 단어에 붙은 채 남습니다. 일찍 정규화하세요.

**큰 파일 스트리밍.** `os.read_file`은 파일 전체를 메모리에 올립니다. 몇 기가바이트짜리 로그라면 버퍼씩 읽으세요:

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read`는 버퍼를 채우고 읽은 바이트 수를 반환합니다; `0`은 파일 끝입니다. 같은 프로그램이 파일 전체를 들고 있지 않고 버퍼에서 `\n`을 찾으며 줄을 셀 수도 있습니다.

**줄 단위 읽기.** 줄이 단위일 때는 `os.read_lines`가 짧은 형태입니다 - 줄 종결자를 떼어 냅니다:

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `text.split('\n').len` | 파일이 개행으로 끝나면 줄을 하나 더 셈 | `text.split_into_lines().len` |
| `text.split(' ').len` | 반복된 공백, 탭, 개행을 빈 단어로 셈 | `text.fields().len` |
| 처리 없이 `os.read_file(path)` | 컴파일 에러: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }` 또는 `!` 추가 |
| `fn main() !` | 컴파일 에러: `function main cannot return values` | `main` 안에서 에러를 처리하거나, 로직을 `!`를 반환하는 헬퍼로 옮기기 |
| `exit()` 뒤의 코드 | 경고: `@[noreturn]` 호출 뒤 도달할 수 없는 코드 | 지우거나 구조 바꾸기 |
| `defer` 안의 에러 처리 | 컴파일 에러: `defer` 블록 안에서는 에러 전파가 허용되지 않음 | 거기서 에러를 처리: `os.rm(path) or {}` |
| `_test.v` 파일이 같은 폴더의 함수를 못 봄 | `v test`가 `unknown function`을 보고 | 두 파일 모두 `module main` 선언, 또는 코드를 이름 있는 모듈로 옮기기 |

## 레퍼런스

| API | 시그니처 (사용 형태) | 참고 |
|---|---|---|
| `os.args` | `[]string` | `[0]`은 실행 파일 |
| `os.read_file(path)` | `!string` | 파일 전체를 메모리로 |
| `os.read_lines(path)` | `![]string` | 종결자 제거 |
| `os.write_file(path, text)` | `!` | 생성 또는 잘라 쓰기 |
| `os.open(path)` | `!File` | 스트리밍 읽기용 |
| `os.get_raw_stdin()` | `[]u8` | 표준 입력의 바이트 |
| `os.input(prompt)` | `string` | 대화식 한 줄 |
| `exit(code)` | noreturn | 프로세스 종료 상태 |
| `eprintln(s)` | - | 표준 에러 |
| `text.split_into_lines()` | `[]string` | `\n`, `\r\n`, `\r` 처리 |
| `text.fields()` | `[]string` | 어떤 공백에서든 분할 |
| `text.len` / `text.len_utf8()` | `int` | 바이트 / 코드 포인트 |

## 연습 문제

1. 가장 긴 줄의 길이만 출력하는 `-L` 플래그를 `os.read_lines`와 루프로
   추가해 보세요.
2. `wordcount`가 합계 전에 파일별 줄을 `a.txt: 2 5 24`처럼 출력하게 하고,
   총합은 끝에 유지해 보세요.
3. 도구에 사용법을 출력하고 코드 `0`으로 종료하는 `--help` 플래그를 주고,
   잘못된 플래그는 코드 `2`로 종료하게 해 보세요.

다음으로, [Chapter 13: 함수형 기능](ch13-functional-features.md)이 V의 함수형
측면으로 넘어갑니다.
