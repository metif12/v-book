# Appendice E: Riferimento Interop V e C

V compila attraverso il C, quindi parlare con il C è diretto: includi l'header, dichiara
la funzione, e V genera la chiamata. Questa appendice è il riferimento rapido;
il tour guidato è [Capitolo 16: Interop con C](ch16-c-interop.md).

Una convenzione da seguire fin dal primo giorno: tieni le chiamate `C.` in file chiamati
`foo.c.v` (e le chiamate `JS.` in `foo.js.v`). Così il compilatore sa quale codice
è specifico del backend, e `-Wimpure-v` può segnalare una chiamata interop che è sfuggita
nel codice ordinario.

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

[Appendice F: Traduzioni](appendix-f-translations.md)
