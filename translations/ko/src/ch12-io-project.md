# Chapter 12: I/O 프로젝트: CLI 도구 만들기

명령줄 도구는 실제 프로그램의 가장 작은 쓸모 있는 모양입니다: 인자를 읽고, 파일을 열고, 에러를 처리하고, 출력을 쓰고, 셸이 반응할 수 있는 종료 코드를 반환합니다. 이 장은 하나를 만듭니다 - `wc`의 작은 클론인 `wordcount` - 그리고 앞 장들의 모든 것을 한꺼번에 연습합니다.

완성된 도구는 파일이나 표준 입력에서 줄, 단어, 문자를 세고, `-l`, `-w`, `-c` 플래그를 받으며, 파일 하나가 없어도 계속 진행하고, 무언가 실패했으면 0이 아닌 코드로 종료합니다. 모든 조각은 완전한 프로그램으로 제시되므로, 읽으면서 각각을 실행해 볼 수 있습니다.

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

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
