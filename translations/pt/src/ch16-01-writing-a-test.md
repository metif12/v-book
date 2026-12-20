# Escrever um teste

Um teste vive em um arquivo cujo nome termina em `_test.v`, em uma função cujo nome
começa com `test_`:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Rode o arquivo, ou o diretório:

```bash
v math_test.v
v test .
```

Um arquivo `_test.v` é compilado como seu próprio programa, então ele não afeta o
build normal de forma alguma. `v test .` percorre a árvore de diretórios e executa todo
arquivo `_test.v` abaixo dela.

## O que um assert imprime

Um `assert` verifica que sua expressão é verdadeira, e quando ela falha o programa
aborta. Os valores de cada lado de uma comparação são impressos, então um valor inesperado
se nomeia:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Isso passa. Um assert que falha reporta a expressão, ambos os valores, e sua
mensagem. Para `assert i < 1, 'assertion failed for i: ${i}'` com `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

A mensagem é qualquer expressão string, então ela pode interpolar a variável do laço.

## Seu primeiro teste

Um teste fica em um arquivo cujo nome termina em `_test.v`, ao lado do código que testa, e cada teste é uma função cujo nome começa com `test_`:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Rode da raiz do projeto:

```bash
v test .
```


## Executando testes

| Comando | Executa |
|---|---|
| `v test .` | Todo arquivo `_test.v` sob o diretório atual |
| `v test path/` | Todo teste naquela árvore de diretórios |
| `v path/add_test.v` | Um arquivo de teste diretamente (como você reproduz uma falha única) |


## Lendo uma falha

Quando uma asserção falha, V mostra o arquivo, a linha, a função, a
expressão e os dois lados:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

O valor da esquerda é o que a expressão produziu (`0`); o da direita é o que o
teste esperava (`1`). A correção é ou o código ou a expectativa - aqui o
teste estava errado: `-1 + 1` é `0`.


## Uma execução que passa

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Tempos mudam a cada execução; a linha de resumo - `1 passed, 1 total` - é o que importa.


## Como os testes são encontrados

- O arquivo deve terminar em `_test.v`.
- A função deve começar com `test_` e não receber argumentos.
- Arquivos de teste pertencem ao mesmo módulo que o código ao lado, então helpers são chamáveis diretamente, sem imports.


## Asserções

`assert` é o coração de um teste: ele verifica uma expressão e aborta o teste
com um relatório quando ela é falsa.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Qualquer coisa que seja `bool` pode ser asseverada: comparações, pertencimento (`x in arr`), verificações de tipo `is`, chamadas a funções que retornam `bool`.

