# Capítulo 19: Ferramentas

O comando `v` é uma toolchain, não só um compilador. Este capítulo cobre os
comandos que você realmente vai usar, o que cada um faz, e o que ele imprime.

## O básico

### v fmt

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

### v vet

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

### v test

Executa os arquivos `_test.v` de um diretório ou de um arquivo:

```bash
v test .
v test mymodule/mymodule_test.v
```

Funções `test_` são chamadas automaticamente, e `assert` dentro delas registra
a falha com sua localização.

#### Executando um teste específico

`-run-only` aceita um padrão glob, e só as funções `test_` que casam rodam.
Um arquivo sem função correspondente é pulado:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Globs suportam `*` e `?` - eles não são expressões regulares. Um erro de digitação no
padrão não casa nada, e V ainda reporta sucesso, então confira o total.

#### Mais opções de teste

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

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

## Aprofundando

### Lendo código através do compilador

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

### Cobertura

Cobertura é um processo de duas etapas: compile com `-coverage`, execute, depois leia os
contadores.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Apague o diretório de cobertura entre execuções: os contadores são anexados, então um
antigo reporta cobertura que não existe mais. `-no-skip-unused` às vezes é necessário
para que funções só alcançáveis por reflexão sejam compiladas e contadas.

### Encolhendo um erro de compilador

`v reduce` minimiza um programa que falha para o menor código-fonte que ainda
reproduz o erro:

```bash
v reduce -m 'unknown function' bad.v
```

Sem `-m`, ele só procura um erro de compilação C, então um erro de checker precisa
do texto passado. O resultado cai em `rpdc_<file>.v` na pasta atual.
Combine com `v bug`, que abre uma issue pré-preenchida no GitHub, para o relatório
carregar um reprodutor mínimo em vez do arquivo que você estava editando.

### Higiene de projeto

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

### Embutindo arquivos

`v bin2v` transforma arquivos arbitrários em constantes V, então um programa pode carregar suas
imagens e fontes em vez de lê-las do disco:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

O arquivo gerado guarda `logo_png` e `logo_png_len` (constantes privadas, então
gere no módulo que as usa). Sem `-w` o código vai para
stdout. Para um arquivo, `$embed_file('logo.png')` faz o mesmo em tempo de compilação.

### Cronometrando e repetindo

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` é a resposta quando você se pergunta qual de dois comandos é realmente
mais barato. `v repeat` executa um comando várias vezes e reporta uma média e dispersão,
com execuções de aquecimento `-w`, séries `-s` e limites de regressão `-m`/`-f` para CI.
`v retry` é para chamadas de rede instáveis ou uma porta ocupada; `-r` e `-t` mudam seus
limites, e `--` antes do comando mantém as flags dele fora do parser de V.

### Conversando com agentes de código: v mcp

V traz um servidor Model Context Protocol (MCP) que expõe o próprio compilador
como ferramentas. MCP é o protocolo que agentes de código e editores falam; o servidor é como
um agente pergunta algo a V em vez de adivinhar.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

As ferramentas respondem perguntas que só o compilador responde: que projeto é este
(`v_project_info`), o que um arquivo declara (`v_symbols`), o que está em uma posição
(`v_symbol_at`), onde um símbolo é usado (`v_references`), uma assinatura da stdlib
(`v_stdlib_doc`), se o código passa na checagem de tipos (`v_check`), se os testes passam
(`v_test_run`), as rotas de um app veb (`v_veb_routes`), mais ferramentas de formatador,
rename e edição protegida (`v_format`, `v_rename_symbol`, `v_edit_replace`).
O parser e o formatador rodam no processo, então respondem corretamente sobre código
que ainda não compila; `v_check` executa o compilador, então sua resposta é a que
um build daria.

Registre o servidor em um cliente em vez de editar o JSON dele à mão:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Os clientes que ele conhece:

| Cliente | Arquivo de usuário | Arquivo de projeto | Chave |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` do Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Uma entrada do opencode, como `v mcp install` a escreve, parece com isto:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Os outros clientes usam uma string `command` mais um array `args` em vez de um
único array `command`. A entrada nomeia o compilador que rodou o instalador, pelo
caminho completo, então continua funcionando quando o `PATH` muda. O instalador edita o arquivo
textualmente: comentários ao redor da entrada sobrevivem, outras configurações ficam intactas, e
JSON inválido é reportado em vez de reescrito. Ele não escreve token nem
credencial - não há nada para autenticar.

Um ciclo útil uma vez que o servidor está conectado:

1. `v_project_info` uma vez, para aprender o módulo, o compilador e a raiz.
2. `v_symbols` antes de ler um arquivo; ele carrega os comentários de documentação.
3. `v_check` depois de cada mudança; ele retorna arquivo, linha e coluna.
4. `v_test_run` para comportamento - `v_check` não pega um resultado errado.

O servidor também publica recursos: todo texto de ajuda instalado é legível como
`v://help/<topic>`, e as skills embutidas são legíveis como
`skill://<name>/<path>`.

### Skills de agente: v skills

O compilador também carrega skills de agente - conjuntos curtos de instruções que um agente
carrega quando uma tarefa casa com elas. Uma skill é um diretório com um ponto de entrada
`SKILL.md`, o layout que agentes de código já leem.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Skills de projeto ficam em `.agents/skills/<name>/` e as globais em
`~/.agents/skills/<name>/`. Instale só o que o trabalho precisa: um agente pode carregar
os nomes e descrições no seu contexto e carregar a skill completa sob demanda.
A instalação registra o que escreveu em `origin.json` ao lado dos diretórios de skills,
que é como `update` distingue uma cópia antiga inalterada (`stale`) de uma
editada localmente (`edited or unrecorded`). `--force` sobrescreve edições locais,
`--dry-run` mostra uma prévia, e `v up -skills` atualiza as skills globais enquanto
atualiza o V.

### Saída do compilador amigável a agentes

Um agente lendo a saída do compilador quer estrutura, não um trecho de código. Três
flags controlam isso:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` imprime cada erro, aviso e notificação como um objeto JSON por linha
no stderr, com `file`, `line`, `col`, `end_line`, `end_col`, `severity` e
`message`. Linhas e colunas começam em 1 e as colunas contam bytes.

`-agent-errors` implica `-json-errors` e adiciona `error_code` (um código estável
como `E_CHECK_UNDEFINED_VAR`), `context_snippet` (a linha de origem problemática),
`explanation`, `suggested_fix`, `doc_url` e `location`. Os códigos estão
documentados em `SKILL.md` na raiz do repositório V. `-ai-diagnostics` e
`-agent-diagnostics` são aceitos como aliases. `v mcp` pede esta forma para
`v_check` e `v_test_run` automaticamente, então um agente usando o servidor MCP a recebe
sem passar a flag.

Para um arquivo contendo `x := y + 1` onde `y` não está definido, `-agent-errors`
imprime isto (formatado aqui; o compilador o imprime em uma linha):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` e `-nocolor` forçam a coloração ANSI ligada ou desligada; um arquivo de log ou um pipe
quer `-nocolor`. `-W` transforma avisos em erros, que é o que um job de CI quer.
Diagnósticos vão para stderr, então stdout fica limpo para a saída do próprio programa.

### Verificando um build

`-check` é uma flag de build: ele varre, faz parse e verifica toda função sem
produzir um binário.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

É a resposta rápida para "isto ainda compila", e é o que um editor
executa ao salvar. Ele não pega erros que só aparecem durante a compilação C ou
a linkagem - para isso você precisa de um build de verdade.

### Compilação cruzada

V pode compilar código para outros sistemas operacionais e arquiteturas de uma
máquina:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Compilação Cruzada e Implantação](ch21-cross-compilation-and-deployment.md)
cobre builds de produção e o pipeline de release.

### Profiling

Profiling é uma flag de build em vez de um comando. `-profile` instrumenta o
programa, escreve um profile quando ele sai, e `-prof` é a grafia mais curta:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

O relatório tem cinco colunas: contagem de chamadas, tempo total, tempo exclusivo, tempo
médio, e o nome da função. A coluna de tempo exclusivo é o que mostra onde o
programa realmente gasta seu tempo, e é nela que se ordena:

```bash
sort -n -k3 profile.txt | tail
```

Companheiros úteis:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Para uma medição rápida, um cronômetro dentro do programa geralmente basta -
[Desempenho e Benchmarking](ch22-performance-and-benchmarking.md) tem o
padrão.

### Diagnosticando: v doctor e v env

`v doctor` imprime os detalhes que um relatório de bug precisa: a versão do compilador, o estado
do git, o ambiente, e a toolchain C que encontrou. Ele também sinaliza uma `vlib`
que não pertence ao executável `v`, ou um checkout que não está no
commit de onde V foi compilado.

```bash
v doctor
```

`v env` imprime as configurações que o compilador usa, uma por linha, com o valor
para o qual V recorreria quando uma variável não está definida - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`. Um nome dá só seu valor, que é o que uma
substituição de shell quer, e `-json` dá todos eles como um objeto:

```bash
v env
v env VMODULES
v env -json
```

### Acompanhando: v up e v clean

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

## Pacotes e ferramentas

Módulos são instalados do [VPM](https://vpm.url4e.com) em `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Dependências resolvidas para um projeto são registradas em `v.mod.lock`, e
`v install --locked` se recusa a resolvê-las de forma diferente.

`v link` cria um symlink do projeto atual em `~/.vmodules`, que é como você
desenvolve um módulo e o usa ao mesmo tempo. `v unlink` desfaz.

`v tool NAME` compila e executa um módulo de ferramenta por nome, do jeito que um import
o resolveria - nenhum caminho para lembrar:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Rodar `v fmt` e esperar que o arquivo mude | O código formatado é impresso | Use `v fmt -w` |
| Usar `v fmt -c` como único portão de CI | É mais rápido mas menos preciso que `-verify` | Use `-verify` na CI |
| Um erro de digitação em `-run-only` | Nada casa, e V reporta sucesso com 0 testes | Confira o padrão e o total |
| Esperar que `v -check` pegue erros de C | Só código V é parseado e verificado | Faça um build de verdade também |
| `v up` dentro de um pipeline de CI | Muda o compilador sob o build | Fixe uma versão |
| Ler `v doctor` como opcional em um relatório de bug | Ele carrega os avisos de incompatibilidade vlib/compilador | Cole inteiro |
| Rodar `v watch` em um script | Ele continua rodando e reexecuta a cada mudança | Rode em um terminal |
| Reutilizar um diretório de cobertura | Contadores são anexados, então o relatório fica obsoleto | Apague entre execuções |
| Parsear diagnósticos coloridos em um script | Escapes ANSI poluem o texto | `-nocolor`, ou `-json-errors` para estrutura |
| Esperar que `v mcp install` precise de um token | A entrada nomeia o compilador, nada mais | Nada para configurar |

## Referência

| Comando | O que responde |
|---|---|
| `v fmt` | O código está formatado? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Algo parece suspeito? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Os testes passam? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | O que este módulo documenta? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Qual é a forma deste arquivo? (`-p` para JSON em stdout) |
| `v where` | Onde este símbolo é declarado? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | O que importa este módulo? |
| `v reduce` | Qual é o menor código-fonte que ainda falha? |
| `v cover` | O que a execução de testes executou? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Quais funções públicas não têm comentário de documentação? (`-p`, `--verify`) |
| `v check-md` | Os blocos V neste Markdown compilam? |
| `v bump` | Avança a versão em `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Embute estes arquivos como constantes V |
| `v time`, `v repeat`, `v retry` | Quanto tempo leva, e é instável? |
| `v mcp` | Como um agente de código fala com este compilador? (`serve`, `tools`, `install`) |
| `v skills` | Quais skills de agente este compilador traz? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | O código V ainda compila? |
| `v -json-errors`, `v -agent-errors` | Uma ferramenta consegue ler os diagnósticos como JSON? (a forma de agente implica a de JSON) |
| `v -color`, `v -nocolor` | Os diagnósticos devem manter cores ANSI? |
| `v -profile` | Onde o programa gasta seu tempo? |
| `v doctor`, `v env` | O que esta instalação está fazendo? |
| `v up`, `v clean` | Atualiza o compilador, remove restos de build |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Gerenciamento de pacotes |
| `v link`, `v unlink` | Usa um checkout local como módulo instalado |
| `v tool` | Executa um módulo de ferramenta por nome |

## Exercícios

1. Rode `v fmt -l .` em um projeto, formate um arquivo listado com `-w`, e confirme que ele desaparece da lista.
2. Adicione duas funções `test_`, faça uma falhar, e rode só a outra com `-run-only`.
3. Compile um programa pequeno com `-profile profile.txt`, depois ordene o relatório por tempo exclusivo e nomeie a função mais lenta.

## Próximo

[Capítulo 20: Projeto Final: Aplicação Web](ch20-final-project.md)
