# Flags and the Complete Tool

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

## Step 7: 완성된 도구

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
