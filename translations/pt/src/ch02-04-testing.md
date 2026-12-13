# Testes com v test

Testes são documentação executável: eles mostram o que o código deveria fazer e falham quando ele para de fazer isso. V traz um executor de testes, então não há nada para instalar.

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

## Aprofundando

- Testes rodam em paralelo por padrão, então eles não devem depender da ordem uns dos outros nem de arquivos compartilhados.
- Um teste que retorna `!` ou `?` pode propagar erros em vez de asseverá-los.
- O capítulo completo - cobertura, benchmarks, atributos de assert, layout de projeto - é [Capítulo 11: Testes](ch11-testing.md).

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Função chamada `add_test()` | Nunca descoberta como teste | Renomeie para `test_add()` |
| Arquivo chamado `tests.v` | Não é pego | Renomeie para `tests_test.v` |
| Função de teste com parâmetros | Não executa | Não receba argumentos |
| Asseverar `assert x = 1` | Atribuição, não comparação | Use `==` |

## Exercícios

1. Escreva um `div(a int, b int) int` e um teste para ele, incluindo o que acontece quando `b` é 0.
2. Quebre uma asserção de propósito e leia o relatório de falha.
3. Teste uma função que retorna `?int`: assevere `none` e um valor real.

## Próximo

[Capítulo 3: Conceitos Comuns](ch03-common-concepts.md)
