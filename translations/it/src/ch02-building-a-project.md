# Capitolo 2: Costruire un Progetto

Un programma è più di un file. Un progetto V ha una struttura di cartelle, un manifest, un formattatore e dei test - e `v` ti dà tutti e quattro. Questo capitolo imposta il flusso di lavoro che userai per ogni progetto successivo.

## Cosa imparerai

- [Struttura del Progetto](ch02-01-project-structure.md) - cartelle, moduli e il punto di ingresso.
- [v.mod](ch02-02-vmod.md) - il manifest del progetto e le sue dipendenze.
- [Formattazione con v fmt](ch02-03-formatting.md) - un unico stile canonico, scritto dallo strumento.
- [Test con v test](ch02-04-testing.md) - test che girano con un solo comando.

## Un assaggio

`v init` crea lo scheletro di un progetto nella directory corrente. Il suo `main.v` è il programma che già conosci:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Poi i quattro comandi del capitolo:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## Come leggere questo capitolo

- **Nuovo a V:** segui le quattro pagine in ordine - si costruiscono l'una sull'altra.
- **Vieni da un altro linguaggio:** le differenze interessanti sono la regola di V di un modulo per directory e l'assenza di un file di package manager oltre a `v.mod`.
- **Stai impostando un nuovo progetto:** le tabelle di riferimento in [Struttura del Progetto](ch02-01-project-structure.md) e [v.mod](ch02-02-vmod.md) sono tutto ciò che ti serve.

## Riepilogo

Ora hai un progetto che si esegue, si formatta e si testa da solo. Il prossimo capitolo è il linguaggio stesso.

## Avanti

[Capitolo 3: Concetti Comuni](ch03-common-concepts.md)
