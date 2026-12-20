# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON과 데이터 형식](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## 임포트

| 형태 | 임포트하는 것 |
|---|---|
| `import os` | 모듈 전체 |
| `import net.http` | 서브모듈 |
| `import os as system` | 별칭 아래 |
| `import os { input }` | 특정 심볼만 |

상수는 항상 모듈 접두사와 함께 써야 합니다 (선택적 임포트 후에도 `math.pi`).

```v
import strings

fn main() {
    mut sb := strings.new_builder(16)
    sb.write_string('hello')
    sb.write_string(', world')
    println(sb.str())
}
```
```output
hello, world
```

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.pi)
}
```
```output
4.0
3.141592653589793
```

## 코어 언어와 런타임

| 모듈 | 무엇인가 |
|---|---|
| `builtin` | 항상 사용 가능: `println`, 배열, 맵, 문자열 |
| `runtime` | 런타임 내부 |
| `arrays` | 배열 알고리즘 헬퍼 |
| `maps` | 맵 헬퍼 |
| `strings` | 문자열 빌딩과 헬퍼 |
| `strconv` | 문자열과 숫자 사이 변환 |
| `math` | 상수와 숫자 함수 |
| `time` | 날짜, 기간, 포맷팅 |
| `rand` | 난수 |
| `semver` | 시맨틱 버전 |
| `uuid` | UUID |
| `cmp` | 비교 헬퍼 |
| `bytes` | 바이트 버퍼 헬퍼 |
| `bitfield` | 비트 필드 |
| `datatypes` | 제네릭 컨테이너 (집합, 스택, 큐) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | 객체 풀 |
| `arena`, `dlmalloc` | 할당자 |
| `coroutines`, `goroutines` | 코루틴 헬퍼 |
| `eventbus` | 발행/구독 |
| `context` | 요청 컨텍스트, 데드라인, 취소 |
| `metrics`, `trace` | 관측 가능성 |
| `benchmark` | 시간 측정 |

## OS, I/O와 터미널

| 모듈 | 무엇인가 |
|---|---|
| `os` | 파일, 디렉터리, 프로세스, 환경 |
| `io` | 리더, 라이터, 버퍼 스트림 |
| `flag` | 명령줄 플래그 |
| `log` | 로깅 |
| `term` | 터미널 색상과 제어 |
| `readline` | 대화식 줄 입력 |
| `clipboard` | 시스템 클립보드 |
| `path` | 경로 조작 |
| `mime` | MIME 타입 |
| `config` | 설정 헬퍼 |
| `debug` | 디버깅 헬퍼 |
| `dl` | 동적 라이브러리 로딩 |

## 데이터 형식과 텍스트

| 모듈 | 무엇인가 |
|---|---|
| `json2` | JSON 인코딩과 디코딩 |
| `toml`, `yaml` | 설정 형식 |
| `regex` | 정규식 |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | 인코더와 디코더 |
| `hash` | 해싱 헬퍼 |
| `archive`, `compress` | 아카이브와 압축 |

## 웹, 네트워크와 데이터베이스

| 모듈 | 무엇인가 |
|---|---|
| `net.http` | HTTP 클라이언트와 서버 (HTTP/2; `-d http3`로 HTTP/3 클라이언트) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | 관련 네트워크 조각들 |
| `veb` | 이 책에서 쓰는 웹 프레임워크 |
| `fasthttp` | 저수준 HTTP 프리미티브 |
| `mcp` | Model Context Protocol (0.5.2의 새로운 기능; `v mcp`가 이를 통해 컴파일러를 제공) |
| `ratelimit` | 속도 제한 |
| `db`, `orm` | 데이터베이스 접근과 ORM |

## 암호학

| 모듈 | 무엇인가 |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | 해시 |
| `crypto.aes`, `crypto.chacha20`... | 암호 |
| `crypto.rand` | 암호학적 난수 |
| `crypto.x509` | 인증서 |

## 플랫폼과 그래픽스

| 모듈 | 무엇인가 |
|---|---|
| `js` | JS 백엔드를 위한 JavaScript API 래퍼 |
| `wasm` | WebAssembly 헬퍼 |
| `ios`, `macos` | Objective-C 없이 쓰는 Apple 플랫폼 API (0.5.2의 새로운 기능) |
| `gg` | 2D 그래픽스 |
| `sokol`, `fontstash`, `stbi` | 윈도잉, 폰트, 이미지 |
| `ncurses` | 터미널 UI |
| `simd` | 고정 크기 SIMD 벡터 타입 |

## `x` - 나머지 전부

`vlib/x/`는 V와 함께 배포되는 커뮤니티 및 실험 모듈을 담습니다. 같은 방식으로 임포트하며(`import x.foo`), 표준 모듈보다 자유롭게 바뀔 수 있습니다.

## 모듈 찾기

1. 작업으로 이 지도에서 시작하세요: 파일 → `os`, JSON → `json2`, HTTP → `net.http`.
2. 소스와 그 `*_test.v` 예제를 보려면 `vlib/<module>/`을 살펴보세요.
3. 전체 API는 `https://modules.vlang.io/`에서 확인하세요.

## 연습 문제

1. `strings` 예제를 빌더 대신 `+`로 다시 쓰고, 어느 쪽이 반복 복사를 피하는지 설명해 보세요.
2. `math`를 선택적으로 임포트하고 `sqrt(2)`를 출력해 보세요.

