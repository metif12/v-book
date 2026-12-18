# Appendice I: Una storia di V

Un linguaggio è più facile da fidarsi quando sai da dove viene. Questa appendice
segue V da progetto collaterale nel 2019 fino alla serie 0.5, e spiega le
decisioni che hanno plasmato il linguaggio che hai imparato - e le ragioni
dietro di esse.

## Prima di V: Volt

V è nato da [Volt](https://volt-app.com/), un client desktop per servizi di
messaggistica che Alexander Medvednikov stava costruendo. Scriverlo nei linguaggi
disponibili all'epoca significava combattere con i loro sistemi di build, runtime e
cerimonia, così ha iniziato a progettare un linguaggio adatto al compito: piccolo,
veloce da compilare, sicuro per impostazione predefinita e capace di parlare con C.
V era originariamente pensato per uso personale; dopo che il progetto è stato
menzionato pubblicamente e l'interesse è cresciuto, è stato aperto (vedi
l'[articolo di Wikipedia](https://en.wikipedia.org/wiki/V_(programming_language))).

Le ispirazioni dichiarate del linguaggio sono Go per primo, poi Oberon, Swift,
Rust, Kotlin e Python. Se conosci Go, molto di V ti sembrerà familiare - il
[confronto](https://vlang.io/compare) sul sito riguarda i punti in cui V si
differenzia deliberatamente.

## Il lancio pubblico

Il repository `vlang/v` è stato creato l'**8 February 2019**. La prima release
pubblica, **v0.0.12**, è arrivata il **20 June 2019**, sotto licenza MIT, con un
compilatore che sapeva già compilare se stesso.

I primi mesi hanno fissato lo schema che vale ancora: un linguaggio piccolo, un
compilatore self-hosted e una cadenza di release rapida. Il changelog registra
che entro la **0.1.7** (27 June 2019) tutto il codice C nel compilatore e in
`vlib` era stato sostituito con V, il formatter ufficiale `vfmt` veniva
abilitato, e la CI verificava che V riuscisse a compilare se stesso e a passare i
suoi test. La **0.1.9** ha portato il supporto Windows tramite MinGW-w64.

## Una cronologia

| Data | Traguardo |
|---|---|
| 2019-02-08 | repository `vlang/v` creato |
| 2019-06-20 | prima release pubblica (v0.0.12) |
| 2019-06/07 | 0.1.x - self-hosting, `vfmt`, CI, Windows via MinGW |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - generics, opzioni GC, mappe con chiavi non stringa, iOS/Android |
| 2023-07-01 | 0.4 - coroutine, Option come tipo di prima classe, struct anonime |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - una release maggiore |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - il compilatore V3 è il predefinito |

Le date provengono dalle release su GitHub; le note sulle funzionalità dal
`CHANGELOG.md` del repository di V, che registra ogni release a partire dalla 0.1.7.

## Decisioni e motivazioni

### Compilare in C

Il backend principale di V emette C leggibile e lascia al compilatore C di sistema
l'ottimizzazione. Quella singola decisione porta con sé la portabilità verso ogni
piattaforma supportata da una toolchain C, il riuso di decenni di lavoro sui
compilatori, l'interop con C senza un bridge e un debugging facile - puoi leggere
il codice generato. Backend nativi (`-b native`, amd64 e arm64) e un percorso
JavaScript/WASM sono cresciuti accanto, non al posto suo.

### Niente null, niente eccezioni

V non ha null al di fuori di `unsafe`, e non ha eccezioni. Un valore mancante è
`?T` (Option) e un fallimento è `!T` (Result), e il compilatore richiede che
entrambi siano gestiti. La ragione è il ragionamento locale: la firma di una
funzione dice cosa può fallire, e nulla fa unwinding dello stack alle tue spalle.
Il Capitolo 9 insegna il modello.

### Immutabile per impostazione predefinita

Variabili, struct e argomenti di funzione sono immutabili a meno che non siano
marcati `mut`. Il costo è una parola chiave; il beneficio è che la maggior parte
del programma non può cambiare sotto di te, ed è ciò che rende più facili da
mantenere le grandi codebase e meno spaventosa la concorrenza.

### La gestione della memoria come spettro

Invece di scegliere un solo modello di memoria, V ti lascia muovere lungo uno
spettro: il GC tracing predefinito per comodità, `-autofree` per lasciare che il
compilatore inserisca le free (ancora sperimentale), `-gc none` per il controllo
manuale, `-prealloc` per le arene, e l'opzionale controllo `-ownership` per un
move checking in stile Rust. La ragione è che uno strumento CLI, un server web e
un kernel hanno esigenze diverse. Il Capitolo 18 copre ogni modalità.

### Un linguaggio piccolo con un solo stile

`vfmt` è il formatter ufficiale e c'è esattamente uno stile. Un linguaggio piccolo
più un solo formato significa che il codice di estranei sembra familiare -
l'obiettivo di manutenibilità della homepage espresso come strumento.

### Il compilatore V3

La decisione recente più grande è stata riscrivere il front end e il checker del
compilatore come **V3**. La motivazione era velocità e memoria: gli annunci del
progetto nel 2026 riportavano un AST piatto che usava circa 15 volte meno RAM,
poi un compilatore che riusciva a costruire se stesso, veb, le librerie grafiche e
una quota crescente della suite di test. V3 è diventato predefinito su Linux e
macOS in August 2026 e su ogni sistema operativo in September 2026. V 0.5.3 lo ha
rilasciato come unico compilatore e ha rimosso il fallback di compatibilità della
0.5.2 e il flag `-new-compiler`.

### Gli strumenti come parte del linguaggio

V distribuisce il suo formatter, test runner, generatore di documentazione,
profiler, package manager e language server (VLS, scritto in V). La serie 0.5 ha
aggiunto strumenti per gli agenti di programmazione: il compilatore parla il
Model Context Protocol (`v mcp`), e distribuisce agent skills (`v skills`). Il
Capitolo 19 copre entrambi.

## Le persone

V è creato e guidato da **Alexander Medvednikov** (`medvednikov` su GitHub). Non
è un progetto di una sola persona: GitHub contava **397 contributori** nel
repository principale alla fine del 2026, da molti paesi. Per numero di commit i
più attivi sono stati `spytheman`, `yuyi98`, `felipensp`, `joe-conigliaro`,
`metif12`, `ttytm`, `larpon`, `Delta456` e `kbkpbot` - maintainer del
compilatore, della libreria standard e del tooling.

Attorno al repository c'è una comunità che scrive documentazione, traduce il sito
e questo libro, segnala bug e risponde alle domande. La mascotte ufficiale è
**Veasel** - una donnola a forma di V (il nome è V + weasel).

## La comunità

Sviluppo, domande e discussioni di design avvengono apertamente: issue e pull
request su GitHub, GitHub Discussions, e il server Discord (`discord.gg/vlang`)
con canali per il compilatore, la sintassi, le idee, il framework web e ogni
backend. Talk e articoli hanno presentato V a conferenze e nelle pubblicazioni
dal 2019; il progetto appare nell'indice TIOBE dal 2025.

## Fonti

- [V (linguaggio di programmazione)](https://en.wikipedia.org/wiki/V_(programming_language))
  su Wikipedia (testo sotto CC BY-SA 4.0; usato qui per i fatti, non citato)
- Il repository [`vlang/v`](https://github.com/vlang/v): data di creazione,
  release, contributori e cronologia dei commit
- `CHANGELOG.md`, `ROADMAP.md` e `doc/docs.md` del repository di V
- Il server Discord del linguaggio V (`discord.gg/vlang`), `#announcements`
  (letto a December 2026; riassunto qui senza nomi utente)
- [vlang.io](https://vlang.io) e [docs.vlang.io](https://docs.vlang.io)

Il compilatore è l'autorità finale su ciò che V è; questa appendice è la storia
di come ci è arrivato.
