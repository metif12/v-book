# Apêndice I: Uma História de V

Uma linguagem é mais fácil de confiar quando você sabe de onde ela veio. Este apêndice acompanha V de um projeto paralelo em 2019 até a série 0.5, e explica as decisões que moldaram a linguagem que você vem aprendendo - e as razões por trás delas.

## Antes de V: Volt

V nasceu do [Volt](https://volt-app.com/), um cliente desktop para serviços de mensagens que Alexander Medvednikov estava construindo. Escrevê-lo nas linguagens disponíveis na época significava brigar com seus sistemas de build, runtimes e cerimônia, então ele começou a projetar uma linguagem que servisse ao trabalho: pequena, rápida de compilar, segura por padrão e capaz de conversar com C. V era originalmente destinada a uso pessoal; depois que o projeto foi mencionado publicamente e o interesse cresceu, ela foi aberta (veja o [artigo da Wikipedia](https://en.wikipedia.org/wiki/V_(programming_language))).

As inspirações declaradas da linguagem são Go em primeiro lugar, depois Oberon, Swift, Rust, Kotlin e Python. Se você conhece Go, muito de V vai parecer familiar - a [comparação](https://vlang.io/compare) no site é sobre onde V deliberadamente se diferencia.

## O lançamento público

O repositório `vlang/v` foi criado em **8 February 2019**. A primeira versão pública, **v0.0.12**, veio em **20 June 2019**, sob a licença MIT, com um compilador que já conseguia compilar a si mesmo.

Os primeiros meses estabeleceram o padrão que continua até hoje: uma linguagem pequena, um compilador self-hosted e um ritmo rápido de lançamentos. O changelog registra que, na **0.1.7** (27 June 2019), todo o código C do compilador e da `vlib` havia sido substituído por V, o formatador oficial `vfmt` estava sendo habilitado, e a CI verificava que V conseguia compilar a si mesmo e passar em seus testes. A **0.1.9** trouxe suporte a Windows via MinGW-w64.

## Uma linha do tempo

| Data | Marco |
|---|---|
| 2019-02-08 | repositório `vlang/v` criado |
| 2019-06-20 | primeiro lançamento público (v0.0.12) |
| 2019-06/07 | 0.1.x - self-hosting, `vfmt`, CI, Windows via MinGW |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - generics, opções de GC, maps com chaves não-string, iOS/Android |
| 2023-07-01 | 0.4 - corrotinas, Option como tipo de primeira classe, structs anônimas |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - um lançamento importante |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - o compilador V3 é o padrão |

As datas vêm dos lançamentos do GitHub; as notas de recursos, do `CHANGELOG.md` do repositório de V, que registra cada lançamento desde a 0.1.7.

## Decisões e porquê

### Compilar para C

O backend principal de V emite C legível e deixa o compilador C do sistema fazer a otimização. Essa única decisão traz portabilidade para toda plataforma que uma toolchain C suporta, reaproveitamento de décadas de trabalho em compiladores, interop com C sem ponte, e depuração fácil - você consegue ler o código gerado. Backends nativos (`-b native`, amd64 e arm64) e um caminho JavaScript/WASM cresceram ao lado disso, não em vez disso.

### Sem null, sem exceções

V não tem null fora de `unsafe`, e não tem exceções. Um valor ausente é `?T` (Option) e uma falha é `!T` (Result), e o compilador exige que ambos sejam tratados. A razão é o raciocínio local: a assinatura de uma função diz o que pode falhar, e nada desenrola a stack pelas suas costas. O Capítulo 9 ensina o modelo.

### Imutável por padrão

Variáveis, structs e argumentos de função são imutáveis a menos que marcados com `mut`. O custo é uma palavra-chave; o benefício é que a maior parte do programa não pode mudar sob você, o que torna grandes bases de código mais fáceis de manter e a concorrência menos assustadora.

### Gerenciamento de memória como um espectro

Em vez de escolher um único modelo de memória, V permite que você se mova ao longo de um espectro: o GC de rastreamento padrão pela conveniência, `-autofree` para deixar o compilador inserir frees (ainda experimental), `-gc none` para controle manual, `-prealloc` para arenas, e a verificação opcional `-ownership` para checagem de move no estilo Rust. A razão é que uma ferramenta CLI, um servidor web e um kernel têm necessidades diferentes. O Capítulo 18 cobre cada modo.

### Uma linguagem pequena com um único estilo

`vfmt` é o formatador oficial e existe exatamente um estilo. Uma linguagem pequena mais um formato significa que código de estranhos parece familiar - a meta de manutenibilidade da página inicial expressa como ferramenta.

### O compilador V3

A maior decisão recente foi reescrever o front end e o checker do compilador como **V3**. A motivação foi velocidade e memória: os anúncios do projeto em 2026 relataram uma AST plana usando cerca de 15 vezes menos RAM, depois um compilador que conseguia construir a si mesmo, o veb, as bibliotecas gráficas e uma parcela crescente da suíte de testes. O V3 se tornou o padrão no Linux e no macOS em August 2026 e em todos os sistemas operacionais em September 2026. A V 0.5.3 o entregou como o único compilador e removeu o fallback de compatibilidade da 0.5.2 e a flag `-new-compiler`.

### Ferramentas como parte da linguagem

V distribui seu formatador, executor de testes, gerador de documentação, profiler, gerenciador de pacotes e servidor de linguagem (VLS, escrito em V). A série 0.5 adicionou ferramental para agentes de código: o compilador fala o Model Context Protocol (`v mcp`), e distribui skills de agente (`v skills`). O Capítulo 19 cobre ambos.

## As pessoas

V é criada e liderada por **Alexander Medvednikov** (`medvednikov` no GitHub). Não é um projeto de uma pessoa só: o GitHub contou **397 contribuidores** no repositório principal no fim de 2026, de muitos países. Por contagem de commits, os mais ativos têm sido `spytheman`, `yuyi98`, `felipensp`, `joe-conigliaro`, `metif12`, `ttytm`, `larpon`, `Delta456` e `kbkpbot` - mantenedores do compilador, da biblioteca padrão e das ferramentas.

Ao redor do repositório há uma comunidade que escreve documentação, traduz o site e este livro, reporta bugs e responde perguntas. O mascote oficial é **Veasel** - uma doninha em forma de V (o nome é V + weasel).

## A comunidade

Desenvolvimento, perguntas e discussões de design acontecem em aberto: issues e pull requests no GitHub, GitHub Discussions, e o servidor Discord (`discord.gg/vlang`) com canais para o compilador, sintaxe, ideias, o framework web e cada backend. Palestras e artigos apresentaram V em conferências e na mídia impressa desde 2019; o projeto aparece no índice TIOBE desde 2025.

## Fontes

- [V (linguagem de programação)](https://en.wikipedia.org/wiki/V_(programming_language)) na Wikipedia (texto sob CC BY-SA 4.0; usado aqui para fatos, não citado)
- O repositório [`vlang/v`](https://github.com/vlang/v): data de criação, lançamentos, contribuidores e histórico de commits
- Os arquivos `CHANGELOG.md`, `ROADMAP.md` e `doc/docs.md` do repositório de V
- O servidor Discord da Linguagem V (`discord.gg/vlang`), `#announcements` (lido em December 2026; resumido aqui sem nomes de usuário)
- [vlang.io](https://vlang.io) e [docs.vlang.io](https://docs.vlang.io)

O compilador é a autoridade final sobre o que V é; este apêndice é a história de como ela chegou lá.
