# Test Files and Running Tests

테스트 파일은 보통 테스트하는 코드와 같은 모듈을 선언하므로, 비공개 함수를
호출할 수 있습니다:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

전체 스위트를 감싸 실행되는 함수가 둘 있습니다: 첫 테스트 전의
`testsuite_begin`과 마지막 테스트 후의 `testsuite_end` - 공유 픽스처를 열고
다시 닫는 자리입니다.

테스트 함수는 에러를 반환할 수 있습니다. 에러가 함수 밖으로 전파되면 테스트가
실패하는데, 덕분에 에러 타입을 어서션하지 않고도 실패 경로를 테스트할 수
있습니다:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

`_test.v` 파일 옆의 `testdata` 폴더는 테스트 러너가 무시하므로, 픽스처를 담을
수 있습니다: 파싱할 텍스트 파일, 일부러 깨뜨린 V 소스, 테스트가 읽어야 하는
그 밖의 무엇이든. `@VEXE`는 컴파일러의 경로를 담고 있어, 테스트가 자신이
실행되는 툴체인을 찾을 수 있습니다:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## 일부만 실행하기

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only`는 쉼표로 구분된 글롭 패턴 목록을 받습니다. 와일드카드가 없으면
패턴은 테스트 이름과 정확히 일치해야 하고, `test_add*`는 `test_add`와
`test_add_negative`에 맞습니다. 맞는 함수가 없는 `_test.v` 파일은 통째로
건너뜁니다.

`-stats`는 각 테스트를 이름, 시간, 수행한 어서션 수와 함께 보고합니다:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
