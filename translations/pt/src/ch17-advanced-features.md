# Capítulo 17: Recursos Avançados

A maior parte de V é código comum: valores, funções, fluxo de controle. Este capítulo é
sobre a camada acima disso - as partes da linguagem que rodam enquanto o
programa ainda está sendo compilado. Atributos dizem algo ao compilador sobre uma
declaração, `$if` e `$for` decidem o que o programa vai conter, e sobrecarga de operadores
e reflexão em tempo de compilação deixam um tipo se descrever. Bem usados,
eles removem duplicação e não custam nada em tempo de execução.

## O básico

### Atributos

Um atributo é uma instrução de compilador escrita em `@[...]` diretamente antes de uma
declaração. Ele se aplica só àquela declaração, e vários podem ser combinados
com `;`.

`@[deprecated]` marca um item como antigo. O compilador avisa onde ele ainda é
usado, e um argumento adiciona o motivo:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Os avisos são mensagens de tempo de compilação no stderr - o programa ainda roda.

`@[inline]` pede ao compilador C que cole uma função pequena em seus locais de chamada,
removendo a sobrecarga de chamada ao custo de um binário maior:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marca uma função como uma que faz coisas perigosas. Chamadores são
avisados a menos que a chamem dentro de um bloco `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### Condições de tempo de compilação: `$if`

`$if` é um `if` que o compilador avalia e remove. O ramo que é
falso não é compilado de jeito nenhum, então ele pode até conter código que só existe em
outra plataforma.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` é a flag que `v -g` define. `custom ?` é uma flag sua: o `?` significa
"`-d custom` foi passada?", então `v -d custom run main.v` vira aquele ramo. A
mesma forma funciona para as flags embutidas - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - e a lista completa está na seção de referência.

### Laços de tempo de compilação: `$for`

`$for` desenrola seu corpo uma vez por item de uma fonte que o compilador conhece. Duas
fontes cotidianas são os segmentos de uma string de tempo de compilação e os valores de um
enum:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Cada iteração é código gerado: `segment` é um literal de string em seu próprio
escopo, e o `$if` é decidido separadamente para cada um.

## Aprofundando

### `$if` em código genérico

Dentro de uma função genérica o parâmetro de tipo `T` é conhecido em tempo de compilação, então
`$if T is ...` deixa uma função ter um corpo diferente por tipo - sem interface,
sem verificação de tipo em tempo de execução:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### Lendo valores `-d` com `$d`

Uma flag `-d` pode carregar um valor, e `$d('name', default)` o lê em tempo de
compilação. O tipo segue o padrão:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` imprime `level = 3`; sem a flag o padrão é
usado.

### Atributos que dependem do build

`@[if condition]` compila uma declaração só quando a condição vale, que é
como um helper só-de-debug existe em builds de debug e desaparece em builds de release:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Só funções que não retornam nada podem carregar `@[if]`, porque um chamador não
consegue usar um valor que pode não existir.

### Reflexão em tempo de compilação

Toda struct carrega metadados que o compilador consegue ler: os nomes e tipos de seus
campos, e os atributos escritos neles. `$for field in T.fields` percorre esses
metadados, e `$if field.typ is ...` os estreita.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` é acesso a campo por um nome de tempo de compilação. Ele só funciona fora
de interpolação de string - atribua a um local primeiro.

A mesma maquinaria escreve código de validação uma vez para cada campo:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

O laço desaparece em tempo de compilação: o programa final contém as verificações
desenroladas para os três campos, e nada que olhe metadados em tempo de execução.

Tipos soma expõem suas variantes da mesma forma:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Métodos também podem ser refletidos. `$method()` chama o método que o laço está
olhando no momento:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Sobrecarga de operadores

V é deliberadamente conservador sobre sobrecarga de operadores, mas a permite para
uma lista curta de operadores em tipos definidos pelo usuário. Um operador é um método cujo
nome é o operador:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

Definir `+` também gera `+=`, e definir `==` e `<` gera `!=`,
`>`, `<=` e `>=` - é por isso que esses quatro não podem ser escritos por você:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

Indexação é sobrecarregada com `[]`, e atribuição através de um índice com `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `@[if debug]` em uma função que retorna um valor | Erro de compilação: only functions that do NOT return values can have `@[if debug]` tags | Retorne através de um parâmetro, ou mova `$if` para o corpo |
| `$for x in some_array` | O corpo silenciosamente nunca roda - `$for` não é um laço de tempo de execução | Use um `for` normal para arrays |
| `println('${u.$(field.name)}')` | Erro de parse: unexpected token `${`, expecting name | Leia em um local: `value := u.$(field.name)` |
| Definir `>` ou `!=` | Erro de compilação: they are auto generated from `==` and `<` | Defina `==` e `<` no lugar |
| Chamar uma função `@[unsafe]` fora de `unsafe` | Aviso: must be called from an `unsafe` block | Envolva a chamada em `unsafe { }` |
| `$if sizeof(int) == 1` | Erro de compilação: cannot evaluate the condition at compile time | Use um `if` de tempo de execução, ou `$compile_error` dentro de um `$if` suportado |

## Referência

### Atributos

| Atributo | Efeito |
|---|---|
| `@[deprecated]` | Avisa onde a declaração é usada |
| `@[deprecated: 'reason']` | O mesmo, com o motivo no aviso |
| `@[inline]` / `@[noinline]` | Pede ao compilador C que faça (ou não) inline de uma função |
| `@[unsafe]` | Marca uma função como insegura; chamadores são avisados fora de `unsafe` |
| `@[if flag]` | Compila a declaração só quando `flag` vale; funções precisam não retornar nada |
| `@[direct_array_access]` | Confia nos índices de array do programador na função, pulando verificações de limites |
| `@[heap]` | Sempre aloca a struct na heap (veja [Capítulo 18](ch18-memory-management.md)) |
| `@[packed]` | Empacota campos de struct sem padding (veja [Capítulo 18](ch18-memory-management.md)) |

### Formas de tempo de compilação

| Forma | Significado |
|---|---|
| `$if cond { } $else { }` | Compila só o ramo correspondente |
| `$if flag ? { }` | Ramifica em uma `-d flag` |
| `$if cond { a } $else { b }` | O mesmo, como expressão |
| `$for field in T.fields` | Desenrola sobre campos de struct |
| `$for e in T.values` | Desenrola sobre valores de enum |
| `$for v in T.variants` | Desenrola sobre variantes de tipo soma |
| `$for m in T.methods` | Desenrola sobre métodos |
| `$for a in T.attributes` | Desenrola sobre atributos de declaração |
| `$for part in 'a/b'.split('/')` | Desenrola sobre um split de string de tempo de compilação |
| `$d('name', default)` | Lê o valor de `-d name=value` |
| `$(field.name)` | Acessa um campo pelo nome refletido |
| `$method(args)` | Chama um método pelo nome refletido |
| `$embed_file(path)` | Embute um arquivo no executável em tempo de compilação |
| `$compile_error('msg')` / `$compile_warn('msg')` | Para / avisa a compilação |

### Condições `$if`

| Condição | Verdadeira quando |
|---|---|
| `windows`, `linux`, `macos` | Compilando para aquele SO |
| `x64` | Compilando para um alvo de 64 bits |
| `debug` | Compilado com `-g` |
| `test` | Compilado por `v test` |
| `prealloc` | Compilado com `-prealloc` |
| `autofree` | Compilado com `-autofree` |
| `ownership` | Compilado com `-ownership` |
| `gcboehm` | Usando o coletor Boehm |
| `vgc` | Usando o coletor próprio de V |
| `myflag ?` | Compilado com `-d myflag` |

### Operadores que você pode sobrecarregar

| Operador | Forma de método | Notas |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Atribuição composta é gerada |
| `< ==` | `fn (a T) < (b T) bool` | Geram `> <= >=` e `!=` |
| `[]` | `fn (a T) [] (i int) E` | Leitura por índice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Escrita por índice |

## Exercícios

1. Escreva um wrapper `@[deprecated: 'use area2']` em volta de uma função, chame-o, e leia o aviso.
2. Escreva `fn sum[T](values []T) T` que só compila para `T` numérico usando `$if T is int { ... } $else $if T is f64 { ... }`.
3. Adicione um método `validate` que usa `$for field in Config.fields` para rejeitar strings vazias, e um atributo `@[json: 'name']` em um campo que o laço imprime.

## Próximo

[Capítulo 18: Gerenciamento de Memória](ch18-memory-management.md)
