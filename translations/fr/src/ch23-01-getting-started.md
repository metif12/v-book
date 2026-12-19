# Getting Started

- Une syntaxe pour plusieurs bases SQL - SQLite, MySQL et Postgres aujourd'hui.
- Des requêtes écrites en V, vérifiées par le compilateur.
- Des requêtes paramétrées, donc l'entrée utilisateur ne peut pas injecter de SQL.
- Des résultats en structs typées - pas d'analyse de lignes à la main.

## Se connecter

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` est parfait pour les exemples et les tests : la base disparaît à la fin du programme. Une vraie application utilise un fichier.
