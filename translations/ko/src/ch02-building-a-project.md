# Chapter 2: 프로젝트 구성하기

프로그램은 파일 하나가 아닙니다. V 프로젝트에는 폴더 구조, 매니페스트, 포매터, 테스트가 있고 - `v`가 이 네 가지를 모두 제공합니다. 이 장은 이후의 모든 프로젝트에서 사용하게 될 워크플로를 준비합니다.

## 배우게 될 것

- [프로젝트 구조](ch02-01-project-structure.md) - 폴더, 모듈, 진입점.
- [v.mod](ch02-02-vmod.md) - 프로젝트 매니페스트와 의존성.
- [v fmt로 포맷팅하기](ch02-03-formatting.md) - 도구가 작성하는 단 하나의 표준 스타일.
- [v test로 테스트하기](ch02-04-testing.md) - 명령 하나로 실행되는 테스트.

## 맛보기

`v init`은 현재 디렉터리에 프로젝트 뼈대를 만듭니다. 생성되는 `main.v`는 이미 아는 그 프로그램입니다:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

이어서 이 장의 네 가지 명령입니다:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## 이 장을 읽는 방법

- **V가 처음이라면:** 네 페이지를 순서대로 따르세요 - 서로를 기반으로 쌓여 있습니다.
- **다른 언어에서 왔다면:** 흥미로운 차이는 V의 "디렉터리당 하나의 모듈" 규칙과 `v.mod` 말고는 패키지 관리자 파일이 없다는 점입니다.
- **새 프로젝트를 준비 중이라면:** [프로젝트 구조](ch02-01-project-structure.md)와 [v.mod](ch02-02-vmod.md)의 참조 표만 있으면 충분합니다.

## 요약

이제 스스로 실행되고, 포맷되고, 테스트되는 프로젝트를 갖게 됩니다. 다음 장은 언어 그 자체입니다.

## 다음

[Chapter 3: 공통 개념](ch03-common-concepts.md)
