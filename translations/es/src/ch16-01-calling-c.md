# Llamar a C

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

Tres líneas hacen el trabajo:

- `#include <math.h>` se pega en el C generado, así que el compilador de C ve la declaración real.
- `fn C.sqrt(f64) f64` redeclara justo la función que llamas, con tipos de V. V no parsea la cabecera, así que no sabe nada de `sqrt` hasta que escribes esta línea. No necesita cuerpo - la implementación vive en la biblioteca C.
- `#flag linux -lm` pasa `-lm` al enlazador de C solo en Linux, donde `sqrt` vive en la biblioteca matemática. En Windows la línea se ignora y el programa igual se compila.

Los nombres de parámetro son opcionales en una declaración `C.`; solo importan los tipos.

## Literales de string C

Las funciones C que reciben texto normalmente reciben un `char*`. En V, escribe un literal de string C con `c'...'` - es un string C terminado en cero, no un string de V:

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

`byteptr` es un puntero a bytes crudos - el tipo que acepta `puts` para su argumento de string C. `c'...'` **no** interpola, a diferencia de los strings ordinarios de V:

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

Imprime el texto literal `hello ${name}`. Construye el string en el lado V primero, luego pasa su representación C.

## Pasar strings de V a C

Un string de V termina en cero, y su campo `str` es el `char*` subyacente. Declara el parámetro como `charptr` (o `&char`) y pasa `s.str`:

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

`uint` coincide con el `size_t` de C para el valor de retorno. El string de V debe seguir vivo mientras C usa el puntero - lo que aquí está garantizado, porque la llamada retorna antes de que `s` salga de ámbito.

En el otro sentido, `cstring_to_vstring` copia un string C en un string de V. Es inseguro porque V no puede comprobar que el puntero sea válido o esté terminado:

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

## Funciones C variádicas

`printf` y su familia reciben un formato más un número variable de argumentos. V las declara como `...voidptr`, y el parámetro de formato como `const_format &char` para no perder el `const`:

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

Pasa `name.str` para un string de V y el valor mismo para números. El compilador de C no puede comprobar el formato contra los argumentos - un especificador `%` equivocado es comportamiento indefinido, no un error de V.
