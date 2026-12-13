# Coleta de Lixo

Toda alocação na heap precisa de alguém para liberá-la. A resposta padrão de V é um coletor
de lixo: ele encontra memória para a qual nada mais aponta e a recupera. A maioria dos
programas mantém esse padrão e nunca pensa nisso.

## O coletor padrão

V usa o coletor de lixo conservativo Boehm-Demers-Weiser a menos que você peça
outro modo. "Conservativo" significa que ele trata qualquer coisa que pareça um
ponteiro como tal: ele pode manter um objeto vivo um pouco mais do que o necessário, mas
nunca libera um que ainda é alcançável.

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Você nunca chama `free()` para isso. O trade-off é um pouco de CPU para rastrear,
e memória que pode ser devolvida mais tarde do que você gostaria.

## Escolhendo um modo

| Modo | Flag | Quem libera | Melhor para |
|---|---|---|---|
| GC Boehm (padrão) | `-gc boehm` ou nada | O coletor | Programas comuns, servidores, qualquer coisa de longa duração |
| Sem coletor | `-gc none` | Você, ou o SO na saída | Ferramentas de vida curta, compiladores, jobs em lote |
| Arena | `-prealloc` | Tudo de uma vez, na saída | Trabalho em lote único e single-threaded |
| Autofree | `-autofree` | O compilador insere liberações | Programas que não podem rodar um coletor |

## -gc none

```bash
v -gc none main.v
```

Nada é coletado. A memória fica até você liberá-la ou o processo terminar. Para
uma ferramenta que roda uma vez e sai - um compilador, um conversor, um script - isso é
muitas vezes um grande ganho: sem rastreamento, sem pausas, e o sistema operacional recupera
tudo na saída.

O que você abre mão: um ciclo de referência vaza, e um programa de longa duração cresce
sem limite a menos que libere manualmente com `unsafe { ptr.free() }` (veja
[Gerenciamento de Memória](ch18-memory-management.md)).

## -prealloc

```bash
v -prealloc main.v
```

As alocações vêm de grandes arenas, e tudo é liberado quando o processo
termina. Serve para programas de vida curta, single-threaded e estilo lote - não
servidores.

## -autofree

O compilador insere liberações onde um valor deixa de ser usado. É mais rígido que
o coletor: compartilhar um valor de uma forma que o compilador não consegue seguir é rejeitado
em vez de vazar. [Autofree](ch04-03-autofree.md) cobre isso.

## Novo em 0.5.x

V 0.5.2 adicionou dois recursos de memória que vale conhecer:

- **VGC** - um coletor mark-and-sweep tricolor concorrente escrito em V
  (traduzido de Go), ao lado dos modos clássicos acima.
- **`-ownership`** - um verificador opcional de tempo de compilação que rejeita usar um
  valor depois que ele foi movido:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Builds de corrida

`-race` precisa do coletor padrão: `-gc none` e `-prealloc` escondem
alocações do ThreadSanitizer. Um programa que você quer testar para corridas é um programa
que você roda sob o GC.

## Aprofundando

- Boehm para o mundo enquanto rastreia. Um laço quente sensível a latência deve
  alocar pouco, ou as pausas aparecerão na cauda.
- A memória não é devolvida ao sistema operacional prontamente, então o RSS de um processo
  pode continuar alto depois de um pico. Isso é normal para coletores.
- `v -stats run main.v` relata alocações - meça antes de mudar de modo.

## Referência

| Flag | Efeito |
|---|---|
| (padrão) / `-gc boehm` | Coletor de rastreamento Boehm |
| `-gc none` | Sem coletor; limpeza manual ou pelo SO |
| `-prealloc` | Alocação em arena, liberada na saída |
| `-autofree` | Liberações inseridas pelo compilador |
| `-ownership` | Verificação de movimentação em tempo de compilação (não é um coletor) |
| `-race` | Detector de corridas; exige o coletor padrão |

## Exercícios

1. Compile o mesmo programa com o GC padrão e com `-gc none`, e compare a saída de `v -stats run`.
2. Explique por que um servidor não deve ser compilado com `-prealloc`.
3. Por que `-race` se recusa a funcionar com `-gc none`?

## Próximo

[Autofree](ch04-03-autofree.md)
