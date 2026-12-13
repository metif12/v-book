# Tipo Result

Um result é um valor que pode carregar uma falha: `!T` é ou um `T` ou um erro.
Diferente de uma exceção, o erro é um valor comum retornado ao chamador, então
nada desenrola a pilha e nada é lançado por cima do seu código. O compilador
te obriga a olhar para ele.

## O básico

Uma função que retorna `!T` ou retorna um valor ou um erro:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

O bloco `or` roda na falha. Aqui o ramo de falha imprime e retorna, então
o caminho de sucesso pode usar `n` diretamente.

## O valor de erro

Dentro de um bloco `or` a falha está disponível como `err`, um `IError` com uma
mensagem e um código numérico:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` cria um erro com código 0; `error_with_code` define ambos.
Erros vindos da biblioteca padrão muitas vezes carregam um código também - um erro de `os`
para um arquivo ausente tem código 2.

Um caminho de falha realista, com a mensagem que o parser produziu:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## Tratando uma falha

O bloco `or` pode produzir o valor de fallback:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

Ele também pode sair da função: `or { return err }` encaminha a falha
inalterada, e `or { panic(err) }` aborta.

Uma guarda `if` desembrulha em caso de sucesso, e seu ramo `else` tem `err`:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## Propagando

`!` depois de uma chamada retorna o erro para o seu chamador:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` faz a mesma coisa explicitamente, e é o idioma quando você
precisa rodar código no meio:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## Aprofundando

**Um result pode não carregar valor.** `!` sozinho significa "pode falhar, nada em
caso de sucesso" - a forma de uma validação ou de uma escrita:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Um result pode carregar vários valores.** `!(int, int)` é um par ou um erro,
e `or` fornece um par:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` não pode retornar um result.** `fn main() !` é um erro de compilação: `main`
não pode retornar valores. Trate a falha dentro de `main`.

**`?` e `!` não são intercambiáveis.** Usar `?` em uma chamada result é
depreciado - o compilador diz "propagating a Result like an Option is
deprecated, use `r(n)!`". Usar `!` em uma chamada option é um erro de compilação ("to
propagate a Result, the call must also return a Result type").

**Canais podem reportar uma falha no fechamento.** `ch.close(error('...'))` guarda um
erro no canal; quando o buffer é drenado, ler dele roda o bloco `or`
com esse erro em `err`:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `x := f()` quando `f` retorna `!T` | Erro de compilação: a chamada precisa ter um bloco `or` ou `!` | Adicione `or { ... }` ou `!` |
| Descartar um result como instrução | Aviso: deveria ter um bloco `or` ou `!` | Trate |
| `r()?` em um Result | Erro de depreciação | `r()!` |
| `o()!` em um Option | Erro de compilação: a chamada precisa retornar um Result | `o()?` ou `or` |
| `fn main() !` | Erro de compilação: `main` não pode retornar valores | Trate o erro em `main` |
| Usar `err` fora de `or`/`else` | Nome indefinido | Mova o código para dentro do bloco |
| Um bloco `or` sem valor para uma chamada `!T` | Erro de compilação: o bloco precisa fornecer um `T` | Retorne um valor, ou `return`/`panic` |

## Referência

| Forma | Significado |
|---|---|
| `!T` | Um `T` ou um `IError` |
| `!` | Pode falhar, sem valor de sucesso |
| `error('message')` | Um erro com código 0 |
| `error_with_code('message', code)` | Um erro com um código |
| `x or { fallback }` | Desembrulha, ou usa o fallback |
| `x or { return err }` | Desembrulha, ou propaga |
| `x or { panic(err) }` | Desembrulha, ou aborta |
| `x!` | Propaga o erro (o chamador retorna `!T`) |
| `if x := f() { } else { }` | Desembrulha; `err` está disponível em `else` |
| `err.msg()`, `err.code()` | A mensagem e o código do erro |
| `!(A, B)` | Um result com vários valores |

## Exercícios

1. Escreva `safe_div(a int, b int) !int` que retorna
   `error('division by zero')` quando `b == 0`. Trate uma vez com um padrão
   e uma vez com `return err`.
2. Escreva uma função `!(int, int)` e desestruture-a em um bloco `or`.
3. Abra um canal, feche-o com `error('stopped')`, e imprima a mensagem
   do bloco `or` de um receive.

## Próximo

[Erros Customizados](ch09-03-custom-errors.md)
