# Kapitel 15: C-Interop

V kompiliert zu C, was C-Interop ungewöhnlich direkt macht: Sie binden einen C-Header ein, deklarieren die Funktionen, die Sie brauchen, auf der V-Seite erneut und rufen sie auf. Dieselbe Tür schwingt in beide Richtungen - eine V-Funktion mit `@[export]` kann aus C verlinkt werden. Dieses Kapitel behandelt das Aufrufen von C, das Aufgerufenwerden aus C und die Typ- und Speicherregeln, die entscheiden, ob die Grenze sicher ist.

Halten Sie `C.`-Aufrufe nach Möglichkeit in Dateien namens `foo.c.v`: Das Suffix sagt dem Compiler (und Lesern), dass die Datei backend-spezifisch ist, und lässt `-Wimpure-v` Interop melden, die in gewöhnlichen Code entwischt ist.


## In diesem Kapitel

- [C aufrufen](ch15-01-calling-c.md)
- [Callbacks](ch15-02-callbacks.md)
- [V aus C aufrufen](ch15-03-calling-v-from-c.md)
- [Inline-Assembly](ch15-04-inline-assembly.md)

## Tiefer gehen

### C-Structs

Ein C-Struct wird als `struct C.Name` neu deklariert. Sie brauchen nur die Felder, die Sie verwenden, aber ihre Typen und Reihenfolge müssen zur C-Definition passen. C's `int` ist 32 Bit, der Feldtyp ist also `i32` - Vs eigenes `int` ist auf einem 64-Bit-Ziel 64 Bit:

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

Die Epoche ist ein fester Zeitstempel, die Ausgabe hängt also nicht vom heutigen Datum ab. `C.gmtime` gibt einen Pointer zurück, und V dereferenziert die Felder automatisch.

Wenn der C-Typ ein typedef eines anonymen Structs ist, ergänzen Sie `@[typedef]`. Ein opakes Handle wie `FILE` braucht nur den Namen - keine Felder - weil V den Pointer ohnehin nur anfasst:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Direktiven und Flags

| Direktive | Wirkung |
|---|---|
| `#include "file.h"` | Einen Header in das erzeugte C einfügen |
| `#include <file.h>` | Dasselbe, für System-Header |
| `#flag -lm` | Ein Flag an den C-Compiler/Linker übergeben |
| `#flag -I/path` | Ein Include-Verzeichnis ergänzen |
| `#flag -L/path` | Ein Bibliotheksverzeichnis ergänzen |
| `#flag linux -lm` | Das Flag nur beim Ziel Linux anwenden |

Jedes Flag steht in einer eigenen Zeile. `#include` wirkt nur auf die C-Seite: V braucht weiterhin die `fn C.`-Deklarationen für alles, was Sie aufrufen.

### Typen über die Grenze

| C | V |
|---|---|
| `int` (Struct-Feld) | `i32` |
| `int` (Funktionssignatur) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` oder `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| Funktionspointer | `fn (...) ...` |

`C.int` ist kein Typ, den Sie in V-Ausdrücken verwenden können - `C.int(42)` ist ein Fehler über eine unbekannte C-Funktion. Verwenden Sie Vs eigene Typen; die Abbildung oben ist, was die C-Seite sehen wird.

### `unsafe` und Speicher

Pointer-Casts und das Lesen durch einen C-Pointer brauchen `unsafe`:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

Die Regeln, die das solide halten:

- Ein Pointer, der an C übergeben wird, muss gültig bleiben, solange C ihn verwendet. Lassen Sie den besitzenden V-Wert nicht aus dem Gültigkeitsbereich gehen, und lassen Sie den GC ihn nicht verschieben.
- Ein in V gespeicherter C-Pointer darf das C-Objekt nicht überleben, in das er zeigt.
- Halten Sie jeden `unsafe`-Block klein und kommentieren Sie, warum der Cast gültig ist.

### C nach V übersetzen

`v translate` konvertiert C-Quellcode nach V:

```bash
v translate myheader.h
```

Es stützt sich auf das externe C2V-Werkzeug, das V bei der ersten Verwendung nach `~/.vmodules/c2v` herunterlädt. Das Ergebnis ist ein Ausgangspunkt: übersetzter Code braucht oft Aufräumarbeit, und V-spezifische Typen (`string` statt `char*`) müssen von Hand übernommen werden.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `C.int(42)` | Kompilierfehler: unknown C function | `i32(42)` oder `int(42)` verwenden |
| `c'hello ${name}'` | Der Text wird wörtlich genommen | Einen V-String bauen, `.str` übergeben |
| Keine `fn C.`-Deklaration | Kompilierfehler: unknown function | Die C-Funktion mit V-Typen deklarieren |
| Fehlendes `#include` | Ein C-Compilerfehler, kein V-Fehler | Den Header ergänzen |
| Fehlendes `-lm` unter Linux | Linker-Fehler für `sqrt`, `sin`, ... | `#flag linux -lm` |
| `int`-Feld in einem neu deklarierten C-Struct | Falsche Größe und Layout auf 64-Bit | `i32` verwenden |
| Einen C-Pointer lesen, nachdem sein Besitzer gestorben ist | Undefiniertes Verhalten | Den Besitzer am Leben halten |
| `cstring_to_vstring(p)` außerhalb von `unsafe` | Compilerwarnung über einen unsicheren Aufruf | In `unsafe { }` hüllen |

## Referenz

| Form | Bedeutung |
|---|---|
| `#include <x.h>` | Einen C-Header einbinden |
| `#flag -lm` | Ein Compiler-/Linker-Flag übergeben |
| `fn C.name(args) ret` | Eine C-Funktion deklarieren |
| `c'text'` | C-String-Literal (keine Interpolation) |
| `s.str` | Das `char*` hinter einem V-String |
| `unsafe { cstring_to_vstring(p) }` | Einen C-String in einen V-String kopieren |
| `struct C.Name { ... }` | Ein C-Struct neu deklarieren |
| `@[typedef] struct C.Name {}` | Ein typedef'tes C-Struct neu deklarieren |
| `@[export: 'name']` | Eine V-Funktion nach C exportieren |
| `voidptr` / `byteptr` / `charptr` | Untypisierte / Byte- / Text-Pointer |
| `v -shared -o lib.so file.v` | Eine Shared Library bauen |
| `v -o out.c file.v` | C ausgeben statt zu kompilieren |
| `v translate file.c` | C nach V übersetzen (braucht C2V) |

## Übungen

1. Deklarieren und rufen Sie C's `abs` aus `<stdlib.h>` für ein `int` auf, dann C's `fabs` aus `<math.h>` für ein `f64`.
2. Schreiben Sie eine V-Funktion `fn clamp(x int, lo int, hi int) int`, exportieren Sie sie als `v_clamp` und bauen Sie sie als Shared Library. Prüfen Sie das Symbol mit `objdump -p lib.dll | findstr v_clamp` (oder `nm` unter Unix).
3. Sortieren Sie ein Array von Strings in C mit `qsort` und einem V-Callback. Hinweis: Die Elemente sind `&char`-Pointer, und der Callback vergleicht zwei `&&char`-Werte mit `C.strcmp`.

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

[Kapitel 16: Testen](ch16-testing.md)
