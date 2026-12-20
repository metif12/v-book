# Chiamare C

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

## Letterali stringa C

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

## Passare stringhe V al C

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

## Funzioni C variadiche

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
