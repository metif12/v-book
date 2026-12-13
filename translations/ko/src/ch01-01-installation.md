# 설치

V는 소스에서 빌드하여 설치합니다. V 저장소에는 빌드 스크립트가 포함되어 있고, 결과물은 런타임을 설치할 필요가 없는 단일 실행 파일입니다. 이 장은 [V 저장소](https://github.com/vlang/v#installing-v-from-source)의 공식 안내를 따릅니다.

## 필요한 것

- C 툴체인: `make`가 Tiny C Compiler를 알아서 내려받으므로, 보통은 동작하는 `git`과 셸만 있으면 됩니다. Ubuntu와 Debian에서는 빌드 도구를 먼저 설치해야 할 수 있습니다:

```bash
sudo apt install git build-essential make
```

- Windows에서는 `make` 대신 `makev.bat`을 실행하세요 — CMD에서는 그대로, PowerShell에서는 `./makev.bat`입니다. `makev.bat -msvc`는 Visual Studio로 빌드합니다.
- FreeBSD, OpenBSD, NetBSD, DragonFly, Solaris에서는 GNU `make`를 설치하고 `gmake`로 실행하세요.

## V 설치하기

Linux, macOS, Windows, BSD 계열, WSL 모두에서 권장되는 방법입니다:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

몇 초면 끝납니다. 완료되면 컴파일러는 해당 디렉터리의 `v` 실행 파일이고, `[path to V repo]`는 어디에 있어도 됩니다.

첫 예제를 실행하면 컴파일러가 스스로를 증명합니다:

```bash
./v run examples/hello_world.v
```

Windows에서는 CMD 셸에서 `v run examples/hello_world.v`, PowerShell에서는 `.\v run examples/hello_world.v`입니다.

> **참고**
> 소스에서 빌드하는 것은 V 문서가 권장하는 방법이며, 항상 동작하는 컴파일러를 만들어 내는 방법입니다. 배포판의 패키지 — `pkg`는 말할 것도 없고 `gmake`도 마찬가지 — 는 뒤처져 있을 수 있고, 사람들이 겪는 문제는 거의 항상 소스 빌드가 아니라 낡은 패키지에서 비롯됩니다.

## V를 PATH에 넣기

매번 전체 경로를 입력하는 것은 지겹기 때문에 V를 PATH에 넣습니다. V에는 이를 위한 명령이 있습니다: `v symlink`.

Unix에서는 `/usr/local/bin`에 `v` 심볼릭 링크를 만듭니다:

```bash
sudo ./v symlink
```

다른 디렉터리도 됩니다: `./v symlink ~/.local/bin`.

Windows에서는 관리자 권한 셸을 열고, V 디렉터리로 `cd`한 뒤 실행하세요:

```bat
v symlink
```

쉘과 에디터를 재시작해야 둘 다 새 PATH를 반영합니다. `v symlink`를 다시 실행할 필요는 없습니다 — V는 `v up`과 재부팅을 거쳐도 PATH에 남아 있습니다. V 저장소를 옮겼을 때만 다시 실행하세요.

## 제대로 되었는지 확인하기

```bash
v version
```

```console
V 0.5.3
```

`v version`은 버전을 출력하고 종료합니다. 버전이 출력된다면 컴파일러와 C 툴체인이 모두 동작하는 것입니다.

더 확실하게 확인하려면 `v self`로 방금 빌드한 컴파일러가 스스로를 컴파일하게 해 보세요:

```bash
v self
```

## V 업데이트하기

V는 자주 업데이트됩니다. `v up`은 최신 소스를 받아 그 자리에서 다시 빌드하고, 함께 배포되는 TCC 바이너리도 새로 고칩니다:

```bash
v up
```

이후 PATH를 바꿀 필요는 없습니다 — 심볼릭 링크가 여전히 같은 실행 파일을 가리키기 때문입니다.

## 문제가 생겼을 때

V 팀은 [Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues) 토론 게시판을 운영합니다. 새 스레드를 열기 전에 운영체제로 검색해 보고, `v doctor`의 출력을 포함하세요. 이 명령은 컴파일러 버전, git 상태, 유지보수자가 필요로 하는 C 툴체인 정보를 출력합니다.

## 연습 문제

1. V를 소스에서 설치하고 `v version`을 실행한 뒤, `v up`을 실행하고 다시 `v version`을 실행해 보세요.
2. `sudo ./v symlink`(Windows에서는 `v symlink`)를 실행하고 셸을 재시작한 뒤, 홈 디렉터리에서 `v`가 동작하는지 확인하세요.
3. 예제 중 하나인 `v examples/word_counter/word_counter.v`를 빌드하고 샘플 파일에 대해 실행해 보세요.
