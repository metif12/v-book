# Arquivos de teste e execução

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
