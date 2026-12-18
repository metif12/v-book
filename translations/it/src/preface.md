# Prefazione

Questo libro insegna il linguaggio di programmazione V costruendo programmi, una piccola
idea alla volta. È scritto per chi impara facendo: ogni concetto
arriva con codice che puoi eseguire, e il codice in questo libro è testato dal
compilatore V stesso.

## Per chi è questo libro

Due tipi di lettori:

- **Nuovo a V** - leggi i capitoli in ordine, esegui gli esempi man mano che li
  incontri, e alla prima lettura fermati prima delle sezioni *Approfondimento*.
- **Programmatore esperto** - ogni pagina funziona anche come riferimento. Salta
  alle tabelle, alle sezioni *Approfondimento* e alle appendici, e torna per
  i capitoli che sono nuovi per te.

Non si presuppone alcuna conoscenza di V. L'esperienza con qualsiasi altro linguaggio -
soprattutto Go, C, Rust o Python - rende rapidi i primi capitoli, ma le regole del
linguaggio sono spiegate fin dall'inizio.

## Come leggere questo libro

Il libro ha quattro parti:

- **Parte I: Per Iniziare** - installare V, scrivere il primo programma, e imparare
  la forma di un progetto V.
- **Parte II: Concetti di Programmazione Comuni** - variabili, tipi, funzioni,
  flusso di controllo, memoria, struct, enum, moduli, collezioni e gestione degli errori.
- **Parte III: V Intermedio** - generics, testing, concorrenza, sviluppo
  web, interop con C, tooling e progetti completi.
- **Appendici** - riferimenti a parole chiave, operatori e sintassi, la mappa
  della libreria standard, esercizi e traduzioni.

I capitoli si basano l'uno sull'altro, ma ogni pagina è autosufficiente quando
devi cercare qualcosa. La [Roadmap di V](roadmap.md) trasforma il libro in un percorso:
nomina l'ordine in cui leggere le cose e i progetti da costruire lungo la strada.

Alcune convenzioni si ripetono in ogni capitolo:

- Le **tabelle** riassumono le regole appena spiegate in una pagina.
- Le sezioni **Approfondimento** coprono dettagli che puoi saltare alla prima lettura.
- Gli **errori comuni** elencano gli errori che succedono davvero, e la correzione.
- Gli **esercizi** alla fine di una pagina sono pratica facoltativa.
- **Avanti** rimanda alla pagina che segue.

## Esempi di codice

Ogni blocco di codice V in questo libro è compilato ed eseguito automaticamente in CI:

- I blocchi `v` sono compilati ed eseguiti.
- I blocchi `v ignore` non sono compilati (pseudocodice o esempi incompleti).
- I blocchi `v no_run` sono compilati ma non eseguiti (esempi che bloccherebbero o
  richiederebbero input).
- I blocchi `output` mostrano esattamente ciò che stampa il blocco sopra - e la CI fallisce se
  il programma e l'output mostrato non concordano mai.

I comandi shell appaiono nei blocchi `bash`; sono per il tuo terminale, non per il
tester. Per eseguire un esempio da solo, mettilo in un file ed eseguilo:

```bash
v run main.v
```

## Il sito web

Il libro è anche un sito web, generato da questo stesso Markdown da un programma
scritto in V. La barra laterale sinistra è il sommario, `Ctrl`/`Cmd`+`K` (o
`/`) apre la ricerca, e il tema segue il sistema finché non scegli chiaro o
scuro. Il menu delle lingue ti tiene sulla stessa pagina quando esiste una traduzione,
e il sito funziona offline una volta che l'hai aperto.

## Versioni e accuratezza

Questo libro è scritto per **V 0.5.x** (0.5.3 durante questa revisione).
Le funzionalità aggiunte nella serie 0.5 sono contrassegnate come tali. V è ancora pre-1.0, quindi
i piccoli dettagli possono cambiare: ogni affermazione qui è stata verificata con il compilatore,
e quando qualcosa sembra diverso sulla tua macchina, il compilatore è la fonte
di verità.

## Traduzioni

Questo libro è disponibile in 16 lingue oltre all'inglese. Vedi
[Appendice F](appendix-f-translations.md) per l'elenco e lo stato di ciascuna.

## Contribuire

Questo libro è un progetto comunitario. Il sorgente, l'issue tracker e la
guida alle traduzioni vivono in
[il repository GitHub](https://github.com/metif12/v-book). Correzioni,
nuovi esercizi e aiuto con le traduzioni sono tutti benvenuti.
