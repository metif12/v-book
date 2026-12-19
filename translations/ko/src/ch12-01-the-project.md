# The Project

```
wordcount/
  v.mod
  main.v
```

이 정도 크기의 도구에는 파일 하나로 충분합니다. `main.v`가 세는 로직, 인자 파서, `fn main`을 담고, 테스트 파일은 나중에 옆에 놓입니다.

## 프로젝트 설정

`v init`은 모듈 파일과 hello-world `main.v`를 만듭니다:

```bash
mkdir wordcount
cd wordcount
v init
```

프로젝트 이름이 담긴 `v.mod`와, `Hello World!`를 출력하는 `main.v`를 씁니다. 이제부터 `main.v`를 우리 코드로 바꾸고 `v run .`으로 실행합니다.
