# Introduzione

*Il Libro del Linguaggio di Programmazione V* è una guida completa al [linguaggio di programmazione V](https://vlang.io) — un linguaggio semplice, veloce, sicuro e compilato per costruire software manutenibile.

## Cos'è V

V è un linguaggio piccolo e tipizzato staticamente che compila in binari nativi tramite C (e in JavaScript o in codice macchina nativo con un flag). È progettato per essere imparato in un fine settimana e comunque usato per sistemi reali: server web, strumenti da riga di comando, compilatori.

- **Semplice** - un solo modo per scrivere quasi tutto, niente ereditarietà, cerimonia minima.
- **Veloce** - il compilatore è rapido, e i programmi girano veloci quanto il loro C.
- **Sicuro** - niente null per impostazione predefinita (`?T` e `!T` al suo posto), variabili immutabili per impostazione predefinita, array con controllo dei limiti.
- **Manutenibile** - un linguaggio piccolo con una ricca libreria standard.

## Per chi è questo libro

Entrambi i tipi di lettori:

- **Nuovi alla programmazione o a V** - leggete i capitoli in ordine e fermatevi prima delle sezioni *Approfondimento*.
- **Programmatori esperti** - ogni pagina è anche un riferimento: saltate alle tabelle, alle sezioni *Approfondimento* e alle appendici.

Non si presuppone alcuna conoscenza di V. L'esperienza con qualsiasi altro linguaggio rende rapidi i primi capitoli.

## Come usare questo libro

Il libro è organizzato in parti:

- **Parte I: Per Iniziare** - installare V, scrivere il primo programma, capire la struttura del progetto.
- **Parte II: Concetti di Programmazione Comuni** - variabili, tipi, funzioni, flusso di controllo, memoria, struct, enum, moduli, collezioni, gestione degli errori.
- **Parte III: V Intermedio** - generics, testing, concorrenza, sviluppo web, interop con C, funzionalità avanzate, tooling e progetti completi.
- **Appendici** - riferimenti a parole chiave, operatori e sintassi, la mappa della libreria standard, esercizi e traduzioni.

Ogni capitolo si basa sui precedenti, ma ogni pagina è anche autosufficiente quando devi cercare qualcosa.

## Esempi di codice

Ogni blocco di codice V in questo libro è compilato ed eseguito automaticamente in CI:

- I blocchi `v` sono compilati ed eseguiti.
- I blocchi `v ignore` non sono compilati (pseudocodice o esempi incompleti).
- I blocchi `v no_run` sono compilati ma non eseguiti (esempi che bloccherebbero o richiederebbero input).
- I blocchi `output` mostrano esattamente ciò che stampa il blocco sopra - e la CI fallisce se il programma e l'output mostrato non concordano mai.

## Versioni e accuratezza

Questo libro è scritto per **V 0.5.x** (0.5.3 durante questa revisione). Le funzionalità aggiunte nella serie 0.5 sono contrassegnate come tali. V è ancora pre-1.0, quindi i piccoli dettagli possono cambiare - ogni affermazione qui è stata verificata con il compilatore, e quando qualcosa sembra diverso sulla tua macchina, il compilatore è la fonte di verità.

## Traduzioni

Questo libro è disponibile in 16 lingue. Vedere [Appendice F](appendix-f-translations.md) per l'elenco completo.

## Contribuire

Questo libro è un progetto comunitario. Vedere [il repository GitHub](https://github.com/metif12/v-book) per come contribuire.
