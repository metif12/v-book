# Counting and Multiple Files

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

## Step 4: 여러 파일, 그리고 실행을 멈추지 않는 에러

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

## Step 5: stdin과 종료 코드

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
