# Lire les résultats et les requêtes

- `select from Customer` renvoie `[]Customer` - un tableau typé que vous pouvez parcourir.
- `select count from Customer` renvoie un `int`.
- `select id, name from Customer` renvoie toujours `[]Customer` ; les champs non sélectionnés gardent leurs valeurs zéro.
- Un champ optionnel s'affiche enveloppé dans `Option(...)` - `Option('uk')` pour une valeur définie.

## Référence des requêtes

| Instruction | Exemple |
|---|---|
| Créer une table | `create table Customer` |
| Insérer une ligne | `insert customer into Customer` |
| Mettre à jour | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Supprimer | `delete from Customer where name == 'Bob'` |
| Tout sélectionner | `select from Customer` |
| Filtrer et trier | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Compter | `select count from Customer` |
| Quelques colonnes | `select id, name from Customer` |

Les conditions utilisent les opérateurs de V : `==`, `!=`, `<`, `>`, `&&`, `||`.
