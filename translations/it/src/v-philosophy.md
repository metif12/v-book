# Filosofia e Obiettivi di V

V si descrive in una frase: *semplice, veloce, sicuro, compilato - per
sviluppare software manutenibile*. Quella frase è un brief di progettazione, e la maggior parte
delle regole del linguaggio ne deriva. Conoscere il brief rende V più facile da imparare:
quando una regola sembra insolita, di solito c'è una ragione che sai nominare.

## Semplice

V punta a essere un linguaggio piccolo che puoi imparare in un fine settimana e tenere in testa.
Nella maggior parte dei casi c'è un solo modo di fare qualcosa, così il codice scritto da
estranei sembra familiare:

- Niente ereditarietà, niente eccezioni, niente null (fuori da `unsafe`), niente valori
  non definiti.
- Uno stile ufficiale, imposto da `v fmt` - non c'è nulla di cui discutere.
- Un piccolo insieme di parole chiave e operatori (vedi [Appendice A](appendix-a-keywords.md)
  e [Appendice B](appendix-b-operators.md)).
- Generics, tipi sum e codice a tempo di compilazione ci sono, ma sono scritti
  in modo semplice.

L'obiettivo non è il minimalismo fine a se stesso. Un linguaggio più piccolo è più facile da
leggere, più facile da insegnare, e più facile da mantenere stabile.

## Veloce

Veloce significa due cose in V:

- **Compilazione veloce.** Il compilatore è scritto in V e costruito per compilare
  se stesso e progetti normali rapidamente. Ecco perché il ciclo modifica-esecuzione sembra
  istantaneo e perché `v run` è usato in tutto questo libro.
- **Programmi veloci.** V compila in C leggibile per impostazione predefinita, quindi la toolchain C
  fa l'ottimizzazione pesante, e un programma V ottiene le stesse prestazioni del
  C equivalente. Non c'è runtime da installare: un web server è un piccolo
  binario.

## Sicuro

La sicurezza in V riguarda soprattutto i default:

- Variabili e struct sono immutabili a meno che tu non le marchi `mut`.
- Gli argomenti delle funzioni sono immutabili a meno che il chiamante non scriva `mut`.
- Array e stringhe hanno il controllo dei limiti.
- Non c'è null. Un valore che può mancare è `?T`, e uno che può fallire
  è `!T` - e il compilatore ti obbliga a gestirli entrambi.
- I tipi sum più `match` rendono esplicito "una di queste forme".

Queste scelte costano un po' di digitazione e risparmiano una classe di bug. Il capitolo 9 copre
il modello degli errori; il capitolo 4 copre memoria e ownership.

## Manutenibile

La manutenibilità è l'obiettivo che gli altri tre servono: codice facile da cambiare
anni dopo. V lo persegue con un formato standard, un linguaggio compatto, test
integrati (file `_test.v` con `assert`), documentazione generata dai commenti
di documentazione, e una libreria standard che copre il lavoro quotidiano. Un progetto è un
`v.mod` e un albero di file `.v` - nessun build system da ricostruire.

## I compromessi

Una filosofia è anche ciò che un linguaggio rifiuta di fare. Le scelte di V sono pragmatiche
più che puriste:

- **La gestione della memoria è una scelta.** Il default è un GC tracing, ma
  `-autofree`, `-gc none`, `-prealloc` e il controllo opzionale `-ownership` ti permettono
  di muoverti lungo lo spettro dalla comodità al controllo (capitolo 18).
- **C è una funzionalità.** V compila in C e parla con C senza cerimonie, così
  riusa decenni di toolchain e librerie invece di nasconderli.
- **Pragmatismo sopra purezza.** Le funzionalità arrivano quando sono pronte, e il
  progetto lo dice invece di fingere il contrario. V è pre-1.0: il linguaggio
  cambia ancora, e il compilatore è sempre l'autorità finale.
- **Compatibilità con uno scopo.** La serie V 0.5 ha mantenuto funzionanti i vecchi programmi
  dove poteva mentre il compilatore V3 diventava il default, e ha rimosso le vecchie
  grafie solo quando una sostituzione era stabilita.

## Gli obiettivi

Gli obiettivi dichiarati del progetto, in breve:

- Un linguaggio per **software manutenibile** che sia anche piacevole da scrivere.
- **Compilazione veloce** e **programmi veloci** senza un runtime pesante.
- **Sicurezza per impostazione predefinita**, con una via di fuga (`unsafe`) quando la macchina
  lo esige.
- **Interop con C** e **cross-compilazione** come funzionalità di prima classe, così un solo
  codebase può essere distribuito ovunque.
- **Strumenti inclusi**: formatter, test runner, documentazione, profiler, package
  manager, e ora il tooling per agenti del
  [capitolo 19](ch17-tooling.md).

Il progetto traccia ciò che resta prima della 1.0 nella sua
[roadmap](https://github.com/vlang/v/blob/master/ROADMAP.md), e le note di rilascio
sono su [vlang.io](https://vlang.io).

## Come questo si mostra nel libro

Incontrerai la filosofia come regole concrete. Quando un capitolo spiega *perché*
V fa qualcosa in un certo modo - perché gli errori sono valori, perché `mut` è esplicito,
perché il modello di memoria ha diversi modi - di solito è uno di questi quattro
pilastri che si mostra.

Se vuoi la formulazione ufficiale invece di questo riassunto, leggi la
documentazione di V su [docs.vlang.io](https://docs.vlang.io) e la homepage del
linguaggio su [vlang.io](https://vlang.io).
