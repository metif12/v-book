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

#### Acompanhando: v up e v clean

`v up` atualiza o compilador V do GitHub, depois verifica o TinyCC incluído em busca de
atualizações e limpa caches obsoletos quando algo mudou:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Um build deixa seu executável ao lado dos fontes, nomeado a partir deles. `v clean`
remove exatamente esse nome, e nada mais:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Builds são cacheados por módulo por padrão: módulos inalterados reutilizam suas declarações
parseadas e objetos nativos, e é por isso que o segundo build de um projeto é
muito mais rápido. `-nocache` desativa isso para um build, e `v wipe-cache` remove
o cache quando você suspeita que ele está obsoleto. (A antiga flag `-usecache` sumiu:
o cacheamento é simplesmente ligado.)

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
## Lendo código através do compilador

Três comandos respondem perguntas sobre uma base de código sem ler todo arquivo:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` sem `-p` escreve `site/main.json` em vez de imprimir. `v where`
recebe um tipo (`fn`, `struct`, `method`, `enum`, `const`, ...) e um nome, e
pesquisa na vlib também a menos que `-mod main` o mantenha no projeto. `v mod why`
imprime um módulo por linha, do projeto até o que você perguntou;
para um módulo que nada importa ele diz isso, que é o caso que vale a pena tratar.

## Higiene de projeto

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` sai com código não-zero quando falta documentação, que é a
forma para CI. `v check-md` compila os exemplos V em um arquivo markdown - a mesma ideia
do próprio `tools/code_check.vsh` deste livro - e reporta blocos quebrados
ou não formatados. `v bump` encontra a primeira linha parecida com versão em `v.mod` (ou nos
arquivos que você nomear) e a incrementa.

## Embutindo arquivos

`v bin2v` transforma arquivos arbitrários em constantes V, então um programa pode carregar suas
imagens e fontes em vez de lê-las do disco:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

O arquivo gerado guarda `logo_png` e `logo_png_len` (constantes privadas, então
gere no módulo que as usa). Sem `-w` o código vai para
stdout. Para um arquivo, `$embed_file('logo.png')` faz o mesmo em tempo de compilação.

## Verificando um build

`-check` é uma flag de build: ele varre, faz parse e verifica toda função sem
produzir um binário.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

É a resposta rápida para "isto ainda compila", e é o que um editor
executa ao salvar. Ele não pega erros que só aparecem durante a compilação C ou
a linkagem - para isso você precisa de um build de verdade.

## Compilação cruzada

V pode compilar código para outros sistemas operacionais e arquiteturas de uma
máquina:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Compilação Cruzada e Implantação](ch18-cross-compilation-and-deployment.md)
cobre builds de produção e o pipeline de release.

