# Capitolo 23: ORM e Database

La maggior parte dei programmi alla fine memorizza qualcosa: un utente, un ordine, una nota. La
risposta usuale è un database relazionale, e V include un ORM (object-relational
mapping) che ti permette di scrivere query in V stesso.

L'ORM è in **stato alpha**: funziona, ma aspettati che cambi.

## Cosa ti dà l'ORM

- Una sintassi per diversi database SQL - SQLite, MySQL e Postgres oggi.
- Query scritte in V, controllate dal compilatore.
- Query parametrizzate, così l'input utente non può iniettare SQL.
- Risultati come struct tipizzate - nessun parsing manuale delle righe.

## Connessione

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` è perfetto per esempi e test: il database sparisce quando il
programma finisce. Una vera applicazione usa un file.

## Una struct è una tabella

Ogni campo è una colonna, e il nome della struct è il nome della tabella:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Un campo chiamato `id` di tipo intero deve essere il primo campo; `@[primary; serial]`
  lo rende la chiave primaria auto-incrementante.
- `?string` diventa una colonna che può essere `NULL`.
- `@[table: 'customers']` sopra la struct rinomina la tabella (il default è
  il nome della struct, case-sensitive).

## Un esempio completo

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

Ogni blocco `sql db { ... }` è un'espressione. Aggiungi `!` per propagare un errore
del database (o gestiscilo con `or { ... }`).

## Leggere i risultati

- `select from Customer` restituisce `[]Customer` - un array tipizzato che puoi iterare.
- `select count from Customer` restituisce un `int`.
- `select id, name from Customer` restituisce comunque `[]Customer`; i campi non
  selezionati mantengono i loro valori zero.
- Un campo opzionale stampa avvolto in `Option(...)` - `Option('uk')` per un valore impostato.

## Riferimento delle query

| Istruzione | Esempio |
|---|---|
| Creare una tabella | `create table Customer` |
| Inserire una riga | `insert customer into Customer` |
| Aggiornare | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Cancellare | `delete from Customer where name == 'Bob'` |
| Selezionare tutto | `select from Customer` |
| Filtrare e ordinare | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Contare | `select count from Customer` |
| Alcune colonne | `select id, name from Customer` |

Le condizioni usano gli operatori di V: `==`, `!=`, `<`, `>`, `&&`, `||`.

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

[Capitolo 24: Verifica Formale e V](ch24-formal-verification.md)
