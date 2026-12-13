# Kapitel 16: C-Interop

V kompiliert zu C, was C-Interop ungewöhnlich direkt macht: Sie binden einen C-Header ein, deklarieren die Funktionen, die Sie brauchen, auf der V-Seite erneut und rufen sie auf. Dieselbe Tür schwingt in beide Richtungen - eine V-Funktion mit `@[export]` kann aus C verlinkt werden. Dieses Kapitel behandelt das Aufrufen von C, das Aufgerufenwerden aus C und die Typ- und Speicherregeln, die entscheiden, ob die Grenze sicher ist.

Halten Sie `C.`-Aufrufe nach Möglichkeit in Dateien namens `foo.c.v`: Das Suffix sagt dem Compiler (und Lesern), dass die Datei backend-spezifisch ist, und lässt `-Wimpure-v` Interop melden, die in gewöhnlichen Code entwischt ist.

## Die Grundlagen

### Eine C-Funktion aufrufen

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

Drei Zeilen erledigen die Arbeit:

- `#include <math.h>` wird in das erzeugte C eingefügt, damit der C-Compiler die echte Deklaration sieht.
- `fn C.sqrt(f64) f64` deklariert nur die Funktion neu, die Sie aufrufen, mit V-Typen. V parst den Header nicht, es weiß also nichts über `sqrt`, bis Sie diese Zeile schreiben. Sie braucht keinen Body - die Implementierung lebt in der C-Bibliothek.
- `#flag linux -lm` übergibt `-lm` nur unter Linux an den C-Linker, wo `sqrt` in der Mathematik-Bibliothek lebt. Unter Windows wird die Zeile ignoriert und das Programm baut trotzdem.

Parameternamen sind in einer `C.`-Deklaration optional; nur die Typen zählen.

### C-String-Literale

C-Funktionen, die Text annehmen, nehmen meist ein `char*`. Schreiben Sie in V ein C-String-Literal mit `c'...'` - es ist ein nullterminierter C-String, kein V-String:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` ist ein Pointer auf rohe Bytes - der Typ, den `puts` für sein C-String-Argument akzeptiert. `c'...'` interpoliert **nicht**, anders als gewöhnliche V-Strings:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

Es gibt den wörtlichen Text `hello ${name}` aus. Bauen Sie den String zuerst auf der V-Seite und übergeben Sie dann seine C-Darstellung.

### V-Strings an C übergeben

Ein V-String ist nullterminiert, und sein Feld `str` ist das zugrunde liegende `char*`. Deklarieren Sie den Parameter als `charptr` (oder `&char`) und übergeben Sie `s.str`:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` entspricht C's `size_t` für den Rückgabewert. Der V-String muss am Leben bleiben, solange C den Pointer verwendet - was hier garantiert ist, weil der Aufruf zurückkehrt, bevor `s` den Gültigkeitsbereich verlässt.

In die andere Richtung kopiert `cstring_to_vstring` einen C-String in einen V-String. Es ist unsicher, weil V nicht prüfen kann, ob der Pointer gültig oder terminiert ist:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

### Variadische C-Funktionen

`printf` und seine Familie nehmen ein Format plus eine variable Anzahl von Argumenten. V deklariert diese als `...voidptr` und den Format-Parameter als `const_format &char`, damit das `const` nicht verloren geht:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Übergeben Sie `name.str` für einen V-String und den Wert selbst für Zahlen. Der C-Compiler kann das Format nicht gegen die Argumente prüfen - ein falscher `%`-Spezifizierer ist undefiniertes Verhalten, kein V-Fehler.

### Callbacks

Eine C-Funktion, die einen Funktionspointer annimmt, akzeptiert eine V-Funktion mit passender Signatur. `atexit` ist das kleinste Beispiel:

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

Der interessantere Fall ist `qsort`, wo C Ihre Vergleichsfunktion viele Male aufruft:

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

Der Callback erhält untypisierte Pointer, er castet sie also innerhalb von `unsafe` zurück zu `&int`. `nums.data` ist der Puffer des Arrays, `nums.len` seine Länge und `sizeof(int)` die Elementgröße - alle drei sind, was `qsort` erwartet.

### V aus C aufrufen

Markieren Sie die Funktionen, die C sehen soll, mit `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Bauen Sie es als Shared Library:

```bash
v -shared -o libvmath.so mylib.v
```

Auf der C-Seite ist das exportierte Symbol `v_add`:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

Nur `@[export]`-Funktionen sind in der Bibliothek sichtbar - eine gewöhnliche V-Funktion nicht. Wenn die C-Seite Teil eines größeren Builds ist, können Sie V auch um C-Quellcode bitten und ihn selbst kompilieren:

```bash
v -o out.c mylib.v
```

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

## Weiter

[Kapitel 17: Fortgeschrittene Merkmale](ch17-advanced-features.md)
