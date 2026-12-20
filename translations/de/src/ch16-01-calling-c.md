# C aufrufen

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

## C-String-Literale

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

## V-Strings an C übergeben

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

## Variadische C-Funktionen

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
