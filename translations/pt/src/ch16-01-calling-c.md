# Calling C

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

Três linhas fazem o trabalho:

- `#include <math.h>` é colado no C gerado, então o compilador C vê
  a declaração real.
- `fn C.sqrt(f64) f64` redeclara só a função que você chama, com tipos V. V
  não faz parse do cabeçalho, então não sabe nada sobre `sqrt` até você escrever
  esta linha. Ela não precisa de corpo - a implementação vive na biblioteca C.
- `#flag linux -lm` passa `-lm` ao linker C só no Linux, onde `sqrt`
  vive na biblioteca matemática. No Windows a linha é ignorada e o programa
  ainda compila.

Nomes de parâmetros são opcionais em uma declaração `C.`; só os tipos importam.

## Literais de string C

Funções C que recebem texto geralmente recebem um `char*`. Em V, escreva um literal
de string C com `c'...'` - é uma string C terminada em zero, não uma string V:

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

`byteptr` é um ponteiro para bytes crus - o tipo que `puts` aceita para seu argumento
de string C. `c'...'` **não** interpola, diferente de strings V comuns:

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

Ele imprime o texto literal `hello ${name}`. Construa a string no lado V
primeiro, depois passe sua representação C.

## Passando strings V para C

Uma string V é terminada em zero, e seu campo `str` é o `char*` subjacente.
Declare o parâmetro como `charptr` (ou `&char`) e passe `s.str`:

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

`uint` corresponde ao `size_t` de C para o valor de retorno. A string V precisa continuar viva
enquanto C usa o ponteiro - o que é garantido aqui, porque a chamada retorna
antes de `s` sair de escopo.

Voltando no outro sentido, `cstring_to_vstring` copia uma string C para uma
string V. É unsafe porque V não consegue verificar que o ponteiro é válido ou
terminado:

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

## Funções C variádicas

`printf` e sua família recebem um formato mais um número variável de argumentos. V
declara essas como `...voidptr`, e o parâmetro de formato como `const_format &char`
para que o `const` não se perca:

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

Passe `name.str` para uma string V e o valor em si para números. O compilador C
não consegue verificar o formato contra os argumentos - um especificador `%` errado é
comportamento indefinido, não um erro V.
