# Capitolo 16: Interop con C

V compila in C, e questo rende l'interop con C insolitamente diretta: includi un
header C, ridichiari le funzioni che ti servono dal lato V, e le chiami. La stessa
porta si apre in entrambe le direzioni - una funzione V marcata `@[export]` può essere collegata dal C.
Questo capitolo copre chiamare il C, essere chiamati dal C, e le regole di tipo e memoria
che decidono se il confine è sicuro.

Tieni le chiamate `C.` in file chiamati `foo.c.v` quando puoi: il suffisso dice al
compilatore (e ai lettori) che il file è specifico del backend, e permette a
`-Wimpure-v` di segnalare interop che è sfuggita nel codice ordinario.

## Le basi

### Chiamare una funzione C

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

Tre righe fanno il lavoro:

- `#include <math.h>` viene incollato nel C generato, quindi il compilatore C vede
  la vera dichiarazione.
- `fn C.sqrt(f64) f64` ridichiara solo la funzione che chiami, con tipi V. V
  non parsa l'header, quindi non sa nulla di `sqrt` finché non scrivi
  questa riga. Non ha bisogno di corpo - l'implementazione vive nella libreria C.
- `#flag linux -lm` passa `-lm` al linker C solo su Linux, dove `sqrt`
  vive nella libreria math. Su Windows la riga è ignorata e il programma
  compila comunque.

I nomi dei parametri sono opzionali in una dichiarazione `C.`; contano solo i tipi.

### Letterali stringa C

Le funzioni C che prendono testo di solito prendono un `char*`. In V, scrivi un letterale stringa C con `c'...'` - è una stringa C terminata da zero, non una stringa V:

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

`byteptr` è un puntatore a byte grezzi - il tipo che `puts` accetta per il suo argomento stringa C. `c'...'` **non** interpola, a differenza delle normali stringhe V:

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

Stampa il testo letterale `hello ${name}`. Costruisci prima la stringa dal lato V, poi passa la sua rappresentazione C.

### Passare stringhe V al C

Una stringa V è terminata da zero, e il suo campo `str` è il `char*` sottostante. Dichiara il parametro come `charptr` (o `&char`) e passa `s.str`:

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

`uint` corrisponde al `size_t` di C per il valore di ritorno. La stringa V deve restare viva
mentre C usa il puntatore - cosa garantita qui, perché la chiamata ritorna
prima che `s` esca dallo scope.

Venendo dall'altra parte, `cstring_to_vstring` copia una stringa C in una stringa V.
È unsafe perché V non può controllare che il puntatore sia valido o
terminato:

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

### Funzioni C variadiche

`printf` e la sua famiglia prendono un formato più un numero variabile di argomenti. V
le dichiara come `...voidptr`, e il parametro formato come `const_format &char`
così il `const` non va perso:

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

Passa `name.str` per una stringa V e il valore stesso per i numeri. Il compilatore C
non può controllare il formato rispetto agli argomenti - uno specificatore `%` sbagliato è
comportamento indefinito, non un errore V.

### Callback

Una funzione C che prende un puntatore a funzione accetta una funzione V con firma
corrispondente. `atexit` è l'esempio più piccolo:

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

Il caso più interessante è `qsort`, dove C chiama la tua funzione di confronto
molte volte:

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

Il callback riceve puntatori non tipizzati, quindi li casta di nuovo a `&int` dentro
`unsafe`. `nums.data` è il buffer dell'array, `nums.len` la sua lunghezza, e
`sizeof(int)` la dimensione dell'elemento - tutti e tre sono ciò che `qsort` si aspetta.

### Chiamare V dal C

Marca le funzioni che il C deve vedere con `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compilalo come libreria condivisa:

```bash
v -shared -o libvmath.so mylib.v
```

Dal lato C, il simbolo esportato è `v_add`:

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

Solo le funzioni `@[export]` sono visibili nella libreria - una normale funzione V no.
Se il lato C fa parte di una build più grande, puoi anche chiedere a V il sorgente C e
compilarlo tu:

```bash
v -o out.c mylib.v
```

## Approfondimento

### Struct C

Una struct C si ridichiara come `struct C.Name`. Ti servono solo i campi che usi,
ma i loro tipi e l'ordine devono corrispondere alla definizione C. Il `int` di C è 32 bit, quindi
il tipo del campo è `i32` - l'`int` di V è 64 bit su un target a 64 bit:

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

L'epoch è un timestamp fisso, quindi l'output non dipende dalla data odierna.
`C.gmtime` restituisce un puntatore, e V dereferenzia i campi automaticamente.

Quando il tipo C è un typedef di una struct anonima, aggiungi `@[typedef]`. Un handle
opaco come `FILE` richiede solo il nome - nessun campo - perché il puntatore è
tutto ciò che V tocca mai:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Direttive e flag

| Direttiva | Effetto |
|---|---|
| `#include "file.h"` | Incolla un header nel C generato |
| `#include <file.h>` | Lo stesso, per gli header di sistema |
| `#flag -lm` | Passa un flag al compilatore/linker C |
| `#flag -I/path` | Aggiunge una directory di include |
| `#flag -L/path` | Aggiunge una directory di librerie |
| `#flag linux -lm` | Applica il flag solo quando si punta a Linux |

Ogni flag va su una riga propria. `#include` influenza solo il lato C: V ha comunque
bisogno delle dichiarazioni `fn C.` per tutto ciò che chiami.

### Tipi attraverso il confine

| C | V |
|---|---|
| `int` (campo di struct) | `i32` |
| `int` (firma di funzione) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` o `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| puntatore a funzione | `fn (...) ...` |

`C.int` non è un tipo che puoi usare nelle espressioni V - `C.int(42)` è un errore
su una funzione C sconosciuta. Usa i tipi di V; la mappatura sopra è ciò che il lato C
vedrà.

### `unsafe` e memoria

I cast di puntatori e la lettura attraverso un puntatore C richiedono `unsafe`:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

Le regole che tengono tutto ciò solido:

- Un puntatore passato a C deve restare valido finché C lo usa. Non lasciare che il
  valore V proprietario esca dallo scope, e non lasciare che il GC lo sposti.
- Un puntatore C memorizzato in V non deve sopravvivere all'oggetto C in cui punta.
- Tieni piccolo ogni blocco `unsafe` e commenta perché il cast è valido.

### Tradurre C in V

`v translate` converte il sorgente C in V:

```bash
v translate myheader.h
```

Si basa sullo strumento esterno C2V, che V scarica in `~/.vmodules/c2v`
al primo uso. Il risultato è un punto di partenza: il codice tradotto spesso richiede
pulizia, e i tipi specifici di V (`string` invece di `char*`) vanno adottati
a mano.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `C.int(42)` | Errore di compilazione: funzione C sconosciuta | Usa `i32(42)` o `int(42)` |
| `c'hello ${name}'` | Il testo viene preso alla lettera | Costruisci una stringa V, passa `.str` |
| Nessuna dichiarazione `fn C.` | Errore di compilazione: funzione sconosciuta | Dichiara la funzione C con tipi V |
| Manca `#include` | Un errore del compilatore C, non un errore V | Aggiungi l'header |
| Manca `-lm` su Linux | Errore del linker per `sqrt`, `sin`, ... | `#flag linux -lm` |
| Campo `int` in una struct C ridichiarata | Dimensione e layout sbagliati su 64-bit | Usa `i32` |
| Leggere un puntatore C dopo che il suo proprietario è morto | Comportamento indefinito | Tieni vivo il proprietario |
| `cstring_to_vstring(p)` fuori da `unsafe` | Avviso del compilatore su una chiamata unsafe | Avvolgilo in `unsafe { }` |

## Riferimento

| Forma | Significato |
|---|---|
| `#include <x.h>` | Includi un header C |
| `#flag -lm` | Passa un flag al compilatore/linker |
| `fn C.name(args) ret` | Dichiara una funzione C |
| `c'text'` | Letterale stringa C (nessuna interpolazione) |
| `s.str` | Il `char*` dietro una stringa V |
| `unsafe { cstring_to_vstring(p) }` | Copia una stringa C in una stringa V |
| `struct C.Name { ... }` | Ridichiara una struct C |
| `@[typedef] struct C.Name {}` | Ridichiara una struct C typedef'd |
| `@[export: 'name']` | Esporta una funzione V al C |
| `voidptr` / `byteptr` / `charptr` | Puntatori non tipizzati / a byte / a testo |
| `v -shared -o lib.so file.v` | Compila una libreria condivisa |
| `v -o out.c file.v` | Emetti C invece di compilare |
| `v translate file.c` | Traduce C in V (richiede C2V) |

## Esercizi

1. Dichiara e chiama `abs` del C da `<stdlib.h>` per un `int`, poi `fabs` del C da `<math.h>` per un `f64`.
2. Scrivi una funzione V `fn clamp(x int, lo int, hi int) int`, esportala come `v_clamp`, e compilala come libreria condivisa. Controlla il simbolo con `objdump -p lib.dll | findstr v_clamp` (o `nm` su Unix).
3. Ordina un array di stringhe in C con `qsort` e un callback V. Suggerimento: gli elementi sono puntatori `&char`, e il callback confronta due valori `&&char` con `C.strcmp`.

## Avanti

[Capitolo 17: Funzionalità Avanzate](ch17-advanced-features.md)
