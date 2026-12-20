# Capítulo 15: Interop com C

V compila para C, e isso torna a interop com C incomumente direta: você inclui um
cabeçalho C, redeclara as funções de que precisa no lado V, e as chama. A mesma
porta gira nos dois sentidos - uma função V marcada `@[export]` pode ser linkada a partir de C.
Este capítulo cobre chamar C, ser chamado de C, e as regras de tipo e memória
que decidem se a fronteira é segura.

Mantenha chamadas `C.` em arquivos chamados `foo.c.v` quando puder: o sufixo diz ao
compilador (e aos leitores) que o arquivo é específico do backend, e deixa
`-Wimpure-v` sinalizar interop que escapou para código comum.


## Neste capítulo

- [Chamar C](ch15-01-calling-c.md)
- [Callbacks](ch15-02-callbacks.md)
- [Chamar V a partir de C](ch15-03-calling-v-from-c.md)
- [Assembly inline](ch15-04-inline-assembly.md)

## Aprofundando

### Structs C

Uma struct C é redeclarada como `struct C.Name`. Você só precisa dos campos que usa,
mas seus tipos e ordem devem corresponder à definição C. `int` de C tem 32 bits, então
o tipo do campo é `i32` - o `int` do próprio V tem 64 bits em um alvo de 64 bits:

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

A epoch é um timestamp fixo, então a saída não depende da data de hoje.
`C.gmtime` retorna um ponteiro, e V desreferencia os campos automaticamente.

Quando o tipo C é um typedef de uma struct anônima, adicione `@[typedef]`. Um handle
opaco como `FILE` precisa só do nome - nenhum campo - porque o ponteiro é
tudo que V toca:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Diretivas e flags

| Diretiva | Efeito |
|---|---|
| `#include "file.h"` | Cola um cabeçalho no C gerado |
| `#include <file.h>` | O mesmo, para cabeçalhos do sistema |
| `#flag -lm` | Passa uma flag ao compilador/linker C |
| `#flag -I/path` | Adiciona um diretório de include |
| `#flag -L/path` | Adiciona um diretório de bibliotecas |
| `#flag linux -lm` | Aplica a flag só ao compilar para Linux |

Cada flag vai em sua própria linha. `#include` só afeta o lado C: V ainda
precisa das declarações `fn C.` para tudo que você chama.

### Tipos através da fronteira

| C | V |
|---|---|
| `int` (campo de struct) | `i32` |
| `int` (assinatura de função) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` ou `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| ponteiro de função | `fn (...) ...` |

`C.int` não é um tipo que você pode usar em expressões V - `C.int(42)` é um erro
sobre uma função C desconhecida. Use os tipos do próprio V; o mapeamento acima é o que o
lado C verá.

### `unsafe` e memória

Casts de ponteiro e leitura através de um ponteiro C precisam de `unsafe`:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

As regras que mantêm isso sólido:

- Um ponteiro passado a C precisa continuar válido enquanto C o usa. Não deixe
  o valor V dono sair de escopo, e não deixe o GC movê-lo.
- Um ponteiro C guardado em V não deve sobreviver ao objeto C para o qual aponta.
- Mantenha cada bloco `unsafe` pequeno e comente por que o cast é válido.

### Traduzindo C para V

`v translate` converte código C para V:

```bash
v translate myheader.h
```

Ele depende da ferramenta externa C2V, que V baixa para `~/.vmodules/c2v`
no primeiro uso. O resultado é um ponto de partida: código traduzido muitas vezes precisa
de limpeza, e tipos específicos de V (`string` em vez de `char*`) têm que ser adotados
à mão.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `C.int(42)` | Erro de compilação: unknown C function | Use `i32(42)` ou `int(42)` |
| `c'hello ${name}'` | O texto é tomado literalmente | Construa uma string V, passe `.str` |
| Sem declaração `fn C.` | Erro de compilação: unknown function | Declare a função C com tipos V |
| Faltar `#include` | Um erro do compilador C, não um erro V | Adicione o cabeçalho |
| Faltar `-lm` no Linux | Erro de linker para `sqrt`, `sin`, ... | `#flag linux -lm` |
| Campo `int` em uma struct C redeclarada | Tamanho e layout errados em 64 bits | Use `i32` |
| Ler um ponteiro C depois que seu dono morreu | Comportamento indefinido | Mantenha o dono vivo |
| `cstring_to_vstring(p)` fora de `unsafe` | Aviso do compilador sobre uma chamada insegura | Envolva em `unsafe { }` |

## Referência

| Forma | Significado |
|---|---|
| `#include <x.h>` | Inclui um cabeçalho C |
| `#flag -lm` | Passa uma flag ao compilador/linker |
| `fn C.name(args) ret` | Declara uma função C |
| `c'text'` | Literal de string C (sem interpolação) |
| `s.str` | O `char*` por trás de uma string V |
| `unsafe { cstring_to_vstring(p) }` | Copia uma string C para uma string V |
| `struct C.Name { ... }` | Redeclara uma struct C |
| `@[typedef] struct C.Name {}` | Redeclara uma struct C com typedef |
| `@[export: 'name']` | Exporta uma função V para C |
| `voidptr` / `byteptr` / `charptr` | Ponteiros sem tipo / de byte / de texto |
| `v -shared -o lib.so file.v` | Compila uma biblioteca compartilhada |
| `v -o out.c file.v` | Emite C em vez de compilar |
| `v translate file.c` | Traduz C para V (precisa de C2V) |

## Exercícios

1. Declare e chame o `abs` de C de `<stdlib.h>` para um `int`, depois o `fabs` de C de `<math.h>` para um `f64`.
2. Escreva uma função V `fn clamp(x int, lo int, hi int) int`, exporte-a como `v_clamp`, e compile como biblioteca compartilhada. Confira o símbolo com `objdump -p lib.dll | findstr v_clamp` (ou `nm` no Unix).
3. Ordene um array de strings em C com `qsort` e um callback V. Dica: os elementos são ponteiros `&char`, e o callback compara dois valores `&&char` com `C.strcmp`.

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

[Capítulo 16: Testes](ch16-testing.md)
