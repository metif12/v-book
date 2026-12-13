# Capítulo 16: Interop com C

V compila para C, e isso torna a interop com C incomumente direta: você inclui um
cabeçalho C, redeclara as funções de que precisa no lado V, e as chama. A mesma
porta gira nos dois sentidos - uma função V marcada `@[export]` pode ser linkada a partir de C.
Este capítulo cobre chamar C, ser chamado de C, e as regras de tipo e memória
que decidem se a fronteira é segura.

Mantenha chamadas `C.` em arquivos chamados `foo.c.v` quando puder: o sufixo diz ao
compilador (e aos leitores) que o arquivo é específico do backend, e deixa
`-Wimpure-v` sinalizar interop que escapou para código comum.

## O básico

### Chamando uma função C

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

### Literais de string C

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

### Passando strings V para C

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

### Funções C variádicas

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

### Callbacks

Uma função C que recebe um ponteiro de função aceita uma função V com assinatura
correspondente. `atexit` é o menor exemplo:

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

O caso mais interessante é `qsort`, onde C chama sua função de comparação
muitas vezes:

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

O callback recebe ponteiros sem tipo, então ele os converte de volta para `&int` dentro de
`unsafe`. `nums.data` é o buffer do array, `nums.len` seu comprimento, e
`sizeof(int)` o tamanho do elemento - os três são o que `qsort` espera.

### Chamando V a partir de C

Marque as funções que C deve ver com `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compile como biblioteca compartilhada:

```bash
v -shared -o libvmath.so mylib.v
```

No lado C, o símbolo exportado é `v_add`:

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

Apenas funções `@[export]` são visíveis na biblioteca - uma função V comum não é.
Se o lado C faz parte de um build maior, você também pode pedir o código C a V e
compilá-lo você mesmo:

```bash
v -o out.c mylib.v
```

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

## Próximo

[Capítulo 17: Recursos Avançados](ch17-advanced-features.md)
