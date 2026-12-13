# La Roadmap di V

Un percorso attraverso questo libro, dal primo `println` a un programma che metteresti davanti a qualcun altro. Ogni tappa nomina il capitolo che la insegna, così la roadmap e il libro si leggono insieme.

## Cosa costruisce uno sviluppatore V

V è un linguaggio compilato e tipizzato staticamente per software manutenibile, con una libreria standard che copre la maggior parte di ciò che serve a un programma. Compila in C, quindi i binari sono veloci quanto il C e non hanno runtime da installare. Gli sviluppatori lo usano per strumenti da riga di comando, servizi web, utilità multipiattaforma e software che deve parlare con il C — driver, kernel, grafica, embedded.

Il ruolo è più o meno il lavoro di qualsiasi linguaggio compilato: scrivere il codice, mantenere la struttura semplice, testarla, profilare, distribuire un unico binario. Quello che cambia in V è quanto poco c'è tra l'intenzione e il codice macchina.

## Il percorso

Affronta le tappe in ordine. Ognuna termina con qualcosa che puoi eseguire.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## Scegli un percorso

Le tappe qui sopra sono comuni a ogni programma V. Quello che costruisci dopo dipende da cosa vuoi fare con V, e ogni percorso riusa parti diverse del libro.

| Percorso | Cosa richiede | Dove in questo libro |
|-------|---------------|--------------------|
| Strumenti CLI | modulo `os`, argomenti, codici di uscita, test | [Progetto I/O](ch12-io-project.md), [Testing](ch11-testing.md) |
| Servizi web | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| Sistemi e basso livello | memoria, unsafe, interop con C | [Interop con C](ch16-c-interop.md), [Gestione della Memoria](ch18-memory-management.md) |
| Grafica e giochi | `gg`, `sokol`, il modulo UI | [Funzionalità Avanzate](ch17-advanced-features.md) |
| Script e automazione | `.vsh`, `os.exec`, `os.system` | [Tooling](ch19-tooling.md) |
| Compilatori e metaprogrammazione | comptime `$for`, `$if`, reflection | [Funzionalità Avanzate](ch17-advanced-features.md), [Generics](ch10-generics.md) |

## Progetti, in ordine di difficoltà

1. **Un contatore di parole** — un file in ingresso, una tabella in uscita. Tappa 3.
2. **Un'API JSON con veb e SQLite** — route, persistenza, gestione degli errori.
   Tappa 3.
3. **Un generatore di siti statici** — Markdown in ingresso, HTML in uscita, una CLI
   attorno. Questo libro è uno di questi.
4. **Un server di chat** — goroutine, canali, una porta.
5. **Un harness di benchmark** — cronometri, `v -profile`, e un report che
   mostreresti a qualcuno. Tappa 4.

## Domande frequenti

**V è usato in produzione?** V è pre-1.0 e il linguaggio è stabile, ma cambiamenti
incompatibili capitano ancora prima del congelamento della 1.0, e la libreria
standard cresce dopo senza rompere nulla. Fissa una versione se ne dipendi, e
aspettati di leggere un changelog.

**In cosa V è davvero bravo?** Programmi veloci con binari piccoli, codice che
resta leggibile, e chiamare il C. Se un progetto è uno strumento da riga di
comando, un servizio o un pezzo di macchinario che deve parlare con una libreria C
esistente, V dà il meglio lì.

**Posso usare V per <cosa>?** Esistono app veb, UI per terminale, programmi
grafici e componenti di sistemi operativi scritti in V. Quello che non esiste
ancora è un ecosistema di pacchetti profondo: la libreria standard copre molto, e
VPM è piccolo, quindi metti in conto il tempo per il codice che altrimenti
installeresti.

**Quanto tempo richiede questo libro?** La documentazione di V è pensata per
essere letta in un fine settimana; questo libro va oltre, con più esempi e il
ragionamento dietro di essi. Leggere ed eseguire ogni capitolo richiede qualche
sera di lavoro, non qualche ora.
