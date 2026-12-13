# Estrutura do Projeto

Um projeto V é um diretório. V compila os arquivos `.v` nele, encontra módulos em seus subdiretórios, e lê um `v.mod` na raiz quando precisa saber o nome e as dependências do projeto.

## O menor projeto

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` declara este arquivo como parte do módulo executável; `fn main()` é o ponto de entrada. De dentro da pasta, `v run .` compila e executa.

## Módulos são diretórios

Um subdiretório é um módulo, e `module <name>` deve corresponder ao nome do diretório:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

A biblioteca padrão de V segue a mesma regra: `vlib/os/` é `module os`. O caminho de busca de módulos é primeiro a pasta do projeto, depois `vlib`, depois as pastas globais de módulos - é por isso que um módulo local sombreia um pacote instalado com o mesmo nome.

## v.mod

O manifesto na raiz. É opcional para um único arquivo, e útil para qualquer coisa publicada ou que dependa de pacotes - veja [v.mod](ch02-02-vmod.md).

## Testes ficam ao lado do código

Um arquivo terminando em `_test.v` pertence ao mesmo módulo e é executado por `v test .`:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Criando um projeto

```bash
v init
```

`v init` cria a estrutura de um projeto no diretório atual (ele faz algumas perguntas): um `main.v` com Hello World, um `v.mod` com o nome da pasta, e um `.gitignore`. `v new my_project` faz o mesmo em uma pasta nova. Adicione `--agents-md` se você também quiser um `AGENTS.md` para agentes de código de IA.

## Um exemplo real: este livro

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` executa o gerador em `site/`, que é uma pasta com `main.v` como qualquer outro projeto executável.

## Aprofundando

- `v run <dir>` executa o `main.v` de um diretório - `v run .` para o atual.
- Só arquivos no mesmo diretório compartilham um módulo; imports cruzam diretórios.
- Código específico de plataforma fica em arquivos `*_windows.v`, `*_linux.v` - V escolhe os certos automaticamente.
- Scripts com a extensão `.vsh` são ferramentas executáveis, não módulos de projeto - é assim que `tools/code_check.vsh` funciona.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `module foo` em um diretório chamado `bar` | O import não resolve para nada | Renomeie o diretório ou o módulo |
| Duas funções `main` em um módulo | Erro de compilação | Um ponto de entrada por programa |
| Executar `v run` dentro de um subdiretório | Ele compila só aquela pasta e falha se ela não tiver ponto de entrada | Execute da raiz do projeto |

## Exercícios

1. Crie um projeto com `v init`, adicione um módulo `greet/` e importe-o de `main.v`.
2. Execute `v run .` da raiz, depois de dentro de `greet/`, e compare.
3. Onde `v test .` procura testes?

## Próximo

[v.mod](ch02-02-vmod.md)
