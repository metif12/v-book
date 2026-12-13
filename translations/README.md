# Translations

Translated editions of the book. The English source in `src/` is canonical:
each locale mirrors it under `translations/<code>/src/` and is built by the
same site generator.

## Available translations

| Code | Language | Direction |
|------|----------|-----------|
| zh | 简体中文 | LTR |
| hi | हिन्दी | LTR |
| es | Español | LTR |
| fa | فارسی | RTL |
| ar | العربية | RTL |
| fr | Français | LTR |
| bn | বাংলা | LTR |
| pt | Português | LTR |
| ru | Русский | LTR |
| ur | اردو | RTL |
| id | Bahasa Indonesia | LTR |
| de | Deutsch | LTR |
| ja | 日本語 | LTR |
| ko | 한국어 | LTR |
| tr | Türkçe | LTR |

Every locale has all the pages, but they were translated from an earlier
edition of the book - see [Appendix F](../src/appendix-f-translations.md) for
what that means and how to update a page.

## Layout

```
translations/
└── zh/
    └── src/
        ├── SUMMARY.md
        ├── ch00-introduction.md
        └── ...
```

There is no per-locale config file: the site builder reads each locale's
`src/SUMMARY.md`, and a page that is not in it is not in that language's site.

## Adding a locale

```bash
v run scripts/new_locale.vsh <code> <english-name> <native-name> [--rtl]
```

The script copies the English pages into `translations/<code>/src/`. Then:

1. Translate `translations/<code>/src/SUMMARY.md`.
2. Translate the chapters progressively.
3. Add the locale to the locales list in `site/site.v` (with `dir: 'rtl'` for a
   right-to-left language).
4. Build and check: `v run site`.

## Rules

- **Never translate code.** Copy every code fence exactly as it is in English,
  including its fence (`v`, `v ignore`, `v no_run`) and any `output` fence under it.
- Translate prose, headings, tables and link text only.
- Keep the same file names and structure as `src/`.
- Use `v ignore` for pseudocode and `v no_run` for examples that would block.

## Building and checking

```bash
v run site                                     # build every language into dist/
v run tools/validate.vsh                        # every locale lists every page
v run tools/code_check.vsh translations/zh/src  # compile one language's code blocks
```

## Right-to-left languages

`ar`, `fa` and `ur` are right-to-left. The `dir` field of the locale in
`site/site.v` sets the page's `dir` attribute, and `static/book.css` carries the
RTL rules for the shell, the sidebar and the pager.
