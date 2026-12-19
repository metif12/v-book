# Building for a Target

플래그가 없으면 `v file.v`는 소스 옆에 실행 파일을 쓰고, `-o`가 위치를 지정합니다:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app`이 `build/`를 만드는 것은 추측이 아닙니다: V가 출력 경로를 만듭니다.

## 타깃 고르기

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
