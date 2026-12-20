# Chapitre 12 : Fonctionnalités avancées

La majeure partie de V est du code ordinaire : valeurs, fonctions, flux de contrôle. Ce chapitre porte sur la couche au-dessus - les parties du langage qui s'exécutent pendant que le programme est encore en cours de compilation. Les attributs disent quelque chose au compilateur sur une déclaration, `$if` et `$for` décident de ce que contiendra le programme, et la surcharge d'opérateurs et la réflexion à la compilation permettent à un type de se décrire lui-même. Bien utilisés, ils suppriment la duplication et ne coûtent rien à l'exécution.


## Dans ce chapitre

- [Attributs](ch12-01-attributes.md)
- [Conditions à la compilation](ch12-02-compile-time-conditions.md)
- [Boucles à la compilation](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `@[if debug]` sur une fonction qui renvoie une valeur | Erreur de compilation : only functions that do NOT return values can have `@[if debug]` tags | Renvoyez via un paramètre, ou déplacez `$if` dans le corps |
| `$for x in some_array` | Le corps ne s'exécute jamais silencieusement - `$for` n'est pas une boucle d'exécution | Utilisez un `for` normal pour les tableaux |
| `println('${u.$(field.name)}')` | Erreur de syntaxe : unexpected token `${`, expecting name | Lisez-le dans une locale : `value := u.$(field.name)` |
| Définir `>` ou `!=` | Erreur de compilation : ils sont générés automatiquement depuis `==` et `<` | Définissez `==` et `<` à la place |
| Appeler une fonction `@[unsafe]` hors de `unsafe` | Avertissement : must be called from an `unsafe` block | Enveloppez l'appel dans `unsafe { }` |
| `$if sizeof(int) == 1` | Erreur de compilation : cannot evaluate the condition at compile time | Utilisez un `if` d'exécution, ou `$compile_error` dans un `$if` pris en charge |

## Référence

### Attributs

| Attribut | Effet |
|---|---|
| `@[deprecated]` | Avertit là où la déclaration est utilisée |
| `@[deprecated: 'reason']` | Idem, avec la raison dans l'avertissement |
| `@[inline]` / `@[noinline]` | Demande au compilateur C d'inliner (ou non) une fonction |
| `@[unsafe]` | Marque une fonction comme risquée ; les appelants sont avertis hors `unsafe` |
| `@[if flag]` | Ne compile la déclaration que quand `flag` est vrai ; les fonctions doivent ne rien renvoyer |
| `@[direct_array_access]` | Fait confiance aux indices de tableau du programmeur dans la fonction, en sautant les vérifications de bornes |
| `@[heap]` | Alloue toujours la struct sur le tas (voir [Chapitre 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Emballe les champs de struct sans remplissage (voir [Chapitre 4](ch04-ownership-and-memory.md)) |

### Formes à la compilation

| Forme | Signification |
|---|---|
| `$if cond { } $else { }` | Ne compile que la branche correspondante |
| `$if flag ? { }` | Branche sur un `-d flag` |
| `$if cond { a } $else { b }` | Idem, en expression |
| `$for field in T.fields` | Déroule sur les champs de struct |
| `$for e in T.values` | Déroule sur les valeurs d'enum |
| `$for v in T.variants` | Déroule sur les variantes de type somme |
| `$for m in T.methods` | Déroule sur les méthodes |
| `$for a in T.attributes` | Déroule sur les attributs de déclaration |
| `$for part in 'a/b'.split('/')` | Déroule sur un découpage de chaîne à la compilation |
| `$d('name', default)` | Lit la valeur de `-d name=value` |
| `$(field.name)` | Accède à un champ par son nom reflété |
| `$method(args)` | Appelle une méthode par son nom reflété |
| `$embed_file(path)` | Intègre un fichier dans l'exécutable à la compilation |
| `$compile_error('msg')` / `$compile_warn('msg')` | Arrête / avertit la compilation |

### Conditions `$if`

| Condition | Vraie quand |
|---|---|
| `windows`, `linux`, `macos` | Compilation pour cet OS |
| `x64` | Compilation pour une cible 64 bits |
| `debug` | Compilé avec `-g` |
| `test` | Compilé par `v test` |
| `prealloc` | Compilé avec `-prealloc` |
| `autofree` | Compilé avec `-autofree` |
| `ownership` | Compilé avec `-ownership` |
| `gcboehm` | Utilise le collecteur Boehm |
| `vgc` | Utilise le collecteur propre à V |
| `myflag ?` | Compilé avec `-d myflag` |

### Opérateurs surchargeables

| Opérateur | Forme de méthode | Notes |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | L'affectation composée est générée |
| `< ==` | `fn (a T) < (b T) bool` | Génèrent `> <= >=` et `!=` |
| `[]` | `fn (a T) [] (i int) E` | Lecture par indice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Écriture par indice |

## Exercices

1. Écrivez un wrapper `@[deprecated: 'use area2']` autour d'une fonction, appelez-le, et lisez l'avertissement.
2. Écrivez `fn sum[T](values []T) T` qui ne compile que pour un `T` numérique en utilisant `$if T is int { ... } $else $if T is f64 { ... }`.
3. Ajoutez une méthode `validate` qui utilise `$for field in Config.fields` pour rejeter les chaînes vides, et un attribut `@[json: 'name']` sur un champ que la boucle affiche.

## Suivant

[Chapitre 13 : Vérification formelle et V](ch13-formal-verification.md)
