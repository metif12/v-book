# Capitolo 3: Concetti Comuni

Questo è il nucleo del linguaggio: i concetti che ogni programma V usa. Ogni sezione è una pagina completa, così puoi leggere il capitolo in ordine o saltare a un argomento.

## Cosa imparerai

- [Variabili e Mutabilità](ch03-01-variables.md) - `:=`, `mut`, regole di shadowing, costanti.
- [Tipi di Dato](ch03-02-data-types.md) - interi, float, booleani, stringhe, rune, conversioni.
- [Funzioni](ch03-03-functions.md) - parametri, valori di ritorno, variadics, funzioni come valori.
- [Commenti](ch03-04-comments.md) - commenti di riga e di blocco.
- [Flusso di Controllo](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Variabili e Tipi](ch03-06-by-example-variables-and-types.md)
- [Flusso di Controllo](ch03-07-by-example-flow-of-control.md)

## Un assaggio

Tutto in questo capitolo appare in un breve programma: una funzione, un ciclo, una
condizione e l'interpolazione di stringhe.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## Come leggere questo capitolo

- **Nuovo a V:** leggi le pagine in ordine. Fermati prima di una sezione *Approfondimento* se ti sembra pesante e torna più tardi.
- **Cerchi qualcosa:** ogni pagina termina con tabelle di riferimento e una tabella degli errori - salta direttamente a quelle.
- **Avanzato:** le sezioni *Approfondimento* coprono il comportamento del compilatore, i casi limite e le prestazioni.

## Riepilogo

Dopo questo capitolo sai leggere e scrivere piccoli programmi V. Il prossimo capitolo spiega cosa succede alla loro memoria.

## Avanti

[Capitolo 4: Ownership e Memoria](ch04-ownership-and-memory.md)
