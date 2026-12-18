# 부록 J: 이 책은 어떻게 만들어지는가

이 부록은 이 책 뒤에 무엇이 있는지 - 여러분이 읽고 있는 페이지가 어떻게 만들어지고, 테스트되고, 번역되는지 - 알고 싶은 독자를 위한 것입니다. V를 배우는 데는 필요하지 않습니다.

## 소스

이 책은 Markdown이고, 하나의 저장소인 [`metif12/v-book`](https://github.com/metif12/v-book)에 보관됩니다:

| 디렉터리 | 무엇이 있는가 |
|---|---|
| `src/` | 영어판 책: 페이지마다 Markdown 파일 하나, 그리고 `SUMMARY.md` |
| `listings/` | 장별로 정리된 더 긴 V 예제들 |
| `translations/<code>/src/` | 언어마다 하나씩, 영어판을 그대로 비춘 트리 |
| `site/` | V로 작성된 사이트 생성기 |
| `static/` | CSS, JavaScript, 폰트, 아이콘, 오프라인 셸 |
| `tools/` | 코드 테스터와 구조 검사기 |

`SUMMARY.md`는 목차이자 *빌드 입력*입니다: 거기에 나열되지 않은 페이지는 출판되지 않습니다. 번역마다 자기만의 `SUMMARY.md`가 있으므로, 한 언어는 페이지 단위로 영어판보다 뒤처질 수 있습니다.

## 사이트 빌더

사이트는 V 자체가 생성합니다 - `site/`는 `veb` 웹 프레임워크를 쓰는 V 프로그램이고, 툴체인에 mdBook도 Rust도 Node도 없습니다. Markdown을 HTML로 렌더링하고, 왼쪽 사이드바와 브라우저 안 검색 색인을 만들고, 사이트맵, 404 페이지, 웹 앱 매니페스트를 쓰고, `static/`을 출력물로 복사합니다. 영어판은 루트에, 각 번역은 자기 언어 디렉터리 아래에 출판됩니다.

생성기는 **V 0.5.3+**가 필요합니다. 현재의 `$tmpl('file.html', data)` API와 veb의 정적 압축을 사용하기 때문입니다. 책 전체를 빌드하려면:

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

사이트는 `.github/workflows/`의 워크플로를 통해 [metif12.github.io/v-book](https://metif12.github.io/v-book/)의 GitHub Pages로 배포됩니다.

## 테스트되는 코드

책의 모든 `v` 코드 블록은 프로그램이고, CI는 그것을 프로그램으로 다룹니다:

- `tools/code_check.vsh`가 각 블록을 추출해 자기만의 임시 `main.v`에 쓰고, `v run`으로 실행합니다. 실패하는 블록은 빌드를 실패시킵니다.
- `v no_run` 블록은 `v -check`로 컴파일되지만 실행되지는 않습니다.
- `v ignore` 블록은 건너뜁니다.
- 블록 뒤에 `output` 펜스가 오면, 출력된 텍스트가 그것과 정확히 일치해야 합니다. `tools/show_outputs.v`가 그 펜스를 작성하며, 블록이 같은 것을 두 번 출력할 때만 출력을 남기므로, 시간, 맵 순서, 주소는 결코 책에 들어가지 않습니다.
- `tools/validate.vsh`는 구조를 검사합니다: 모든 SUMMARY 링크가 존재하고, 모든 페이지에 도달할 수 있으며, 모든 번역이 영어판과 같은 페이지를 가지는지.

GitHub Actions 워크플로는 코드 테스터를 실행하고, `v -check site`로 사이트 빌더를 검사하고, 사이트를 빌드하고, 검사기를 실행합니다.

## 번역

영어 원본이 기준입니다; `translations/<code>/src/`가 언어마다 그것을 그대로 비추고, 산문은 번역되지만 모든 코드 블록은 영어판 그대로 유지됩니다 - 테스터는 모든 언어에서 같은 프로그램을 실행합니다. `ar`, `fa`, `ur` 트리는 오른쪽에서 왼쪽으로 쓰며, 사이트 셸은 `dir`과 `book.css`의 RTL 규칙으로 이를 처리합니다.

번역 기여 방법은 [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md)를 참조하세요.

## 기여하기

이슈, 수정, 풀 리퀘스트는 [`metif12/v-book`](https://github.com/metif12/v-book)에서 환영합니다. 예제에서 실수를 찾았다면 컴파일러가 최종 권위입니다 - 예제를 실행해 비교해 보세요.
