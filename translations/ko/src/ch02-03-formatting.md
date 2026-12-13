# v fmt로 포맷팅하기

도구가 강제하는 순간 포맷팅은 더 이상 스타일이 아닙니다. `v fmt`는 V 파일을 표준 형태로 다시 쓰고, V 툴체인은 모든 파일이 그 형태이기를 기대합니다: 컴파일러, `v vet`, 표준 라이브러리가 모두 같은 형태에 동의합니다.

## 실행하기

`v fmt`는 파일이나 디렉터리를 읽고 포맷된 소스를 표준 출력에 씁니다. 파일을 실제로 바꾸려면 `-w`를 넘기세요:

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

아무것도 건드리지 않고 확인만 하려면 — CI 작업이 원하는 형태입니다 — `-verify`, 또는 더 빠른 `-c`를 사용하세요:

```bash
v fmt -verify .
```

문서는 저장할 때마다 `v fmt -w`가 실행되도록 에디터를 설정하라고 권장합니다. 실행은 보통 30밀리초 미만으로 저렴하므로 기다릴 것이 없습니다.

## 고치는 것들

들여쓰기에 탭, 이항 연산자 주위의 공백, 쉼표 뒤의 공백 하나, 선언 사이의 빈 줄. 검사에 실패하는 파일은 다른 사람이 읽을 수 없는 파일입니다:

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## V가 강제하는 스타일

- 들여쓰기는 탭입니다.
- 필드 정렬은 `v fmt`에 맡깁니다: 같은 struct의 연속된 줄이 나란히 맞춰집니다.
- 짧은 함수는 중괄호를 같은 줄에 둘 수 있습니다. 단, 본문 전체가 100열 안에 들어가는 문장 하나여야 합니다:
  `fn add(a int, b int) int { return a + b }`.
- 문자열 리터럴은 작은따옴표나 큰따옴표를 써도 됩니다. 안에 작은따옴표가 있는 문자열은 큰따옴표를 씁니다.
- 임포트는 그룹으로 묶입니다: 표준 라이브러리가 먼저, 그다음 서드파티.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

절대 건드리면 안 되는 블록 — 손으로 배치한 표, 의도적인 공백이 있는 문자열 — 은 주석으로 감쌉니다:

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet`은 별개의 명령입니다: 의심스러운 구성 — 가려진 변수, 쓰이지 않는 결과 — 을 보고하며, 형태가 아니라 정확성에 관한 것입니다.

## v vet

`v vet`은 컴파일러 자체의 정적 검사를 파일이나 디렉터리에 실행합니다:

```bash
v vet .
```

`v vet`은 `v test` 전에 실행할 검사입니다. 컴파일러가 무시해도 되는 부류의 실수를 잡기 때문입니다.

## 에디터 통합

대부분의 에디터는 설정 하나로 저장 시 포맷팅합니다; 찾아야 할 설정은 `v fmt -w`입니다. 중요한 규칙은 어디서나 같습니다: 손으로 포맷하지 말고, 풀 리퀘스트를 열기 전에 `v fmt -verify .`를 실행하세요.

## 연습 문제

1. 탭과 공백이 섞인 파일을 만들어 `v fmt -w`를 실행한 뒤 결과를 `git diff`해 보세요.
2. 자신의 프로젝트에서 `v fmt -verify .`를 실행하고 출력을 확인해 보세요.
3. 블록을 `// vfmt off`와 `// vfmt on`으로 감싸고 `v fmt -w`를 실행한 뒤, 블록이 형태를 유지했는지 확인해 보세요.
4. 쓰이지 않는 변수가 있는 파일에 `v vet`을 실행하고 무슨 말을 하는지 읽어 보세요.
