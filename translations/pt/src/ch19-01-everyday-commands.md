# Comandos do dia a dia

Formata código-fonte V. `v fmt` escreve o código formatado na saída padrão,
então `-w` é o que muda o arquivo:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` e `-c` ambos verificam, `-c` sendo o mais rápido dos dois e `-verify`
o mais preciso. `-w` é o que você quer ao salvar. Para deixar um bloco de código
exatamente como escrito, envolva-o em `// vfmt off` e `// vfmt on`.

Por padrão `v fmt` também migra o módulo `json` removido para `json2`; passe
`-no-migrate-json2` para deixar os imports em paz.

## v vet

Reporta construções suspeitas de código. É sobre correção e forma, não
compilação, então rode antes de `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Ele também sinaliza deslizes de estilo como indentação com espaços, o que o torna um par
extra de olhos barato em um arquivo que ainda não passou por `v fmt`.

## v test

Executa os arquivos `_test.v` de um diretório ou de um arquivo:

```bash
v test .
v test mymodule/mymodule_test.v
```

Funções `test_` são chamadas automaticamente, e `assert` dentro delas registra
a falha com sua localização.

### Executando um teste específico

`-run-only` aceita um padrão glob, e só as funções `test_` que casam rodam.
Um arquivo sem função correspondente é pulado:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Globs suportam `*` e `?` - eles não são expressões regulares. Um erro de digitação no
padrão não casa nada, e V ainda reporta sucesso, então confira o total.

### Mais opções de teste

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

Gera a documentação de um módulo a partir de seus comentários de documentação. Um módulo é
nomeado em vez de apontado:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` renderiza a documentação de todo módulo da biblioteca padrão de
uma vez. `-all` inclui declarações privadas, `-os cross` documenta os símbolos de toda
plataforma, e `-check-examples` compila os exemplos nos comentários
de documentação sem executá-los.
