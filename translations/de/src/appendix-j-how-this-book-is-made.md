# Anhang J: Wie dieses Buch gemacht wird

Dieser Anhang ist für Leser, die wissen möchten, was hinter dem Buch steckt -
wie die Seiten, die Sie lesen, gebaut, getestet und übersetzt werden. Um V zu
lernen, brauchen Sie ihn nicht.

## Der Quelltext

Das Buch ist Markdown und liegt in einem Repository,
[`metif12/v-book`](https://github.com/metif12/v-book):

| Verzeichnis | Was dort liegt |
|---|---|
| `src/` | Das englische Buch: eine Markdown-Datei pro Seite, plus `SUMMARY.md` |
| `listings/` | Längere V-Beispiele, nach Kapitel geordnet |
| `translations/<code>/src/` | Ein gespiegelter Baum pro Sprache |
| `site/` | Der Site-Generator, geschrieben in V |
| `static/` | CSS, JavaScript, Schriften, Icons und die Offline-Shell |
| `tools/` | Der Code-Tester und der Strukturprüfer |

`SUMMARY.md` ist das Inhaltsverzeichnis *und* die Build-Eingabe: Eine Seite, die
dort nicht aufgeführt ist, wird nicht veröffentlicht. Jede Übersetzung hat ihre
eigene `SUMMARY.md`, sodass eine Sprache Seite für Seite hinter dem Englischen
zurückliegen kann.

## Der Site-Builder

Die Website wird von V selbst erzeugt - `site/` ist ein V-Programm, das das
Web-Framework `veb` nutzt, ohne mdBook, Rust oder Node in der Toolchain. Es
rendert Markdown zu HTML, baut die linke Seitenleiste und den Suchindex für den
Browser, schreibt die Sitemap, die 404-Seite und das Web-App-Manifest und
kopiert `static/` in die Ausgabe. Englisch wird im Wurzelverzeichnis
veröffentlicht und jede Übersetzung unter ihrem eigenen Sprachverzeichnis.

Der Generator braucht **V 0.5.3+**, weil er die aktuelle
`$tmpl('file.html', data)`-API und die statische Kompression von veb nutzt.
Bauen Sie das ganze Buch mit:

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

Die Website wird über den Workflow in `.github/workflows/` auf GitHub Pages
unter [metif12.github.io/v-book](https://metif12.github.io/v-book/)
veröffentlicht.

## Code, der getestet wird

Jeder `v`-Codeblock im Buch ist ein Programm, und CI behandelt ihn als solches:

- `tools/code_check.vsh` extrahiert jeden Block, schreibt ihn in eine eigene
  temporäre `main.v` und führt ihn mit `v run` aus. Ein fehlschlagender Block
  lässt den Build fehlschlagen.
- `v no_run`-Blöcke werden mit `v -check` kompiliert, aber nicht ausgeführt.
- `v ignore`-Blöcke werden übersprungen.
- Wenn ein `output`-Fence auf einen Block folgt, muss der ausgegebene Text genau
  dazu passen. `tools/show_outputs.v` schreibt diese Fences und behält die
  Ausgabe nur, wenn ein Block zweimal dasselbe ausgibt, sodass Zeit,
  Map-Reihenfolge und Adressen nie im Buch landen.
- `tools/validate.vsh` prüft die Struktur: jeder SUMMARY-Link existiert, jede
  Seite ist erreichbar, und jede Übersetzung hat dieselben Seiten wie das
  Englische.

Der GitHub-Actions-Workflow führt den Code-Tester aus, prüft den Site-Builder
mit `v -check site`, baut die Website und führt den Validator aus.

## Übersetzungen

Die englische Quelle ist maßgeblich; `translations/<code>/src/` spiegelt sie für
jede Sprache, und Prosa wird übersetzt, während jeder Codeblock exakt wie im
Englischen bleibt - der Tester führt dieselben Programme in jeder Sprache aus.
Die Bäume für `ar`, `fa` und `ur` sind von rechts nach links geschrieben, was
die Shell der Website mit `dir` und den RTL-Regeln in `book.css` behandelt.

Siehe [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md)
dafür, wie Sie eine Übersetzung beitragen.

## Mitwirken

Issues, Korrekturen und Pull Requests sind willkommen bei
[`metif12/v-book`](https://github.com/metif12/v-book). Wenn Sie einen Fehler in
einem Beispiel finden, ist der Compiler die letzte Instanz - führen Sie das
Beispiel aus und vergleichen Sie.
