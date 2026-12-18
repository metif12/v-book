# 크로스 컴파일과 배포

컴파일 언어는 파이프라인 끝에서 값을 합니다: 명령 하나로 런타임을 설치할 필요가 없는 바이너리가 나옵니다. 이 장은 다른 운영체제를 겨냥하기, 릴리스 바이너리 빌드하기, 나온 결과물 패키징하기를 다룹니다.

여기 있는 모든 것 뒤의 한 가지 아이디어: V는 *타깃*을 위한 C를 생성하고, C 툴체인이 그것을 링크합니다. `-os`와 `-arch`가 타깃을 고릅니다; 실행 파일을 얻을지는 맞는 링커가 있는지에 달려 있습니다.

## 기초

### 호스트를 위한 빌드

플래그가 없으면 `v file.v`는 소스 옆에 실행 파일을 쓰고, `-o`가 위치를 지정합니다:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app`이 `build/`를 만드는 것은 추측이 아닙니다: V가 출력 경로를 만듭니다.

### 타깃 고르기

`-os`는 운영체제를, `-arch`는 CPU 아키텍처를 고릅니다:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

지속적으로 테스트되는 타깃은 `windows`, `linux`, `macos`입니다. `v help build-c`가 나머지를 나열합니다 - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` 등 - 하지만 그것들에 대한 지원은 시간이 지나며 바뀌므로, 여러분의 `v`가 출력하는 도움말이 기준입니다.

V 자체 릴리스에는 네이티브 Windows ARM64 바이너리가 포함되어 있어, 컴파일러가 그 플랫폼에서도 네이티브로 실행됩니다. *특정 아키텍처로의* 크로스 컴파일은 여전히 아래의 호스트 툴체인 규칙을 따릅니다.

실제로 무슨 일이 일어나는지는 호스트에 달려 있습니다. 순수 V만 쓰는 프로그램은 코드를 *생성*하는 데 타깃 라이브러리가 필요 없지만, 최종 링크는 여전히 타깃을 위한 C 컴파일러를 실행합니다. 기본 컴파일러를 쓰는 Windows 호스트에서 Linux 타깃은 링크에서 멈춥니다:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

메시지가 곧 지시입니다. C를 생성해 타깃을 아는 툴체인에 넘기세요:

```bash
v -os linux -o app.c main.v
```

맞는 크로스 컴파일러가 설치된 호스트에서는 같은 명령이 직접 링크할 수 있습니다; `-cc`가 C 컴파일러를 고르고, `VCROSS_COMPILER_NAME` 환경 변수가 세션 동안 기본 크로스 컴파일러를 재정의합니다 (도움말은 Windows 타깃에 `x86_64-w64-mingw32-gcc`, Linux 타깃에 `clang`을 언급합니다).

### `cross` 의사 타깃

`-os cross`는 바이너리 대신 이식 가능한 C를 요청합니다:

```bash
v -os cross -o app.c main.v
```

도움말은 그것을 정확히 설명합니다: V는 생성 중에 타깃 의존적인 `$if`를 해석하지 않습니다; 모든 분기를 유지하고 조건을 C 전처리기 가드로 출력합니다. 생성된 파일에서 효과를 볼 수 있습니다 - `-os linux` 빌드는 Linux 분기의 리터럴만 담고, `-os cross` 빌드는 전부 담습니다. 가드는 이런 모양입니다:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

부트스트랩 `vc/v.c`가 이렇게 만들어집니다: 어떤 플랫폼의 컴파일러든 마무리할 수 있는 C 파일 하나.

### 플랫폼별 코드

`$if`는 컴파일 시점입니다: 타깃에 맞는 분기만 출력됩니다.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

이 블록은 플랫폼마다 출력이 달라서 `v no_run`이지만, 그게 바로 핵심입니다: 잘못된 플랫폼의 분기는 절대 출력되지 않으므로, 크로스 빌드가 Linux에서 레지스트리 호출을, Windows에서 `epoll` 호출을 컴파일할 필요가 결코 없습니다.

## 더 깊이 들어가기

### 프로덕션 빌드

`-prod`는 V의 최적화를 켜고 대부분의 경고를 에러로 바꿉니다:

```bash
v -prod -o app main.v
```

실제로 유용한 것은 후반부입니다: 일반 빌드에서는 경고인 쓰이지 않는 변수가 프로덕션 빌드를 중단시키므로, `-prod`는 품질 게이트 노릇도 합니다. 경고를 끄지 말고 고치세요.

믿고 기대기 전에 알아 둘 것:

- 컴파일 시간이 늘어납니다.
- `-prod`는 실행 모드가 아니라 빌드 플래그입니다: 먼저 빌드하고, 그다음 바이너리를 실행하세요.
- TinyCC는 `-prod` 컴파일러가 아닙니다; V는 `tcc is not allowed with -prod`로 멈춥니다.
- 최적화된 C도 여전히 여러분의 C 컴파일러를 거칩니다. 툴체인 자체가 잘못 설정되어 있으면, 에러는 V 에러가 아니라 C 에러입니다.

### 빌드 시점 설정

`-d flag=value`는 컴파일 시점 플래그를 정의하고, `$d('flag', default)`로 읽습니다:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

같은 메커니즘이 `$if`를 움직이며, 일부 빌드에만 존재하는 플래그도 포함합니다. `?` 접미사는 "정의되지 않았을 수 있음"을 뜻합니다:

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

그냥 실행하면 `trace off`를 출력하고, `v -d trace run trace.v`는 `trace on`을 출력합니다. 빌드 모드에서 오는 미리 정의된 플래그 두 개가 있습니다: `$if prod`는 `-prod` 빌드에서 참이고, `$if debug`는 `-g` 빌드에서 참입니다.

### 디버그 빌드와 프로파일

`-g`는 디버그 정보를 유지하고 `$if debug`를 설정하며, 비싼 검사를 둘 자리가 바로 그것입니다:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g`는 `checks enabled`를 출력하고, 일반 빌드는 `checks disabled`를 출력합니다. 같은 구분을 `-profile file.txt`와 함께 쓰면 함수별 시간이 기록됩니다 - [Chapter 22](ch22-performance-and-benchmarking.md)를 참조하세요.

### 백엔드

기본 백엔드는 `c`입니다. `v help build`가 나머지를 나열하고, 성숙도는 각기 다릅니다:

- `-b native`는 C 없이 기계어로 컴파일합니다. amd64 호스트에서는 Linux/amd64로 제한됩니다: Windows에서는 `the amd64 backend currently supports only linux/amd64`로 멈춥니다.
- `-b js`는 Node 같은 JS 런타임을 위한 JavaScript를 출력합니다. 여러분의 빌드가 무엇을 지원하는지는 `v help build-js`로 확인하세요 - 백엔드는 실험적이고, 모든 V 구성이 그 여정을 견디지는 못합니다.

배포에는 C 백엔드가 안전한 기본값으로 남습니다: V가 지원하는 모든 플랫폼에 닿고, 바이너리는 평범한 네이티브 실행 파일입니다.

### 바이너리 배포하기

작은 CLI를 위한 릴리스 파이프라인:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify`는 파일이 포맷을 필요로 하면 실패하고, `v vet`은 의심스러운 구성을 보고합니다 - 둘 다 좋은 게이트입니다. 각 바이너리를 체크섬과 함께 보관하고, 사용자가 README 없이 설치할 수 있는 이름을 주세요.

프로덕션 V 바이너리는 V 런타임을 안에 품고 있습니다; 여전히 링크하는 것은 운영체제의 C 라이브러리입니다. 정적 링크는 그 의존성마저 없애고, C 툴체인의 일이며 V가 그것을 넘겨 줍니다:

```bash
v -cflags "-static" -o app main.v
```

`-cflags`와 `-ldflags`는 C 컴파일러에 그대로 전달됩니다. musl 기반 Linux에서는 `-musl`로 libc를 고정할 수도 있고, 라이브러리 코드의 `$if musl ?` 분기가 검사하는 것이 그것입니다.

### 컨테이너 이미지

릴리스 바이너리가 자족적이므로 런타임 단계는 간단합니다. 멀티 스테이지 빌드는 최종 이미지에서 컴파일러를 배제합니다:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### 에셋 임베드

CSS 파일과 파비콘이 필요한 서버는 그것들이 바이너리 안에 살면 배포가 쉽습니다. `v bin2v`는 파일을 V 소스로 바꿉니다:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

생성된 파일은 각 파일을 상수로 담습니다:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()`은 바이트 배열을 다시 `string`으로 바꿉니다. 생성된 상수는 그 모듈에 비공개이므로, 그것들을 쓰는 모듈로 생성하세요 - 보통 위처럼 `main`입니다. 그러면 바이너리에 작업 디렉터리 놀라움이 없습니다: 에셋은 항상 거기에 있습니다.

### 툴체인 업데이트

`v up`은 V 저장소에서 컴파일러를 최신 버전으로 업데이트하고, 김에 포함된 TinyCC도 확인합니다:

```bash
v up
```

릴리스 사이에 실행하세요, 릴리스 도중이 아니라 - 새 컴파일러는 `-prod` 빌드가 에러로 바꾸는 경고를 추가할 수 있습니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 타깃 툴체인 없이 다른 OS로 크로스 링크 | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` 후 타깃 툴체인으로 빌드, 또는 타깃에서 빌드 |
| Windows 호스트에서 `-os linux -arch arm64` | 포함된 sysroot에 x86_64 런타임 파일만 있음 | 타깃이나 CI에서 arm64용 빌드 |
| `-os`가 바이너리를 실행해 준다 기대 | 크로스 빌드는 호스트에서 실행할 수 없는 파일을 만듦 | 타깃(또는 에뮬레이터)에서 실행 |
| 기본 TinyCC로 `-prod` | `tcc is not allowed with -prod` | gcc 또는 clang 사용 |
| 테스트에 플랫폼 의존 출력 | OS마다 기대 출력이 다름 | `$if`로 플랫폼별 분기를 테스트하고 분기마다 어서션 |
| 포맷 전에 커밋 | `v fmt -verify`가 파이프라인을 실패시킴 | `v fmt -w .` 실행 |

## 레퍼런스

| 플래그 / 명령 | 의미 |
|---|---|
| `-o path` | 출력 경로; 부모 디렉터리가 생성됨 |
| `-os <os>` | 타깃 운영체제 |
| `-os cross` | 이식 가능한 C, 모든 `$if` 분기를 가드로 유지 |
| `-arch <arch>` | 타깃 CPU 아키텍처 |
| `-cc <compiler>` | 사용할 C 컴파일러 |
| `-prod` | 최적화 빌드; 대부분의 경고가 에러가 됨 |
| `-g` | 디버그 빌드; `$if debug` 설정 |
| `-d flag[=value]` | 컴파일 시점 정의, `$d`로 읽음 |
| `-gc <mode>` | 가비지 컬렉터 선택; `-gc none`은 비활성화 |
| `-cflags <flag>` | C 컴파일러에 플래그 전달 |
| `-ldflags <flag>` | 링커에 플래그 전달 |
| `-musl` / `-glibc` | 타깃 libc 고정 |
| `-b <backend>` | `c` (기본), `native`, `js`, ... |
| `v bin2v` | 파일을 V 소스로 임베드 |
| `v up` | V 컴파일러 업데이트 |
| `v fmt -verify .` / `v vet .` | 포맷과 린트 게이트 |

## 연습 문제

1. 여러분의 기계에서 Windows용 "hello, world"를 크로스 컴파일하고, `file app.exe`로 바이너리 종류를 확인해 보세요.
2. 프로그램에 `-d version=` 정의를 추가하고 `$d`로 출력해 보세요.
3. 자기가 *컴파일된* OS를 출력하는 프로그램을 작성하고, 두 타깃에 대해 `.c` 출력으로 빌드한 뒤, 각 생성 파일에서 선택된 분기를 찾아보세요.
