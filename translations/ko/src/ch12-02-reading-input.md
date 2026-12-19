# Reading Input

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
