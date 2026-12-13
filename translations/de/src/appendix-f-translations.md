# Anhang F: Übersetzungen

Dieses Buch ist in 16 Sprachen verfügbar. Die englische Quelle ist maßgeblich: Jede andere Sprache ist ein Markdown-Baum, der `src/` spiegelt und aus demselben Inhaltsverzeichnis gebaut wird.

| Code | Sprache | Richtung | Stand |
|------|----------|-----------|-------|
| en | English | LTR | Kanonisch |
| de | Deutsch | LTR | Hinter der englischen Ausgabe |
| es | Español | LTR | Hinter der englischen Ausgabe |
| fr | Français | LTR | Hinter der englischen Ausgabe |
| zh | 简体中文 | LTR | Hinter der englischen Ausgabe |
| ru | Русский | LTR | Hinter der englischen Ausgabe |
| ja | 日本語 | LTR | Hinter der englischen Ausgabe |
| ko | 한국어 | LTR | Hinter der englischen Ausgabe |
| pt | Português | LTR | Hinter der englischen Ausgabe |
| it | Italiano | LTR | Hinter der englischen Ausgabe |
| ar | العربية | RTL | Hinter der englischen Ausgabe |
| fa | فارسی | RTL | Hinter der englischen Ausgabe |
| hi | हिन्दी | LTR | Hinter der englischen Ausgabe |
| bn | বাংলা | LTR | Hinter der englischen Ausgabe |
| ur | اردو | RTL | Hinter der englischen Ausgabe |
| id | Bahasa Indonesia | LTR | Hinter der englischen Ausgabe |
| tr | Türkçe | LTR | Hinter der englischen Ausgabe |

Die drei Rechts-nach-links-Sprachen sind die, auf die man beim Ändern der Shell der Site achten muss: `book.css` trägt die RTL-Regeln, und das `dir`-Attribut der Seite ist es, das Sidebar, Pager und Lesespalte umschaltet.

## Was „hinter" bedeutet

Jede Locale hat alle Seiten, aber sie wurden aus einer früheren Ausgabe übersetzt. Das aktuelle Englisch hat ungefähr 430 V-Codeblöcke; jede Übersetzung hat etwa 166. Eine Übersetzung, die eine ältere Ausgabe beschreibt, ist noch nützlich, aber ihr Text kann dem Code widersprechen, der daneben gezeigt wird.

Zwei Regeln machen ein Update sicher:

- **Übersetzen Sie nie Code.** Ein V-Block wird unverändert aus dem Englischen kopiert, einschließlich seines Fence (`v`, `v ignore`, `v no_run`) und jedes `output`-Fence darunter.
- **Übersetzen Sie nur den Text drumherum.** Überschriften, Absätze, Tabellen und Linktext - der Code trägt die Bedeutung selbst.

## Eine Sprache bauen

Jede Sprache ist ein Verzeichnis derselben Form:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` treibt den Build: Eine Seite, die nicht darin steht, ist nicht auf der Site dieser Sprache. `tools/validate.vsh` prüft, dass jede Übersetzung jede Seite auflistet, die die englische Quelle auflistet, und meldet die, die es nicht tun.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Eine Seite aktualisieren

1. Lesen Sie die englische Seite und die vorhandene Übersetzung nebeneinander.
2. Kopieren Sie jedes Codefence aus dem Englischen exakt so, wie es ist, `output`-Fences eingeschlossen.
3. Übersetzen Sie den Text drumherum.
4. Führen Sie `v run tools/code_check.vsh translations/<code>/src` aus, um zu beweisen, dass der Code und seine gezeigte Ausgabe noch übereinstimmen.
5. Bauen Sie mit `v run site` und lesen Sie die Seite in Ihrer Sprache.

## Mitwirken

Siehe [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) für den Ablauf und wie Sie eine neue Locale hinzufügen.
