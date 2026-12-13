# Apêndice E: Referência de Interop V e C

V compila através de C, então conversar com C é direto: inclua o cabeçalho, declare
a função, e V gera a chamada. Este apêndice é a referência rápida;
o passeio guiado é [Capítulo 16: Interop com C](ch16-c-interop.md).

Uma convenção que vale seguir desde o primeiro dia: mantenha chamadas `C.` em arquivos chamados
`foo.c.v` (e chamadas `JS.` em `foo.js.v`). Assim o compilador sabe qual código
é específico de backend, e `-Wimpure-v` consegue sinalizar uma chamada de interop que escapou
para código comum.

## Incluindo cabeçalhos e passando flags

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` cola o cabeçalho C no C gerado. `#flag` passa uma flag ao
compilador C para este módulo - bibliotecas (`-l`), caminhos de include (`-I`) e
caminhos de biblioteca (`-L`).

## Declarando funções C

Uma função C é declarada como uma função V com `C.` no nome e sem corpo:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

Aqui está uma que roda:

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

## Tipos através da fronteira

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

Literais de string C são escritos `c'text'`.

## Exportando funções V para C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

O lado C vê uma função chamada `my_v_function`.

## Regras de memória

- Um ponteiro V entregue a C não pode ser liberado nem movido enquanto C o mantém.
- C não pode manter o ponteiro depois que o objeto V sai de escopo.
- Mantenha cada bloco `unsafe` o menor possível, com um comentário dizendo por que ele
  é sólido.

## Compilando

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## Referência

| Forma | Significado |
|---|---|
| `#include "x.h"` | Inclui um cabeçalho C |
| `#flag -lm` | Passa uma flag ao compilador C |
| `fn C.f(int) int` | Declara uma função C |
| `c'text'` | Literal de string C |
| `@[export: 'name']` | Exporta uma função V sob um nome C |
| `voidptr` | Ponteiro C sem tipo |
| `unsafe { ... }` | Trabalho com ponteiros que o compilador não consegue verificar |

## Próximo

[Apêndice F: Traduções](appendix-f-translations.md)
