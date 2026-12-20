# Capítulo 17: Ferramentas

O comando `v` é uma toolchain, não só um compilador. Este capítulo cobre os
comandos que você realmente vai usar, o que cada um faz, e o que ele imprime.


## Neste capítulo

- [Comandos do dia a dia](ch17-01-everyday-commands.md)
- [Depuração e scripts](ch17-02-debugging-and-scripts.md)
- [Despejar uma expressão](ch17-03-dumping-an-expression.md)
- [Shaders de GPU](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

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

[Capítulo 18: Compilação Cruzada e Implantação](ch18-cross-compilation-and-deployment.md)
