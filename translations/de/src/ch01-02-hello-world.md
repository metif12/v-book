# Hallo, Welt!

Das erste Programm, mit dem jedes Buch beginnt:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

Speichern Sie es als `hello.v` und führen Sie es aus:

```bash
v run hello.v
```

## Woraus das Programm besteht

- `fn main()` - der Einstiegspunkt. Jede ausführbare Datei hat genau eine `main`-Funktion; V beginnt dort und hört auf, wenn sie zurückkehrt.
- `println(...)` - eine eingebaute Funktion, die ihr Argument und einen Zeilenumbruch ausgibt.
- `'Hello, World!'` - ein String-Literal. V-Strings werden in einfache Anführungszeichen geschrieben.

## Anders ausführen

| Befehl | Wirkung |
|---|---|
| `v run hello.v` | Im Speicher kompilieren und sofort ausführen |
| `v hello.v` | `hello.exe` (Windows) oder `hello` bauen |
| `v -o hello.exe hello.v` | Mit gewähltem Namen bauen |
| `v -o hello.c hello.v` | Bei C anhalten, den erzeugten Quellcode schreiben |

Der letzte lohnt sich einmal anzusehen: V kompiliert über C. `hello.v` wird zu C, und der C-Compiler baut die ausführbare Datei. Deshalb ist V schnell zu kompilieren und erzeugt trotzdem eine kleine native Binary.

## Ausgabe nach stderr

`println` schreibt auf die Standardausgabe; `eprintln` schreibt auf den Standardfehler, wohin Diagnosemeldungen gehören:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

Beide Zeilen erscheinen im Terminal, aber eine Shell kann sie getrennt umleiten (`program > out.txt 2> err.txt`).

## Kommentare

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## Eine kleine Variation

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` interpoliert jeden Ausdruck in einen String.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Fehlendes `fn main()` | Der Linker findet keinen Einstiegspunkt | Hinzufügen |
| `main()` ohne `fn` geschrieben | Parse-Fehler | `fn main() { ... }` |
| Unausgeglichene Klammern | Parse-Fehler, der auf die Zeile zeigt | `(` und `)` zählen |
| `v run` aus einem anderen Ordner | Die Datei wird nicht gefunden | Den Pfad angeben oder vorher `cd` |

## Übungen

1. Ändern Sie die Begrüßung und führen Sie sie mit `v run` aus.
2. Bauen Sie sie mit `v` und führen Sie die entstandene ausführbare Datei aus.
3. Schreiben Sie ein Programm, das Ihren Namen auf stdout und eine Warnung auf stderr ausgibt.

## Weiter

[Hallo, V!](ch01-03-hello-v.md)
