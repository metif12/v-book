# Capítulo 11: Testes

O framework de testes de V é embutido: um arquivo `_test.v`, funções que começam com
`test_`, e um comando. Não há test runner para instalar, nem biblioteca de asserção
para escolher, nem test doubles para conectar.

## A forma de um teste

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

## Arquivos de teste em detalhe

Um arquivo de teste geralmente declara o mesmo módulo que o código que testa, então ele pode
chamar funções privadas:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Duas funções rodam em volta de toda a suíte: `testsuite_begin` antes do primeiro
teste e `testsuite_end` depois do último - o lugar para abrir um fixture compartilhado
e fechá-lo de novo.

Uma função de teste pode retornar um erro. Se o erro se propaga para fora da
função, o teste falha, o que torna possível testar o caminho de falha
sem asseverar sobre o tipo do erro:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Uma pasta chamada `testdata` ao lado dos seus arquivos `_test.v` é ignorada pelo test
runner, então ela pode guardar fixtures: arquivos de texto para fazer parse, códigos V
deliberadamente quebrados, e qualquer outra coisa que um teste precise ler. `@VEXE` guarda o
caminho do compilador, então um teste consegue localizar a toolchain sob a qual roda:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Executando um subconjunto

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` aceita uma lista separada por vírgulas de padrões glob. Sem wildcard
um padrão casa exatamente com o nome de um teste; `test_add*` casa `test_add` e
`test_add_negative`. Um arquivo `_test.v` sem função correspondente é pulado
por inteiro.

`-stats` reporta cada teste por nome, seu tempo, e quantas asserções ele fez:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## Aprofundando

**Asserts podem continuar.** Enquanto prototipa, um assert que aborta esconde
tudo depois da primeira falha. Marque a função com
`@[assert_continues]` e todo assert que falha imprime e a função continua:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

Uma execução que falha reporta cada assert em vez de parar no primeiro:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

O atributo funciona em funções de teste também: um teste que falha com ele reporta
todo assert falho, não só o primeiro.

**Asserts desaparecem de builds de produção.** Todo `assert` é removido quando
o programa é compilado com `-prod`. Asserts documentam um invariante durante o
desenvolvimento; eles não são uma camada de validação. Um programa que conta com um
assert para rejeitar entrada ruim não tem essa verificação em produção.

**`-stats` conta asserções por teste.** A contagem no relatório é o número
de asserts que rodaram naquela função, o que é uma forma rápida de detectar um teste que
retorna cedo.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Arquivo não nomeado `_test.v` | `v test` o ignora | Renomeie para `name_test.v` |
| Função não nomeada `test_` | Ela não roda | Prefixe com `test_` |
| `v -assert continues` | Opção desconhecida | Use `@[assert_continues]` |
| Contar com um assert em produção | `-prod` o remove | Valide explicitamente |
| Um teste retornando um erro por acidente | O teste falha com "failed propagation" | Trate, ou assevere sobre ele |
| Um assert sem mensagem | O relatório mostra só a expressão | Adicione `, 'context ${x}'` |

## Referência

| Forma | Significado |
|---|---|
| `_test.v` | O sufixo que marca um arquivo de teste |
| `fn test_name()` | Uma função de teste |
| `assert cond, 'message'` | Verifica, aborta na falha |
| `@[assert_continues]` | Reporta toda falha e continua |
| `testsuite_begin` / `testsuite_end` | Rodam antes/depois da suíte |
| `testdata/` | Pasta de fixtures ignorada pelo runner |
| `@VEXE` | Caminho do compilador V |
| `v test .` | Executa todo teste abaixo de um diretório |
| `v test file_test.v` | Executa um arquivo de teste |
| `v -stats test .` | Tempo por teste e contagens de asserções |
| `v test . -run-only PAT` | Executa só testes correspondentes |
| `-prod` | Remove todos os asserts |

## Exercícios

1. Escreva um arquivo `_test.v` para uma função que você escreveu antes, com um teste para
   o caminho de sucesso e um para o caminho de falha.
2. Marque uma função de teste com `@[assert_continues]`, dê a ela três asserts que todos
   falham, e leia o relatório inteiro.
3. Adicione uma pasta `testdata/` com um arquivo fixture, e leia-o de um teste.
