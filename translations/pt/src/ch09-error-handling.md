# Capítulo 9: Tratamento de Erros

Na maioria das linguagens uma falha é uma exceção: ela desenrola a pilha e pode aterrissar
em qualquer lugar. Em V uma falha é um valor, e o chamador precisa lidar com ela. Há
duas formas:

- **Option** `?T` - ou um `T` ou `none`. Use quando a única resposta útil
  é "não há nada".
- **Result** `!T` - ou um `T` ou um erro. Use quando algo deu errado
  e o chamador pode querer saber por quê.

O compilador rastreia ambos, então você não pode usar o valor de uma chamada que falha sem
tratá-la ou propagá-la. Este capítulo cobre os dois tipos, o bloco `or`
que os trata, e como definir seus próprios tipos de erro. Suas três seções
detalham cada parte.

## O básico

Uma função option retorna um valor ou `none`:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

Uma função result retorna um valor ou um erro:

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

## Duas formas, uma ideia

| | Option `?T` | Result `!T` |
|---|---|---|
| Valor de sucesso | o `T` | o `T` |
| Valor de falha | `none` | um `IError` |
| Propague com | `?` | `!` |
| Trate com | `or { }`, guarda `if` | `or { }`, guarda `if` |

A sintaxe de tratamento é a mesma para ambos. O que difere é o valor de falha:
`none` não carrega informação, um erro carrega uma mensagem e um código.

## Tratando uma falha

`or { }` é o cavalo de batalha. O bloco roda só na falha, e sua última
expressão é o valor de fallback:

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

O bloco também pode sair da função em vez de produzir um valor:

- `or { return }` - desista, em uma função sem valor de retorno.
- `or { return none }` - transforme a falha em `none`, em uma função `?T`.
- `or { return err }` - encaminhe a falha inalterada, em uma função `!T`.
- `or { panic(err) }` - aborte, quando a falha não é recuperável.

Uma guarda `if` desembrulha em caso de sucesso e dá à falha seu próprio ramo:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## Propagando

Dentro de uma função option, `?` depois de uma chamada retorna `none` para cima. Dentro de uma
função result, `!` retorna o erro para cima:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` só propaga um option e `!` só propaga um result. O compilador
verifica que o chamador retorna o tipo correspondente.

## Aprofundando

- **`err` tem escopo.** Ele existe só dentro de um bloco `or` ou do ramo
  `else` de uma guarda `if`. É um `IError`, com `msg()` e `code()`.
- **`main` não pode falhar.** `fn main() !` é um erro de compilação ("function `main`
  cannot return values"), então trate o result em `main`.
- **Options não são booleanos.** `if x` onde `x` é `?int` é um erro de compilação;
  use `if x != none`, uma guarda `if`, ou `or`.
- **`match` não desembrulha.** Em `match opt { none { } else { } }` o
  ramo `else` ainda guarda o option, não o valor.
- **Canais podem carregar uma falha.** `ch.close(error('producer stopped'))`
  faz `<-ch or { }` expor esse erro como `err` quando o buffer é drenado.

Uma falha que você não consegue tratar é um erro de programação, e `panic` é a ferramenta
certa para ela: um estado impossível, um invariante quebrado. Retorne um erro para
tudo de que um chamador poderia razoavelmente se recuperar: um arquivo ausente, entrada ruim,
uma requisição falha. A I/O da biblioteca padrão retorna erros; reserve `panic` para
estados que nunca deveriam acontecer.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `x := f()` quando `f` retorna `!T` ou `?T` | Erro de compilação: a chamada precisa ter um bloco `or` ou `!`/`?` | Adicione `or { ... }` ou propague |
| Descartar um result como instrução | Aviso: deveria ter um bloco `or` ou `!` | Trate |
| `if x` onde `x` é `?int` | Erro de compilação: tipo não-bool `?int` usado como condição de if | `if x != none`, ou uma guarda `if` |
| `or { none }` | Erro de compilação: o bloco `or` precisa fornecer um valor do tipo `T` | `or { return none }` |
| `r()?` em um Result | Erro de depreciação: propagar um Result como um Option | Use `r()!` |
| `o()!` em um Option | Erro de compilação: para propagar um Result, a chamada precisa retornar um Result | Use `o()?` ou `or` |
| `fn main() !` | Erro de compilação: `main` não pode retornar valores | Trate o erro dentro de `main` |
| Usar `err` fora de `or`/`else` | Nome indefinido | Mova o código para dentro do bloco |

## Referência

| Forma | Significado |
|---|---|
| `?T` | Option: um `T` ou `none` |
| `!T` | Result: um `T` ou um `IError` |
| `!` | Result sem valor de sucesso |
| `none` | A ausência de um valor |
| `error('message')` | Um valor de erro com uma mensagem |
| `error_with_code('message', code)` | Um valor de erro com uma mensagem e um código |
| `x or { fallback }` | Desembrulha, ou roda o bloco |
| `x?` | Propaga `none` (o chamador retorna `?T`) |
| `x!` | Propaga o erro (o chamador retorna `!T`) |
| `if x := f() { } else { }` | Desembrulha no ramo de sucesso |
| `if x != none { }` | Verifica um option, desembrulhado dentro do ramo |
| `err` | A falha dentro de `or`/`else` |
| `err.msg()`, `err.code()` | A mensagem e o código do erro |

## Exercícios

1. Escreva `half(n int) ?int` que retorna `none` para um `n` ímpar. Chame uma vez
   com `or { 0 }` e uma vez com `or { return }`.
2. Escreva `read_text(path string) !string` em volta de `os.read_file`. Chame com
   `or { panic(err) }` e com uma string de fallback.
3. Chame uma função `!int` de dentro de uma função `?int`. Leia o erro do
   compilador, depois corrija com `or { return none }`.

O resto deste capítulo cobre cada peça por vez:
[Tipo Option](ch09-01-option-type.md), [Tipo Result](ch09-02-result-type.md),
e [Erros Customizados](ch09-03-custom-errors.md).
