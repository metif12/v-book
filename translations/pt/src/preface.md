# Prefácio

Este livro ensina a linguagem de programação V construindo programas, uma pequena
ideia de cada vez. Ele é escrito para pessoas que aprendem fazendo: todo conceito
chega com código que você pode rodar.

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

## Como este livro está organizado

O livro tem quatro partes:

- **Parte I: Primeiros Passos** - instale V, escreva seu primeiro programa, e aprenda
  a forma de um projeto V.
- **Parte II: Conceitos Comuns de Programação** - variáveis, tipos, funções,
  fluxo de controle, memória, structs, enums, módulos, coleções e tratamento de erros.
- **Parte III: V Intermediário** - generics, testes, concorrência, desenvolvimento
  web, interop com C, ferramentas e projetos completos.
- **Apêndices** - referências de palavras-chave, operadores e sintaxe, o mapa da
  biblioteca padrão, exercícios, uma história de V e traduções.

Os capítulos se apoiam uns nos outros, mas cada página se sustenta sozinha quando você precisa consultar
algo. O [Roadmap de V](roadmap.md) transforma o livro em um caminho: ele nomeia
a ordem de leitura e os projetos a construir pelo caminho.

## Como ler uma página

Algumas convenções se repetem em todo capítulo:

- **Tabelas** resumem as regras que uma página acabou de explicar.
- Seções **Aprofundando** cobrem detalhes que você pode pular na primeira leitura.
- **Erros comuns** lista os erros que realmente acontecem, e a correção.
- **Exercícios** no fim de uma página são prática opcional.
- **Próximo** liga para a página que segue.

## Exemplos de código

- Blocos `v` são programas V completos que você pode rodar.
- Blocos `v ignore` são pseudocódigo ou exemplos incompletos - não feitos para rodar.
- Blocos `v no_run` são completos, mas bloqueariam ou precisariam de entrada, então
  são mostrados sem serem executados.
- Blocos `output` mostram exatamente o que o bloco acima imprime.

Comandos de shell aparecem em blocos `bash`; eles são para o seu terminal. Para rodar um
exemplo você mesmo, coloque-o em um arquivo e rode:

```bash
v run main.v
```

Este livro foi escrito para **V 0.5.x** (0.5.3 durante esta revisão), e recursos
adicionados na série 0.5 são marcados como tal. V ainda é pré-1.0, então pequenos
detalhes podem mudar - quando algo parecer diferente na sua máquina, o compilador é a
fonte da verdade.

## Usando o site

O livro também é um site. A barra lateral esquerda é o sumário, `Ctrl`/`Cmd`+`K` (ou
`/`) abre a busca, e o tema segue o seu sistema até você escolher claro, sépia,
esmaecido ou escuro. O menu de idiomas mantém você na mesma página quando existe uma
tradução, e o site funciona offline depois que você o abriu.

## Traduções

Este livro está disponível em 16 idiomas além do inglês. Veja
o [Apêndice F](appendix-f-translations.md) para a lista e o estado de cada um.

## Contribuindo

Correções, novos exercícios e ajuda com traduções são bem-vindos. Veja
o [Apêndice J](appendix-j-how-this-book-is-made.md) para saber como o livro é
construído e onde fica o código-fonte.
