# Capitolo 15: Interop con C

V compila in C, e questo rende l'interop con C insolitamente diretta: includi un
header C, ridichiari le funzioni che ti servono dal lato V, e le chiami. La stessa
porta si apre in entrambe le direzioni - una funzione V marcata `@[export]` può essere collegata dal C.
Questo capitolo copre chiamare il C, essere chiamati dal C, e le regole di tipo e memoria
che decidono se il confine è sicuro.

Tieni le chiamate `C.` in file chiamati `foo.c.v` quando puoi: il suffisso dice al
compilatore (e ai lettori) che il file è specifico del backend, e permette a
`-Wimpure-v` di segnalare interop che è sfuggita nel codice ordinario.


## In questo capitolo

- [Chiamare C](ch15-01-calling-c.md)
- [Callback](ch15-02-callbacks.md)
- [Chiamare V da C](ch15-03-calling-v-from-c.md)
- [Assembly inline](ch15-04-inline-assembly.md)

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

## Includere header e passare flag

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` incolla l'header C nel C generato. `#flag` passa un flag al
compilatore C per questo modulo - librerie (`-l`), percorsi di include (`-I`) e
percorsi di librerie (`-L`).

## Dichiarare funzioni C

Una funzione C si dichiara come una funzione V con `C.` nel nome e nessun corpo:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

Eccone una che gira:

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

## Tipi attraverso il confine

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

I letterali stringa C si scrivono `c'text'`.

## Esportare funzioni V al C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

Il lato C vede una funzione chiamata `my_v_function`.

## Regole di memoria

- Un puntatore V passato al C non deve essere liberato o spostato mentre C lo tiene.
- C non deve conservare il puntatore dopo che l'oggetto V è uscito dallo scope.
- Tieni ogni blocco `unsafe` il più piccolo possibile, con un commento che dice perché
  è solido.

## Compilare

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## Riferimento

| Forma | Significato |
|---|---|
| `#include "x.h"` | Includi un header C |
| `#flag -lm` | Passa un flag al compilatore C |
| `fn C.f(int) int` | Dichiara una funzione C |
| `c'text'` | Letterale stringa C |
| `@[export: 'name']` | Esporta una funzione V sotto un nome C |
| `voidptr` | Puntatore C non tipizzato |
| `unsafe { ... }` | Lavoro sui puntatori che il compilatore non può controllare |

## Avanti

[Capitolo 16: Testing](ch16-testing.md)
