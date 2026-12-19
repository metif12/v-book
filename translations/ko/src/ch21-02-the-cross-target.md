# The cross Target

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
