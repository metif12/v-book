# Appendix F: Translations

This book is available in 16 languages. The English source is canonical: every
other language is a tree of Markdown that mirrors `src/` and is built from the
same table of contents.

| Code | Language | Direction | State |
|------|----------|-----------|-------|
| en | English | LTR | Canonical |
| de | Deutsch | LTR | Behind the English edition |
| es | Español | LTR | Behind the English edition |
| fr | Français | LTR | Behind the English edition |
| zh | 简体中文 | LTR | Behind the English edition |
| ru | Русский | LTR | Behind the English edition |
| ja | 日本語 | LTR | Behind the English edition |
| ko | 한국어 | LTR | Behind the English edition |
| pt | Português | LTR | Behind the English edition |
| it | Italiano | LTR | Behind the English edition |
| ar | العربية | RTL | Behind the English edition |
| fa | فارسی | RTL | Behind the English edition |
| hi | हिन्दी | LTR | Behind the English edition |
| bn | বাংলা | LTR | Behind the English edition |
| ur | اردو | RTL | Behind the English edition |
| id | Bahasa Indonesia | LTR | Behind the English edition |
| tr | Türkçe | LTR | Behind the English edition |

The three right-to-left languages are the ones to watch when changing the
site's shell: `book.css` carries the RTL rules, and the page's `dir` attribute
is what switches the sidebar, the pager and the reading column.

## What "behind" means

Every locale has all the pages, but they were translated from an earlier
edition. The current English has roughly 430 V code blocks; each translation
has about 166. A translation that describes an older edition is still useful,
but its prose can disagree with the code shown next to it.

Two rules make an update safe:

- **Never translate code.** A V block is copied from English unchanged,
  including its fence (`v`, `v ignore`, `v no_run`) and any `output` fence
  under it.
- **Translate only the prose around it.** Headings, paragraphs, tables and
  link text - the code carries the meaning itself.

## Building one language

Each language is a directory of the same shape:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` drives the build: a page that is not in it is not in that
language's site. `tools/validate.vsh` checks that every translation lists every
page the English source lists, and reports the ones that do not.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Updating a page

1. Read the English page and the existing translation side by side.
2. Copy every code fence from English exactly as it is, `output` fences included.
3. Translate the prose around them.
4. Run `v run tools/code_check.vsh translations/<code>/src` to prove the code and its shown output still agree.
5. Build with `v run site` and read the page in your language.

## Contributing

See [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) for the workflow and
how to add a new locale.
