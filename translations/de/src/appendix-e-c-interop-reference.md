# Anhang E: V- und C-Interop-Referenz

V kompiliert über C, daher ist das Sprechen mit C direkt: Header einbinden, Funktion deklarieren, und V erzeugt den Aufruf. Dieser Anhang ist die Schnellreferenz; die geführte Tour ist [Kapitel 16: C-Interop](ch16-c-interop.md).

Eine Konvention, der man ab Tag eins folgen sollte: Halten Sie `C.`-Aufrufe in Dateien namens `foo.c.v` (und `JS.`-Aufrufe in `foo.js.v`). Dann weiß der Compiler, welcher Code backend-spezifisch ist, und `-Wimpure-v` kann einen Interop-Aufruf melden, der in gewöhnlichen Code entwischt ist.

## Header einbinden und Flags übergeben

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` fügt den C-Header in das erzeugte C ein. `#flag` übergibt ein Flag an den C-Compiler für dieses Modul - Bibliotheken (`-l`), Include-Pfade (`-I`) und Bibliothekspfade (`-L`).

## C-Funktionen deklarieren

Eine C-Funktion wird wie eine V-Funktion deklariert, mit `C.` im Namen und ohne Body:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

Hier ist eine, die läuft:

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## Typen über die Grenze

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

C-String-Literale werden als `c'text'` geschrieben.

## V-Funktionen nach C exportieren

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

Die C-Seite sieht eine Funktion namens `my_v_function`.

## Speicherregeln

- Ein V-Pointer, der an C übergeben wird, darf nicht freigegeben oder verschoben werden, solange C ihn hält.
- C darf den Pointer nicht behalten, nachdem das V-Objekt den Gültigkeitsbereich verlassen hat.
- Halten Sie jeden `unsafe`-Block so klein wie möglich, mit einem Kommentar, warum er solide ist.

## Bauen

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## Referenz

| Form | Bedeutung |
|---|---|
| `#include "x.h"` | Einen C-Header einbinden |
| `#flag -lm` | Ein Flag an den C-Compiler übergeben |
| `fn C.f(int) int` | Eine C-Funktion deklarieren |
| `c'text'` | C-String-Literal |
| `@[export: 'name']` | Eine V-Funktion unter einem C-Namen exportieren |
| `voidptr` | Untypisierter C-Pointer |
| `unsafe { ... }` | Pointer-Arbeit, die der Compiler nicht prüfen kann |

## Weiter

[Anhang F: Übersetzungen](appendix-f-translations.md)
