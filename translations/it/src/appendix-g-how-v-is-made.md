# Appendice G: Come è Fatto V

V è scritto in V. Il compilatore che esegui è un programma V che compila se stesso - una proprietà chiamata *self-hosting* - e l'intera toolchain è distribuita come sorgente che puoi leggere.

## La pipeline

Un compilatore trasforma testo in un altro programma. V lo fa per stadi, ognuno una directory sotto `vlib/v/`:

| Stadio | Directory | Compito |
|---|---|---|
| Scan | `scanner/`, `token/` | Spezza il testo sorgente in token |
| Parse | `parser/` | Costruisce l'albero sintattico |
| Check | `checker/` | Controlla i tipi e riporta gli errori |
| Transform | `transform/`, `markused/` | Riscrive e pota l'albero |
| Generate | `gen/` | Emette il linguaggio target |

Il compilatore che esegue questa pipeline è **V3**, predefinito dalla
V 0.5.3. Il vecchio compilatore di compatibilità e il suo flag `-new-compiler` sono stati
rimossi in quella release.

L'output va a uno dei backend in `gen/`:

- `gen/c/` - il backend C principale: il sorgente V diventa C, poi un compilatore C costruisce il binario.
- `gen/js/` - output JavaScript per `-b js`.
- `gen/amd64/`, `gen/arm64/` - backend nativi in codice macchina.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - un generatore V-to-V.

Per impostazione predefinita V compila attraverso C usando il TCC incluso per build rapide; `-cc gcc` o `-cc clang` cambiano il compilatore C, e `-b js` o `-b native` cambiano il backend.

Puoi vedere il C generato da te:

```bash
v -o program.c program.v    # write the C instead of a binary
```

Lo stesso comando puntato al sorgente del compilatore produce il C del compilatore - ed è così che è stato creato il file di bootstrap qui sotto.

## Bootstrap e v self

`vc/v.c` è una versione C generata del compilatore, committata nel repository. Esiste perché V possa essere compilato da un semplice compilatore C prima che esista qualsiasi compilatore V:

1. Un compilatore C costruisce `vc/v.c` in un `v` funzionante.
2. Quel `v` compila i veri sorgenti V.
3. `./v self` ricostruisce il compilatore dal suo stesso sorgente.

## Gli strumenti da riga di comando

| Directory | Cos'è |
|---|---|
| `cmd/v/` | Il front end `v`: parsing degli argomenti e dispatch |
| `cmd/tools/` | Gli strumenti dietro i sottocomandi: `vpm`, `vcreate` (`v new`/`v init`), `vdoc`, e altri |
| `vlib/v/driver/` | Il driver del compilatore: esegue la pipeline e i backend |

Gli strumenti sono normali programmi V: `v install` esegue lo strumento `vpm`, esattamente come gli script `tools/` di questo libro.

## La suite di test è la specifica

V non ha ancora una specifica formale del linguaggio. Il riferimento è `doc/docs.md` più i test del compilatore:

- `vlib/v/tests/` - comportamento del linguaggio, un piccolo programma per funzionalità.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - diagnostiche attese.
- `vlib/v/slow_tests/` - casi più grandi e lenti.

Quando documentazione e implementazione non concordano, il compilatore e i suoi test sono la fonte di verità - ecco perché ogni affermazione in questo libro è stata verificata con il compilatore.

## Leggere il sorgente

Il compilatore è abbastanza piccolo da sfogliare:

1. Parti da `cmd/v/v.v` - il punto di ingresso.
2. Segui un comando, per esempio `v run file.v`, dentro `vlib/v/driver/`.
3. Leggi `scanner` → `parser` → `checker` → `gen/c` in quell'ordine.

Ogni modulo sotto `vlib/` segue le stesse regole che insegna questo libro: una directory è un modulo, e `module <name>` corrisponde ad essa.

## Avanti

[Appendice H: Esercizi](appendix-h-exercises.md)
