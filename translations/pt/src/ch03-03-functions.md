# Funções

Uma função é um pedaço de trabalho com nome: dê a ela um nome, os valores de que precisa
(parâmetros), e o que ela devolve (o tipo de retorno). V tem funções simples
e métodos em tipos - esta página cobre funções simples; métodos estão em
[Structs](ch05-structs.md).

## Declarando e chamando

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

Lendo a assinatura da esquerda para a direita: `fn`, o nome, os parâmetros como
pares `nome tipo`, depois o tipo de retorno. `main` é especial: ela não recebe
parâmetros e não retorna nada.

## Parâmetros são imutáveis

Como toda variável, um parâmetro é somente leitura a menos que declarado de outra forma:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` só é permitido para arrays, interfaces, maps, ponteiros e structs.
Para um número, retorne o novo valor:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

Quando o argumento é uma struct ou um array, `mut` deixa a função mudar o
valor do chamador - isso é coberto em
[Posse e Memória](ch04-ownership-and-memory.md).

## Retornando valores

Uma função pode não retornar nada, um valor, ou vários:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` é uma tupla de tipos de retorno. No local da chamada você pode desempacotar todos
eles, ou descartar um com `_`:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` também para a função cedo, o que muitas vezes é mais claro que aninhar:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## Funções variádicas

Um parâmetro escrito `...T` aceita qualquer número de argumentos do tipo `T`, ligados
como um array:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## Funções são hoisted

Uma função pode ser chamada antes da linha que a declara:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## Funções como valores

O tipo de uma função é escrito `fn (int) int` - parâmetros entre parênteses, depois
o tipo de retorno. Isso torna funções passáveis como qualquer outro valor:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

Funções anônimas escritas com `fn (...) { ... }` são cobertas com mais profundidade
em [Recursos Funcionais](ch13-functional-features.md).

## Recursão

Uma função pode chamar a si mesma; o caso base a para:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## Funções que podem falhar

Um tipo de retorno `?T` significa "um valor ou nada", e `!T` significa "um valor ou um
erro". O chamador precisa tratar a falha antes de usar o valor:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

Esse é o assunto de [Tratamento de Erros](ch09-error-handling.md).

## Aprofundando

- Funções não têm valores padrão para parâmetros e V não tem sobrecarga: cada
  nome é declarado uma vez.
- Tudo declarado dentro de uma função é local a ela; nada escapa
  exceto pelo valor de retorno (ou um argumento `mut`).
- `@[inline]` pede ao compilador que coloque uma função pequena inline - uma dica para
  caminhos quentes, coberta em [Desempenho](ch22-performance-and-benchmarking.md).

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `mut` em um parâmetro `int` | Erro de compilação: argumentos mutáveis só são permitidos para arrays, interfaces, maps, ponteiros, structs ou seus aliases | Retorne o novo valor |
| Mudar um parâmetro | Erro de compilação: ele é imutável | Declare-o `mut` (structs/arrays) ou retorne um valor |
| Esquecer o tipo de retorno | A função não pode retornar um valor | Adicione `int`, `string`, ... depois dos parâmetros |
| Duas funções com o mesmo nome | Erro de compilação | Renomeie uma |

## Exercícios

1. Escreva `max(a int, b int) int` sem usar um builtin.
2. Escreva `count_vowels(s string) int`, depois imprima para `'naïve'`.
3. Escreva um `fib(n int) int` recursivo e compare `fib(10)` com uma versão iterativa.

## Próximo

[Comentários](ch03-04-comments.md)
