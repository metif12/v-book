# Formatieren mit v fmt

Formatierung ist kein Stil mehr, sobald ein Werkzeug sie erzwingt. `v fmt` schreibt eine V-Datei in die kanonische Form um, und die V-Toolchain erwartet, dass jede Datei diese Form hat: Compiler, `v vet` und die Standardbibliothek sind sich darin einig.

## Ausführen

`v fmt` liest eine Datei oder ein Verzeichnis und schreibt den formatierten Quellcode auf die Standardausgabe. Um die Dateien zu ändern, übergeben Sie `-w`:

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

Um zu prüfen, ohne etwas anzufassen - die Form, die ein CI-Job will - verwenden Sie `-verify` oder das schnellere `-c`:

```bash
v fmt -verify .
```

Die Dokumentation empfiehlt, den Editor so einzurichten, dass `v fmt -w` bei jedem Speichern läuft. Ein Lauf ist günstig, meist unter 30 Millisekunden, es gibt also nichts abzuwarten.

## Was es korrigiert

Tabs zum Einrücken, Leerzeichen um binäre Operatoren, ein Leerzeichen nach einem Komma und eine Leerzeile zwischen Deklarationen. Eine Datei, die die Prüfung nicht besteht, ist eine Datei, die jemand anders nicht lesen kann:

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## Der Stil, den V erzwingt

- Einrückung ist ein Tab.
- Die Feldausrichtung überlässt man `v fmt`: aufeinanderfolgende Zeilen desselben Structs werden ausgerichtet.
- Eine kurze Funktion darf ihre Klammer in derselben Zeile behalten, solange der ganze Rumpf eine Anweisung ist, die in 100 Spalten passt:
  `fn add(a int, b int) int { return a + b }`.
- String-Literale dürfen einfache oder doppelte Anführungszeichen verwenden; ein String mit einem einfachen Anführungszeichen darin verwendet doppelte.
- Importe werden gruppiert: zuerst die Standardbibliothek, dann Drittanbieter.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

Ein Block, der nie angefasst werden soll - eine von Hand gesetzte Tabelle, ein String mit beabsichtigter Leerraumverteilung - wird in Kommentare gehüllt:

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` ist ein eigener Befehl: Er meldet verdächtige Konstrukte - eine verdeckte Variable, ein unbenutztes Ergebnis - und es geht ihm um Korrektheit statt um Form.

## v vet

`v vet` führt die statischen Prüfungen des Compilers über eine Datei oder ein Verzeichnis aus:

```bash
v vet .
```

`v vet` ist die Prüfung vor `v test`, weil sie die Fehlerklasse abfängt, die ein Compiler ignorieren darf.

## Editor-Integration

Die meisten Editoren formatieren beim Speichern mit einer einzigen Einstellung; die Einstellung, nach der Sie suchen, ist `v fmt -w`. Die Regel, auf die es ankommt, ist überall dieselbe: nie von Hand formatieren, und vor einem Pull Request `v fmt -verify .` ausführen.

## Übungen

1. Nehmen Sie eine Datei mit gemischten Tabs und Leerzeichen, führen Sie `v fmt -w` darauf aus und dann `git diff` auf das Ergebnis.
2. Führen Sie `v fmt -verify .` in Ihrem eigenen Projekt aus und notieren Sie die Ausgabe.
3. Hüllen Sie einen Block in `// vfmt off` und `// vfmt on`, führen Sie `v fmt -w` aus und bestätigen Sie, dass der Block seine Form behalten hat.
4. Führen Sie `v vet` auf eine Datei mit einer unbenutzten Variable aus und lesen Sie, was es meldet.
