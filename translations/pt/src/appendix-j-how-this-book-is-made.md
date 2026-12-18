# Apêndice J: Como Este Livro É Feito

Este apêndice é para leitores que querem saber o que está por trás do livro - como
as páginas que você está lendo são construídas, testadas e traduzidas. Você não
precisa dele para aprender V.

## O código-fonte

O livro é Markdown, mantido em um único repositório,
[`metif12/v-book`](https://github.com/metif12/v-book):

| Diretório | O que há lá |
|---|---|
| `src/` | O livro em inglês: um arquivo Markdown por página, mais o `SUMMARY.md` |
| `listings/` | Exemplos V mais longos, organizados por capítulo |
| `translations/<code>/src/` | Uma árvore espelhada por idioma |
| `site/` | O gerador do site, escrito em V |
| `static/` | CSS, JavaScript, fontes, ícones e o shell offline |
| `tools/` | O testador de código e o validador de estrutura |

O `SUMMARY.md` é o sumário *e* a entrada do build: uma página que não está
listada nele não é publicada. Cada tradução tem seu próprio `SUMMARY.md`, então
um idioma pode ficar atrás do inglês página por página.

## O construtor do site

O site é gerado pelo próprio V - `site/` é um programa V que usa o framework web
`veb`, sem mdBook, Rust ou Node na toolchain. Ele renderiza Markdown para HTML,
constrói a barra lateral esquerda e o índice de busca no navegador, escreve o
sitemap, a página 404 e o manifest do web app, e copia `static/` para a saída.
O inglês é publicado na raiz e cada tradução sob seu próprio diretório de idioma.

O gerador precisa de **V 0.5.3+**, porque usa a API atual
`$tmpl('file.html', data)` e a compressão estática do veb. Construa o livro
inteiro com:

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

O site é implantado no GitHub Pages em
[metif12.github.io/v-book](https://metif12.github.io/v-book/) pelo workflow em
`.github/workflows/`.

## Código que é testado

Todo bloco de código `v` no livro é um programa, e a CI o trata como tal:

- `tools/code_check.vsh` extrai cada bloco, escreve-o em seu próprio `main.v`
  temporário, e o executa com `v run`. Um bloco que falha quebra o build.
- Blocos `v no_run` são compilados com `v -check` mas não executados.
- Blocos `v ignore` são ignorados.
- Quando um fence `output` segue um bloco, o texto impresso deve corresponder a
  ele exatamente. `tools/show_outputs.v` escreve esses fences, mantendo a saída
  apenas quando um bloco imprime a mesma coisa duas vezes, para que tempo, ordem
  de map e endereços nunca acabem no livro.
- `tools/validate.vsh` verifica a estrutura: todo link do SUMMARY existe, toda
  página é alcançável, e toda tradução tem as mesmas páginas que o inglês.

O workflow do GitHub Actions roda o testador de código, verifica o construtor do
site com `v -check site`, constrói o site e roda o validador.

## Traduções

O código-fonte em inglês é canônico; `translations/<code>/src/` o espelha para cada
idioma, e a prosa é traduzida enquanto todo bloco de código permanece exatamente
como em inglês - o testador roda os mesmos programas em cada idioma. As árvores
`ar`, `fa` e `ur` são da direita para a esquerda, o que o shell do site trata com
`dir` e as regras RTL em `book.css`.

Veja [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md)
para saber como contribuir com uma tradução.

## Contribuindo

Issues, correções e pull requests são bem-vindos em
[`metif12/v-book`](https://github.com/metif12/v-book). Se você encontrar um erro
em um exemplo, o compilador é a autoridade final - rode o exemplo e compare.
