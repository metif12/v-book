# Capitolo 21: ORM e Database

La maggior parte dei programmi alla fine memorizza qualcosa: un utente, un ordine, una nota. La
risposta usuale è un database relazionale, e V include un ORM (object-relational
mapping) che ti permette di scrivere query in V stesso.

L'ORM è in **stato alpha**: funziona, ma aspettati che cambi.

## In questo capitolo

- [Per iniziare](ch21-01-getting-started.md)
- [Modelli e un esempio completo](ch21-02-models-and-a-complete-example.md)
- [Leggere risultati e query](ch21-03-reading-results-and-queries.md)

## Approfondimento

- L'ORM traduce il tuo blocco in SQL a tempo di compilazione: un nome di campo che
  non esiste sulla struct è un errore di compilazione, non di runtime.
- La vecchia API a chiamata di funzione (`orm.new_query`, `QueryBuilder`) è deprecata e
  sarà rimossa dopo il 2027-08-17; usa la sintassi `sql db { ... }` per il nuovo codice.
- Il riferimento e la lista dei driver vivono in `vlib/orm/` e `vlib/db/`.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `insert Customer{...} into Customer` | Errore di compilazione: l'insert dell'ORM richiede una variabile | Assegna prima la struct a una variabile |
| Nessun campo `id` per primo | La tabella non ha una chiave primaria che l'ORM possa usare | Inizia con `id int @[primary; serial]` |
| Dimenticare `!` o `or` | Errore di compilazione: la query restituisce un result | Aggiungi `!` o `or { ... }` |
| Trattare un `?string` come `string` | È un option | Scompattalo con `or { '' }` o match |

## Esercizi

1. Modella un `Book` con titolo, autore e anno, inseriscine due e seleziona quelli dopo il 2000.
2. Aggiungi un campo `?string` e stampa le righe in cui è `none`.
3. Aggiorna una riga e mostra il cambiamento con una nuova select.

## Avanti

[Capitolo 22: Progetto I/O: Costruire uno Strumento CLI](ch22-io-project.md)
