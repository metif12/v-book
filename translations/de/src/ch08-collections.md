# Kapitel 8: Collections

Die meisten Programme bestehen überwiegend aus Collections: eine Liste von Zeilen, eine Nachschlagetabelle, ein Stück Text. V hat drei, die Sie täglich verwenden werden - Arrays, Maps und Strings - plus die Standardbibliotheksmodule, die sie erweitern. Dieses Kapitel ist der Rundgang; die nächsten drei Seiten sind die Referenz.

## Die Grundlagen

### Arrays

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Arrays sind geordnet und indizierbar. `<<` hängt an, `.len` zählt, und `#[-1]` liest vom Ende. Siehe [Arrays](ch08-01-arrays.md).

### Maps

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Maps sind Nachschlagetabellen mit Schlüsseln. Ein fehlender Schlüssel liest als Nullwert des Werttyps, `in` prüft Zugehörigkeit, und auf die Iterationsreihenfolge sollte man sich nicht verlassen. Siehe [Maps](ch08-02-maps.md).

### Strings

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

Strings sind unveränderlicher UTF-8-Text. `.len` zählt Bytes, Indizierung liefert Bytes, und Methoden geben neue Strings zurück, statt das Original zu ändern. Siehe [Strings](ch08-03-strings.md).

## Die drei Seiten

| Seite | Typ | Dafür verwenden |
|---|---|---|
| [Arrays](ch08-01-arrays.md) | `[]T`, `[N]T` | Geordnete Sequenzen, Stacks, Puffer |
| [Maps](ch08-02-maps.md) | `map[K]V` | Nachschlagen nach Schlüssel, Zählen, Gruppieren |
| [Strings](ch08-03-strings.md) | `string` | Text, Parsen, Ausgabe bauen |
| [Collections](ch08-04-by-example-collections.md) | |

## Tiefer gehen

- **Alle drei verwenden `.len`.** Es ist ein Feld am Wert, kein Methodenaufruf.
- **Arrays und Maps sind referenzartig; Strings sind unveränderlich.** Eine Array- oder Map-Variable zeigt auf geteilte Daten, Kopien brauchen also Sorgfalt (`.clone()`, wenn Sie Unabhängigkeit wollen). Ein String kann frei geteilt werden, weil niemand ihn an Ort und Stelle ändern kann.
- **Indizierung scheitert unterschiedlich.** Ein Array-Index außerhalb des Bereichs panikt; ein fehlender Map-Schlüssel liefert den Nullwert (oder panikt mit `!`); ein String-Index ist ein Byte.
- **`or` ist die Idiom für „vielleicht fehlend".** `m[k] or { default }` für Maps, `s.index(x) or { -1 }` für String-Methoden, die ein Optional zurückgeben.
- **Neueres V: `byte` ist weg.** Verwenden Sie `u8` - das ist, was die String-Indizierung liefert.
- **Neueres V: negative Indizierung ist `a#[-1]`.** Ein einfaches `a[-1]` ist ein Kompilierfehler.
- **Verlassen Sie sich nie auf Map-Reihenfolge.** Sortieren Sie die Schlüssel, wenn die Ausgabe stabil sein muss.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| Erwarten, dass `b := a` ein Array kopiert | Beide Namen teilen den Puffer | `a.clone()` |
| `for v in m` über einer Map | Kompilierfehler | `for k, v in m` |
| Eine Map ausgeben und Reihenfolge erwarten | Unbestimmte Reihenfolge | Die Schlüssel sortieren |
| `s[0]` als Zeichen behandeln | Es ist ein `u8`-Byte | `s.runes()[0]` für ein Rune |
| `s.len` als Zeichen behandeln | Bytes, nicht Runes | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Referenz

| Operation | Array | Map | String |
|---|---|---|---|
| Länge | `a.len` | `m.len` | `s.len` (Bytes) |
| Lesen | `a[i]` | `m[k]` (Null, wenn fehlend) | `s[i]` (`u8`) |
| Schreiben | `a[i] = v` | `m[k] = v` | Nicht erlaubt |
| Anhängen | `a << v` | - | `s += t` |
| Zugehörigkeit | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Iterieren | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Kopieren | `a.clone()` | `m.clone()` | Teilen ist sicher |

## Übungen

1. Zählen Sie mit einer Map, wie oft jedes Wort in einem Satz vorkommt.
2. Kehren Sie ein Array an Ort und Stelle um, ohne `reverse_in_place` zu verwenden.
3. Nehmen Sie einen String, teilen Sie ihn in Wörter und bauen Sie ihn neu, wobei jedes Wort großgeschrieben wird.

## Weiter

[Kapitel 9: Fehlerbehandlung](ch09-error-handling.md)
