# Erros Customizados

O tipo de erro de V é a interface `IError`: qualquer coisa com `msg() string` e
`code() int` é um erro. Uma biblioteca pode retornar um erro estruturado que carrega
dados em vez de uma frase, e o chamador pode decidir o que uma falha específica
significa sem casar na mensagem.

## O básico

Qualquer tipo que implementa ambos os métodos é um erro:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

Uma função que pode falhar retorna um result: `!` para um result sem valor de sucesso,
ou `!T` para um result que carrega um.

## Lendo os dados do erro

Um erro customizado é um valor de struct normal retornado de uma função `!`. Porque
é uma struct, o chamador pode ler seus campos depois de uma verificação de tipo:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` verifica o tipo dinâmico e desembrulha `err` para ele dentro do
ramo.

## Casando em um tipo de erro

`match` é a versão múltipla de `is`:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

Diferente de um `match` em um tipo soma, o compilador não conhece todo tipo de erro que uma
função pode retornar - `err` é uma interface `IError`. Um `match` sem `else`
silenciosamente não faz nada para um erro não casado, então sempre escreva o `else`:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

Só `after match` é impresso: o `BError` não casou nenhum braço e nenhum erro foi
reportado.

## Propagando um erro customizado

`or { return err }` encaminha o erro inalterado, tipo incluído:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## Aprofundando

**`code()` é obrigatório.** Uma struct com só `msg()` não é um erro. Fazer cast dela
para `IError` dá uma mensagem precisa - "`M` doesn't implement method `code` of
interface `IError`" - enquanto retorná-la de uma função `!T` só diz que ela
não pode ser usada como o tipo result. Embeder a struct vazia `Error` fornece
um `code()` de 0:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` não é `msg()`.** `IError.str()` retorna a mensagem e anexa o
código quando ele é positivo:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` retorna um `MessageError`, não o `Error` vazio.**
`error('plain')` tem código 0, e `err is Error` é falso para ele:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**Um erro pode carregar um enum.** O código pode ser derivado de um campo, o que
mantém o código numérico e os dados estruturados em sincronia:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Uma struct com só `msg()` | Erro de compilação: ela não implementa `code()` | Adicione `code()`, ou embuta `Error` |
| `match err` sem `else` | Erros não casados são silenciosamente ignorados | Sempre adicione `else` |
| Tratar `err` como um tipo concreto | É um `IError` | Use `err is T` ou `match` |
| Achatar dados em `error('...')` | A estrutura se perde | Retorne a struct |
| Esperar que `str()` seja igual a `msg()` | `str()` anexa o código | Use `msg()` |

## Referência

| Forma | Significado |
|---|---|
| `IError` | A interface de erro: `msg() string`, `code() int` |
| `error('message')` | Um `MessageError` com código 0 |
| `error_with_code('message', code)` | Um `MessageError` com um código |
| `err.msg()`, `err.code()`, `err.str()` | A mensagem, o código e a forma de exibição do erro |
| `err is T` | Teste de tipo; `err` é um `T` dentro do ramo |
| `match err { T { } else { } }` | Despacha no tipo do erro |
| `struct E { Error }` | Herda um `code()` padrão |

## Exercícios

1. Escreva um `ConfigError` que carrega o caminho de um arquivo de configuração ausente, e
   retorne-o de uma função `load_config(path string) !`.
2. Escreva `fn safe_div(a int, b int) ?int` e dois locais de chamada: um que
   propaga, um que substitui por um padrão.
3. Transforme uma função `!string` em uma `?string` e anote o que muda em
   cada local de chamada.
