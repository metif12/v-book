# Apêndice G: Como V é Feito

V é escrito em V. O compilador que você executa é um programa V que compila a si mesmo - uma propriedade chamada *self-hosting* - e a toolchain inteira é distribuída como código que você pode ler.

## O pipeline

Um compilador transforma texto em outro programa. V faz isso em estágios, cada um um diretório sob `vlib/v/`:

| Estágio | Diretório | Trabalho |
|---|---|---|
| Scan | `scanner/`, `token/` | Quebra o texto fonte em tokens |
| Parse | `parser/` | Constrói a árvore sintática |
| Check | `checker/` | Verifica tipos e reporta erros |
| Transform | `transform/`, `markused/` | Reescreve e poda a árvore |
| Generate | `gen/` | Emite a linguagem alvo |

O compilador que executa este pipeline é o **V3**, que é o padrão desde
a V 0.5.3. O compilador de compatibilidade mais antigo e sua flag `-new-compiler` foram
removidos naquela release.

A saída vai para um dos backends em `gen/`:

- `gen/c/` - o backend C principal: o código V vira C, depois um compilador C constrói o binário.
- `gen/js/` - saída JavaScript para `-b js`.
- `gen/amd64/`, `gen/arm64/` - backends nativos de código de máquina.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - um gerador V-para-V.

Por padrão V compila através de C usando o TCC incluído para builds rápidos; `-cc gcc` ou `-cc clang` troca o compilador C, e `-b js` ou `-b native` troca o backend.

Você pode ver o C gerado você mesmo:

```bash
v -o program.c program.v    # write the C instead of a binary
```

O mesmo comando apontado para o código-fonte do próprio compilador produz o C do compilador - que é como o arquivo de bootstrap abaixo foi feito.

## Bootstrap e v self

`vc/v.c` é uma versão C gerada do compilador, commitada no repositório. Ela existe para que V possa ser compilado por um compilador C comum antes que qualquer compilador V exista:

1. Um compilador C compila `vc/v.c` em um `v` funcional.
2. Esse `v` compila os códigos-fonte V reais.
3. `./v self` recompila o compilador a partir de seu próprio código.

## As ferramentas de linha de comando

| Diretório | O que é |
|---|---|
| `cmd/v/` | O front end de `v`: parsing de argumentos e despacho |
| `cmd/tools/` | As ferramentas por trás dos subcomandos: `vpm`, `vcreate` (`v new`/`v init`), `vdoc`, e mais |
| `vlib/v/driver/` | O driver do compilador: executa o pipeline e os backends |

As ferramentas são programas V comuns: `v install` executa a ferramenta `vpm`, exatamente como os scripts `tools/` do próprio livro.

## A suíte de testes é a especificação

V ainda não tem uma especificação formal da linguagem. A referência é `doc/docs.md` mais os testes do compilador:

- `vlib/v/tests/` - comportamento da linguagem, um pequeno programa por recurso.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - diagnósticos esperados.
- `vlib/v/slow_tests/` - casos maiores e mais lentos.

Quando documentação e implementação discordam, o compilador e seus testes são a fonte da verdade - e é por isso que cada afirmação neste livro foi verificada contra o compilador.

## Lendo o código-fonte

O compilador é pequeno o bastante para navegar:

1. Comece por `cmd/v/v.v` - o ponto de entrada.
2. Siga um comando, por exemplo `v run file.v`, até `vlib/v/driver/`.
3. Leia `scanner` → `parser` → `checker` → `gen/c` nessa ordem.

Todo módulo sob `vlib/` segue as mesmas regras que este livro ensina: um diretório é um módulo, e `module <name>` corresponde a ele.

## Próximo

[Apêndice H: Exercícios](appendix-h-exercises.md)
