# Strings

Ein V-String ist eine unveränderliche Bytesequenz, die UTF-8-Text enthalten soll. Unveränderlich heißt, Sie bearbeiten einen String nie an Ort und Stelle: Sie schneiden ihn, Sie bauen einen neuen oder Sie verwenden einen Builder. UTF-8 heißt, Byte-Anzahl und Zeichen-Anzahl sind nicht dasselbe - ein Unterschied, zu dem diese Seite immer wieder zurückkehrt.

## Die Grundlagen

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Drei Dinge fallen auf:

- `.len` ist die Anzahl der **Bytes**, nicht der Zeichen.
- `s[0]` ist ein `u8`-Byte, kein Ein-Zeichen-String.
- Slicing verwendet dieselbe Bereichssyntax wie Arrays, wobei `#` Indizes vom Ende erlaubt: `s#[-3..]` sind die letzten drei Bytes, `s#[..-3]` lässt die letzten drei weg.

Strings lassen sich mit `+` verketten, mit den üblichen Operatoren vergleichen und mit `${}` interpolieren:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` nimmt jeden Ausdruck, auch ein weiteres String-Literal, und ist die lesbare Alternative dazu, Stücke mit `+` zusammenzukleben.

### Bytes versus Runes

`'héllo'` sieht aus wie fünf Zeichen, aber `é` ist in UTF-8 zwei Bytes:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` dekodiert den Text zu `[]rune`, seine Länge ist also die Zeichenanzahl. `to_upper()` ist ebenfalls rune-bewusst. Indizierung und Slicing nicht: Sie arbeiten auf rohen Bytes und teilen ein Mehrbyte-Zeichen bereitwillig, wenn Sie ihnen die falsche Grenze geben.

### Häufige Methoden

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` gibt ein Optional zurück, es wird also mit `or` verwendet (oder mit `if` geprüft). `join` ist eine Methode auf `[]string`, nicht auf Strings. `reverse()` kehrt Bytes um - gut für ASCII, falsch für Text mit Mehrbyte-Zeichen.

### Escapes, Raw-Strings, mehrzeilige Strings

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

Strings in einfachen Anführungszeichen verarbeiten Escapes (`\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN`). Ein führendes `r` macht einen Raw-String, in dem Backslashes wörtlich sind. Ein String-Literal darf sich über Zeilen erstrecken; der Zeilenumbruch ist Teil des Strings.

### Konvertieren

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

Die Konvertierung ist eine Methode auf dem String, und ein String, der nicht parst, liefert den Nullwert (`0`, `false`, `0.0`) statt eines Fehlers. Prüfen Sie die Eingabe zuerst, wenn ein schlechter Wert abgelehnt werden muss.

## Strings bauen

Wiederholtes `s += piece` funktioniert, aber ein Builder ist das vorgesehene Werkzeug, um einen String in einer Schleife zusammenzusetzen:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` ist ein wachsender Byte-Puffer mit `write_string`, `write_u8`, `write_rune` und Verwandten; `str()` erzeugt den fertigen String. Die Anfangsgröße ist nur ein Hinweis.

## Tiefer gehen

- **Strings sind unveränderlich.** `s[0] = \`x\`` wird zweimal abgelehnt: `s` ist unveränderlich, und `cannot assign to s[i] since V strings are immutable`. Um Text zu ändern, bauen Sie einen neuen String - ein Slice, `replace` oder einen Builder.
- **Ein Slice ist eine Sicht auf denselben Text.** `s[1..3]` ändert `s` nicht, und beide Werte bleiben gültig: Weil nichts einen String an Ort und Stelle ändern kann, ist das Teilen zwischen Variablen immer sicher.
- **Slicing validiert UTF-8 nicht.** `'é'[0..1]` ist ein Byte eines Zwei-Byte-Zeichens: Es kompiliert, gibt Müll aus und hinterlässt einen ungültigen String. Slicen Sie an Rune-Grenzen, wenn der Text zählt.
- **`#` klemmt auch String-Slices.** `s#[..-3]` auf einem kurzen String gibt einen leeren String zurück statt zu paniken, genau wie bei Arrays.
- **Rune-Literale verwenden Backticks.** `` `a` `` ist ein `rune`; `'a'` ist ein String. Vergleiche wie `for c in s.runes() { if c == `x` { ... } }` mischen beides.
- **`byte` ist weg.** Älterer V-Code sagt `byte`; aktuelles V verwendet `u8`, was `s[i]` zurückgibt.
- **`split` behält leere Felder.** `'a,,b'.split(',')` hat drei Elemente, auch das leere. Verwenden Sie `split_any` oder filtern Sie, wenn Sie „Leere überspringen" meinen.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `s.len` als Zeichenanzahl behandeln | Falsche Anzahl bei Nicht-ASCII-Text | `s.runes().len` |
| `s[i]` als Zeichen behandeln | Sie bekommen ein `u8` | `s.runes()` verwenden oder die Bytes eines Rune slicen |
| `s[0] = \`x\`` | `V strings are immutable` | Einen neuen String bauen |
| `.reverse()` auf Unicode-Text | Kaputte UTF-8-Ausgabe | `s.runes()` umkehren und verbinden |
| Mitten in einem Rune slicen | Ungültiges UTF-8, Müllausgabe | An Rune-Grenzen slicen |
| `index()` als int verwenden | Es ist ein Optional | `s.index(x) or { -1 }` |
| Eine Zahl zu einem String addieren | `cannot use int literal as string` | Interpolieren: `'${n}'` |
| Ohne Prüfung parsen | Ungültige Eingabe wird `0` / `false` | Validieren oder `strconv` verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `'text'`, `r'raw'` | Interpretiertes / rohes Literal |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Escapes |
| `` `a` `` | Rune-Literal |
| `s.len` | Byte-Länge |
| `s[i]` | Byte an `i` (`u8`) |
| `s[a..b]`, `s#[-3..]` | Byte-Slice, mit Form vom Ende |
| `s + t`, `s += t` | Verkettung |
| `'${expr}'` | Interpolation |
| `s.runes()`, `s.bytes()` | `[]rune` / `[]u8`-Sichten |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Prüfungen |
| `s.index(t)`, `s.last_index(t)` | Optionale Positionen |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | Aufteilen |
| `s.trim_space()`, `s.trim(cutset)` | Trimmen |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Groß-/Kleinschreibung |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Ersetzen |
| `s.repeat(n)`, `s.reverse()` | Wiederholung / Byte-Umkehrung |
| `s.int()`, `s.f64()`, `s.bool()` | Konvertierung zu null bei Fehler |
| `[]string.join(sep)` | Ein Array von Strings verbinden |

## Übungen

1. Geben Sie die Anzahl der Zeichen und die Anzahl der Bytes in Ihrem Namen aus und erklären Sie den Unterschied.
2. Schreiben Sie eine Funktion, die einen String für Unicode-Text korrekt umkehrt.
3. Verwenden Sie `strings.Builder`, um den kommagetrennten String `1,2,3,4,5` aus einer Schleife zu bauen.

## Weiter

[Kapitel 9: Fehlerbehandlung](ch09-error-handling.md)
