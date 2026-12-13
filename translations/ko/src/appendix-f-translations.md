# 부록 F: 번역

이 책은 16개 언어로 제공됩니다. 영어 원본이 기준입니다: 다른 모든 언어는 `src/`를 그대로 비추는 Markdown 트리이며, 같은 목차로 빌드됩니다.

| 코드 | 언어 | 방향 | 상태 |
|------|----------|-----------|-------|
| en | English | LTR | 기준 |
| de | Deutsch | LTR | 영어판보다 뒤처짐 |
| es | Español | LTR | 영어판보다 뒤처짐 |
| fr | Français | LTR | 영어판보다 뒤처짐 |
| zh | 简体中文 | LTR | 영어판보다 뒤처짐 |
| ru | Русский | LTR | 영어판보다 뒤처짐 |
| ja | 日本語 | LTR | 영어판보다 뒤처짐 |
| ko | 한국어 | LTR | 영어판보다 뒤처짐 |
| pt | Português | LTR | 영어판보다 뒤처짐 |
| it | Italiano | LTR | 영어판보다 뒤처짐 |
| ar | العربية | RTL | 영어판보다 뒤처짐 |
| fa | فارسی | RTL | 영어판보다 뒤처짐 |
| hi | हिन्दी | LTR | 영어판보다 뒤처짐 |
| bn | বাংলা | LTR | 영어판보다 뒤처짐 |
| ur | اردو | RTL | 영어판보다 뒤처짐 |
| id | Bahasa Indonesia | LTR | 영어판보다 뒤처짐 |
| tr | Türkçe | LTR | 영어판보다 뒤처짐 |

사이트 셸을 바꿀 때 주의할 것은 오른쪽에서 왼쪽으로 쓰는 세 언어입니다: `book.css`가 RTL 규칙을 담고 있고, 페이지의 `dir` 속성이 사이드바, 페이지 이동, 읽기 열을 전환합니다.

## "뒤처짐"의 의미

모든 로케일에는 모든 페이지가 있지만, 이전 판에서 번역되었습니다. 현재 영어판에는 대략 430개의 V 코드 블록이 있고, 각 번역에는 약 166개가 있습니다. 이전 판을 설명하는 번역도 여전히 유용하지만, 그 글이 옆에 보이는 코드와 어긋날 수 있습니다.

업데이트를 안전하게 만드는 두 가지 규칙:

- **코드를 절대 번역하지 마세요.** V 블록은 펜스(`v`, `v ignore`, `v no_run`)와 아래의 `output` 펜스까지 포함해 영어에서 그대로 복사합니다.
- **주변의 글만 번역하세요.** 제목, 단락, 표, 링크 텍스트 - 코드는 의미를 스스로 담고 있습니다.

## 한 언어 빌드하기

각 언어는 같은 모양의 디렉터리입니다:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md`가 빌드를 이끕니다: 거기에 없는 페이지는 그 언어의 사이트에도 없습니다. `tools/validate.vsh`는 모든 번역이 영어 소스가 나열하는 모든 페이지를 나열하는지 검사하고, 그렇지 않은 것을 보고합니다.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## 페이지 업데이트하기

1. 영어 페이지와 기존 번역을 나란히 읽으세요.
2. 모든 코드 펜스를 `output` 펜스까지 포함해 영어에서 그대로 복사하세요.
3. 그 주변의 글을 번역하세요.
4. `v run tools/code_check.vsh translations/<code>/src`를 실행해 코드와 표시된 출력이 여전히 일치함을 증명하세요.
5. `v run site`로 빌드하고 여러분의 언어로 페이지를 읽어 보세요.

## 기여하기

워크플로와 새 로케일 추가 방법은 [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md)를 참조하세요.
