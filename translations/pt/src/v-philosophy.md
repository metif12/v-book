# A Filosofia e os Objetivos de V

V se descreve em uma frase: *simples, rápida, segura, compilada - para
desenvolver software de fácil manutenção*. Essa frase é um briefing de design, e a maioria das
regras da linguagem decorre dela. Conhecer o briefing torna V mais fácil de aprender:
quando uma regra parece incomum, geralmente há um motivo que você consegue nomear.

## Simples

V quer ser uma linguagem pequena que você aprende em um fim de semana e mantém na cabeça.
Na maioria dos casos há só uma forma de fazer algo, então código escrito por
estranhos parece familiar:

- Sem herança, sem exceções, sem null (fora de `unsafe`), sem valores
  indefinidos.
- Um estilo oficial, imposto por `v fmt` - não há nada para discutir.
- Um conjunto pequeno de palavras-chave e operadores (veja o [Apêndice A](appendix-a-keywords.md)
  e o [Apêndice B](appendix-b-operators.md)).
- Generics, tipos soma e código de tempo de compilação existem, mas são escritos
  de forma simples.

O objetivo não é minimalismo por si só. Uma linguagem menor é mais fácil de
ler, mais fácil de ensinar, e mais fácil de manter estável.

## Rápida

Rápida significa duas coisas em V:

- **Compilação rápida.** O compilador é escrito em V e feito para compilar a si mesmo
  e projetos comuns rapidamente. É por isso que o ciclo editar-executar parece
  instantâneo e que `v run` é usado em todo este livro.
- **Programas rápidos.** V compila para C legível por padrão, então a toolchain C
  faz a otimização pesada, e um programa V tem o mesmo desempenho que
  C equivalente. Não há runtime para instalar: um servidor web é um pequeno
  binário.

## Segura

Segurança em V é principalmente sobre padrões:

- Variáveis e structs são imutáveis a menos que você as marque como `mut`.
- Argumentos de função são imutáveis a menos que o chamador escreva `mut`.
- Arrays e strings têm verificação de limites.
- Não existe null. Um valor que pode faltar é `?T`, e um que pode falhar
  é `!T` - e o compilador obriga você a tratar ambos.
- Tipos soma mais `match` tornam "uma destas formas" explícito.

Essas escolhas custam um pouco de digitação e economizam uma classe de bugs. O Capítulo 9 cobre
o modelo de erros; o Capítulo 4 cobre memória e posse.

## De fácil manutenção

Manutenibilidade é o objetivo que os outros três servem: código fácil de mudar
anos depois. V o persegue com um formato padrão, uma linguagem compacta, testes
embutidos (arquivos `_test.v` com `assert`), documentação gerada a partir de
comentários de documentação, e uma biblioteca padrão que cobre o trabalho cotidiano. Um projeto é um
`v.mod` e uma árvore de arquivos `.v` - nenhum sistema de build a reconstruir.

## Os trade-offs

Uma filosofia também é o que uma linguagem se recusa a fazer. As escolhas de V são pragmáticas
em vez de puristas:

- **Gerenciamento de memória é uma escolha.** O padrão é um GC de rastreamento, mas
  `-autofree`, `-gc none`, `-prealloc` e a checagem opcional `-ownership` permitem
  que você se mova pelo espectro da conveniência ao controle (Capítulo 18).
- **C é um recurso.** V compila para C e conversa com C sem cerimônia, então
  reutiliza décadas de toolchains e bibliotecas em vez de escondê-las.
- **Pragmatismo em vez de pureza.** Recursos entram quando estão prontos, e o
  projeto diz isso em vez de fingir o contrário. V é pré-1.0: a linguagem
  ainda muda, e o compilador é sempre a autoridade final.
- **Compatibilidade com propósito.** A série V 0.5 manteve programas antigos funcionando
  onde pôde enquanto o compilador V3 se tornava o padrão, e removeu grafias antigas
  só quando uma substituição estava estabelecida.

## Os objetivos

Os objetivos declarados do projeto, em resumo:

- Uma linguagem para **software de fácil manutenção** que também é prazerosa de escrever.
- **Compilação rápida** e **programas rápidos** sem um runtime pesado.
- **Segurança por padrão**, com uma válvula de escape (`unsafe`) quando a máquina
  exige.
- **Interop com C** e **compilação cruzada** como recursos de primeira classe, para que uma
  base de código possa ser entregue em todo lugar.
- **Ferramentas incluídas**: formatador, executor de testes, documentação, profiler,
  gerenciador de pacotes, e agora as ferramentas de agente do
  [Capítulo 19](ch19-tooling.md).

O projeto acompanha o que falta antes da 1.0 em seu
[roadmap](https://github.com/vlang/v/blob/master/ROADMAP.md), e as notas de release
estão em [vlang.io](https://vlang.io).

## Como isso aparece no livro

Você vai encontrar a filosofia como regras concretas. Quando um capítulo explica *por que*
V faz algo de certa forma - por que erros são valores, por que `mut` é explícito,
por que o modelo de memória tem vários modos - geralmente é um destes quatro
pilares aparecendo.

Se você quer a redação oficial em vez deste resumo, leia a
documentação de V em [docs.vlang.io](https://docs.vlang.io) e a
página inicial da linguagem em [vlang.io](https://vlang.io).
