# Testing the Tool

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
