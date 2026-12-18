# Prefácio

Este livro ensina a linguagem de programação V construindo programas, uma pequena
ideia de cada vez. Ele é escrito para pessoas que aprendem fazendo: todo conceito
chega com código que você pode rodar, e o código neste livro é testado pelo próprio
compilador V.

## Para quem é este livro

Dois tipos de leitores:

- **Novo em V** - leia os capítulos em ordem, rode os exemplos conforme os encontra,
  e pare antes das seções marcadas *Aprofundando* na primeira passada.
- **Programador experiente** - cada página também funciona como referência. Pule para
  as tabelas, as seções *Aprofundando* e os apêndices, e volte para
  os capítulos que são novos para você.

Nenhum conhecimento de V é pressuposto. Experiência com qualquer outra linguagem - especialmente Go,
C, Rust ou Python - torna os primeiros capítulos rápidos, mas as regras da linguagem são
explicadas desde o começo.

## Como ler este livro

O livro tem quatro partes:

- **Parte I: Primeiros Passos** - instale V, escreva seu primeiro programa, e aprenda
  a forma de um projeto V.
- **Parte II: Conceitos Comuns de Programação** - variáveis, tipos, funções,
  fluxo de controle, memória, structs, enums, módulos, coleções e tratamento de erros.
- **Parte III: V Intermediário** - generics, testes, concorrência, desenvolvimento
  web, interop com C, ferramentas e projetos completos.
- **Apêndices** - referências de palavras-chave, operadores e sintaxe, o mapa da
  biblioteca padrão, exercícios e traduções.

Os capítulos se apoiam uns nos outros, mas cada página se sustenta sozinha quando você precisa consultar
algo. O [Roadmap de V](roadmap.md) transforma o livro em um caminho: ele nomeia
a ordem de leitura e os projetos a construir pelo caminho.

Algumas convenções se repetem em todo capítulo:

- **Tabelas** resumem as regras que uma página acabou de explicar.
- Seções **Aprofundando** cobrem detalhes que você pode pular na primeira leitura.
- **Erros comuns** lista os erros que realmente acontecem, e a correção.
- **Exercícios** no fim de uma página são prática opcional.
- **Próximo** liga para a página que segue.

## Exemplos de código

Todo bloco de código V neste livro é compilado e executado automaticamente em CI:

- Blocos `v` são compilados e executados.
- Blocos `v ignore` não são compilados (pseudocódigo ou exemplos incompletos).
- Blocos `v no_run` são compilados mas não executados (exemplos que bloqueariam ou
  precisariam de entrada).
- Blocos `output` mostram exatamente o que o bloco acima imprime - e a CI falha se
  o programa e a saída mostrada algum dia divergirem.

Comandos de shell aparecem em blocos `bash`; eles são para o seu terminal, não para o
testador. Para rodar um exemplo você mesmo, coloque-o em um arquivo e rode:

```bash
v run main.v
```

## O site

O livro também é um site, gerado deste mesmo Markdown por um programa
escrito em V. A barra lateral esquerda é o sumário, `Ctrl`/`Cmd`+`K` (ou
`/`) abre a busca, e o tema segue o seu sistema até você escolher claro ou
escuro. O menu de idiomas mantém você na mesma página quando existe uma tradução,
e o site funciona offline depois que você o abriu.

## Versões e precisão

Este livro foi escrito para **V 0.5.x** (0.5.3 durante esta revisão).
Recursos adicionados na série 0.5 são marcados como tal. V ainda é pré-1.0, então
pequenos detalhes podem mudar: cada afirmação aqui foi verificada contra o compilador,
e quando algo parecer diferente na sua máquina, o compilador é a fonte
da verdade.

## Traduções

Este livro está disponível em 16 idiomas além do inglês. Veja
o [Apêndice F](appendix-f-translations.md) para a lista e o estado de cada um.

## Contribuindo

Este livro é um projeto comunitário. O código-fonte, o issue tracker e o
guia de tradução ficam no
[repositório no GitHub](https://github.com/metif12/v-book). Correções,
novos exercícios e ajuda com traduções são todos bem-vindos.
