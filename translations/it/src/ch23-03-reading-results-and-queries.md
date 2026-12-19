# Reading Results and Queries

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
