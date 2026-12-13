# Annexe A : Mots-clés

Ces 48 mots sont réservés par le compilateur V - vous ne pouvez pas les utiliser comme noms de variables, de fonctions ou de types. Tout le reste, y compris des mots comme `string` et `map`, est un identifiant ordinaire ou un nom de type intégré.

| Mot-clé | Signification |
|---|---|
| `as` | Alias d'import : `import os as system` |
| `asm` | Assembleur en ligne |
| `assert` | Vérifie une condition à l'exécution |
| `atomic` | Déclare une variable atomique pour l'accès concurrent |
| `break` | Quitte une boucle ou `match` |
| `const` | Constante de compilation |
| `continue` | Saute à l'itération suivante de la boucle |
| `defer` | S'exécute au retour de la fonction |
| `dump` | Affiche une expression avec sa valeur (débogage) |
| `else` | Branche alternative |
| `enum` | Déclaration d'énumération |
| `false` | Booléen faux |
| `fn` | Déclaration de fonction ou de méthode |
| `for` | Boucle |
| `global` | Section de champ `__global` / accès global |
| `go` | Démarre une fonction dans une nouvelle goroutine |
| `goto` | Saute à une étiquette |
| `if` | Conditionnel |
| `import` | Amène un module dans le fichier |
| `in` | Test d'appartenance |
| `interface` | Déclaration d'interface |
| `is` | Test de type : `x is Type` |
| `isreftype` | Vérification `$isreftype(...)` à la compilation |
| `likely` | Indice de branche : généralement vrai |
| `lock` | Verrouille un objet `shared` pour l'écriture |
| `match` | Filtrage par motif |
| `module` | Déclaration de module |
| `mut` | Autorise la mutation |
| `nil` | Le pointeur null |
| `none` | La valeur d'option absente |
| `offsetof` | `__offsetof(Struct, field)` à la compilation |
| `or` | Gère l'échec d'une option ou d'un résultat |
| `pub` | Exporte depuis le module |
| `return` | Quitte la fonction, éventuellement avec une valeur |
| `rlock` | Verrouille un objet `shared` pour la lecture |
| `select` | Attend sur plusieurs opérations de canal |
| `shared` | Données partagées entre goroutines |
| `sizeof` | Taille d'un type en octets |
| `spawn` | Démarre du travail concurrent (ancienne forme ; `go` est actuel) |
| `static` | Variable statique - seulement en code traduit ou `unsafe` |
| `struct` | Déclaration de struct |
| `true` | Booléen vrai |
| `type` | Déclaration ou alias de type |
| `typeof` | `typeof(x)` - le type d'une valeur à la compilation |
| `union` | Déclaration d'union |
| `unlikely` | Indice de branche : rarement vrai |
| `unsafe` | Sort des vérifications de sûreté |
| `volatile` | Mémoire que le matériel ou d'autres code peuvent changer |

## Groupes à connaître

- **Mutabilité et visibilité :** `mut`, `pub`, `const`.
- **Flux de contrôle :** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Concurrence :** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Types :** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Trappes de bas niveau :** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **À la compilation :** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## Pas des mots-clés : les formes `$`

Les constructions comptime commencent par `$` et ne sont pas des mots réservés : `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. Elles sont documentées dans [Chapitre 17 : Fonctionnalités avancées](ch17-advanced-features.md).

## Suivant

[Annexe B : Opérateurs](appendix-b-operators.md)
