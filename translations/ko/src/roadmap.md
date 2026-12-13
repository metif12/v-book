# The V Roadmap

첫 `println`에서 다른 사람에게 보여 줄 프로그램까지, 이 책을 관통하는 경로입니다.
각 단계는 그것을 가르치는 장을 알려 주므로, 로드맵과 책을 함께 읽을 수 있습니다.

## V 개발자가 만드는 것

V는 유지보수 가능한 소프트웨어를 위한 정적 타입 컴파일 언어이며, 프로그램이 필요로 하는 대부분을 커버하는 표준 라이브러리를 갖추고 있습니다. C로 컴파일되므로 바이너리는 C만큼 빠르고 설치할 런타임이 없습니다. 개발자들은 V를 명령줄 도구, 웹 서비스, 크로스 플랫폼 유틸리티, 그리고 C와 대화해야 하는 소프트웨어 — 드라이버, 커널, 그래픽스, 임베디드 — 에 사용합니다.

하는 일은 대부분 여느 컴파일 언어와 같습니다: 코드를 쓰고, 구조를 단순하게 유지하고, 테스트하고, 프로파일링하고, 바이너리 하나를 배포합니다. V에서 달라지는 것은 의도와 기계어 사이에 끼어 있는 것이 얼마나 적은가입니다.

## 경로

단계를 순서대로 진행하세요. 각 단계는 실행해 볼 수 있는 무언가로 끝납니다.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## 트랙 고르기

위 단계는 모든 V 프로그램에 공통입니다. 그다음에 무엇을 만들지는 V를 어디에 쓰고 싶은지에 달려 있고, 각 트랙은 책의 서로 다른 부분을 재사용합니다.

| 트랙 | 필요한 것 | 이 책의 어디 |
|-------|---------------|--------------------|
| CLI 도구 | `os` 모듈, 인자, 종료 코드, 테스트 | [I/O 프로젝트](ch12-io-project.md), [테스팅](ch11-testing.md) |
| 웹 서비스 | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| 시스템과 저수준 | 메모리, unsafe, C 인터롭 | [C 인터롭](ch16-c-interop.md), [메모리 관리](ch18-memory-management.md) |
| 그래픽스와 게임 | `gg`, `sokol`, UI 모듈 | [고급 기능](ch17-advanced-features.md) |
| 스크립트와 자동화 | `.vsh`, `os.exec`, `os.system` | [도구](ch19-tooling.md) |
| 컴파일러와 메타프로그래밍 | comptime `$for`, `$if`, 리플렉션 | [고급 기능](ch17-advanced-features.md), [제네릭](ch10-generics.md) |

## 난이도 순 프로젝트

1. **단어 카운터** — 파일을 넣으면 표가 나옵니다. Stage 3.
2. **veb와 SQLite로 만든 JSON API** — 라우트, 영속성, 에러 처리.
   Stage 3.
3. **정적 사이트 생성기** — Markdown을 넣으면 HTML이 나오고, 그 주위에 CLI가 있습니다. 이 책이 바로 그런 프로젝트입니다.
4. **채팅 서버** — 고루틴, 채널, 포트 하나.
5. **벤치마크 하네스** — 스톱워치, `v -profile`, 그리고 사람에게 보여 줄 보고서. Stage 4.

## 자주 묻는 질문

**V는 실무에서 쓰이나요?** V는 아직 1.0 이전이고 언어는 안정적이지만, 1.0 동결 전까지는 여전히 호환성을 깨는 변경이 일어나며, 표준 라이브러리는 동결 이후에도 호환성을 깨지 않고 커집니다. 버전에 의존한다면 버전을 고정하고, 변경 로그를 읽을 각오를 하세요.

**V가 실제로 잘하는 것은 무엇인가요?** 작은 바이너리로 나오는 빠른 프로그램, 읽기 좋은 상태로 유지되는 코드, 그리고 C 호출입니다. 프로젝트가 명령줄 도구나 서비스, 또는 기존 C 라이브러리와 대화해야 하는 기계 장치라면 V가 가장 빛나는 곳입니다.

**V를 <thing>에 써도 되나요?** V로 작성된 veb 앱, 터미널 UI, 그래픽스 프로그램, 운영체제 구성 요소가 있습니다. 아직 없는 것은 깊은 패키지 생태계입니다: 표준 라이브러리가 많은 것을 커버하고 VPM은 작으므로, 원래 설치했을 코드에 쓸 시간을 미리 확보하세요.

**이 책은 얼마나 걸리나요?** V 문서는 주말에 읽도록 설계되었습니다; 이 책은 더 나아가 더 많은 예제와 그 뒤의 이유를 다룹니다. 모든 장을 읽고 실행하는 것은 몇 시간이 아니라 몇 번의 저녁 작업입니다.
