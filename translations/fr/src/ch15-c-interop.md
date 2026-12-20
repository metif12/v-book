# Chapitre 15 : Interop C

V compile vers C, ce qui rend l'interop C étonnamment directe : vous incluez un en-tête C, redéclarez côté V les fonctions dont vous avez besoin, et vous les appelez. La même porte s'ouvre dans les deux sens - une fonction V marquée `@[export]` peut être liée depuis C. Ce chapitre couvre l'appel de C, l'appel depuis C, et les règles de types et de mémoire qui décident si la frontière est sûre.

Gardez les appels `C.` dans des fichiers nommés `foo.c.v` quand vous pouvez : le suffixe indique au compilateur (et aux lecteurs) que le fichier est spécifique au backend, et permet à `-Wimpure-v` de signaler l'interop qui s'est échappée dans du code ordinaire.


## Dans ce chapitre

- [Appeler C](ch15-01-calling-c.md)
- [Callbacks](ch15-02-callbacks.md)
- [Appeler V depuis C](ch15-03-calling-v-from-c.md)
- [Assembleur en ligne](ch15-04-inline-assembly.md)

## Pour aller plus loin

### Structs C

Une struct C se redéclare en `struct C.Name`. Vous n'avez besoin que des champs que vous utilisez, mais leurs types et leur ordre doivent correspondre à la définition C. Un `int` C fait 32 bits, donc le type du champ est `i32` - l'`int` propre à V fait 64 bits sur une cible 64 bits :

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

L'epoch est un horodatage fixe, donc la sortie ne dépend pas de la date du jour. `C.gmtime` renvoie un pointeur, et V déréférence les champs automatiquement.

Quand le type C est un typedef d'une struct anonyme, ajoutez `@[typedef]`. Un descripteur opaque comme `FILE` n'a besoin que du nom - pas de champs - parce que le pointeur est tout ce que V touche jamais :

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Directives et drapeaux

| Directive | Effet |
|---|---|
| `#include "file.h"` | Colle un en-tête dans le C généré |
| `#include <file.h>` | Idem, pour les en-têtes système |
| `#flag -lm` | Passe un drapeau au compilateur/éditeur de liens C |
| `#flag -I/path` | Ajoute un répertoire d'inclusion |
| `#flag -L/path` | Ajoute un répertoire de bibliothèques |
| `#flag linux -lm` | Applique le drapeau seulement pour la cible Linux |

Chaque drapeau va sur sa propre ligne. `#include` n'affecte que le côté C : V a toujours besoin des déclarations `fn C.` pour tout ce que vous appelez.

### Les types à travers la frontière

| C | V |
|---|---|
| `int` (champ de struct) | `i32` |
| `int` (signature de fonction) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` ou `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| pointeur de fonction | `fn (...) ...` |

`C.int` n'est pas un type utilisable dans les expressions V - `C.int(42)` est une erreur sur une fonction C inconnue. Utilisez les types propres à V ; la table ci-dessus est ce que le côté C verra.

### `unsafe` et mémoire

Les transtypages de pointeurs et la lecture à travers un pointeur C exigent `unsafe` :

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

Les règles qui gardent cela sain :

- Un pointeur passé à C doit rester valide tant que C l'utilise. Ne laissez pas la valeur V propriétaire sortir de sa portée, et ne laissez pas le GC le déplacer.
- Un pointeur C stocké en V ne doit pas survivre à l'objet C vers lequel il pointe.
- Gardez chaque bloc `unsafe` petit et commentez pourquoi le transtypage est valide.

### Traduire du C en V

`v translate` convertit du code C en V :

```bash
v translate myheader.h
```

Il s'appuie sur l'outil externe C2V, que V télécharge dans `~/.vmodules/c2v` au premier usage. Le résultat est un point de départ : le code traduit demande souvent du nettoyage, et les types propres à V (`string` au lieu de `char*`) doivent être adoptés à la main.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `C.int(42)` | Erreur de compilation : fonction C inconnue | Utilisez `i32(42)` ou `int(42)` |
| `c'hello ${name}'` | Le texte est pris littéralement | Construisez une chaîne V, passez `.str` |
| Aucune déclaration `fn C.` | Erreur de compilation : fonction inconnue | Déclarez la fonction C avec des types V |
| `#include` manquant | Une erreur du compilateur C, pas de V | Ajoutez l'en-tête |
| `-lm` manquant sous Linux | Erreur d'édition de liens pour `sqrt`, `sin`, ... | `#flag linux -lm` |
| Champ `int` dans une struct C redéclarée | Mauvaise taille et disposition en 64 bits | Utilisez `i32` |
| Lire un pointeur C après la mort de son propriétaire | Comportement indéfini | Gardez le propriétaire vivant |
| `cstring_to_vstring(p)` hors de `unsafe` | Avertissement du compilateur sur un appel risqué | Enveloppez dans `unsafe { }` |

## Référence

| Forme | Signification |
|---|---|
| `#include <x.h>` | Inclut un en-tête C |
| `#flag -lm` | Passe un drapeau de compilation/édition de liens |
| `fn C.name(args) ret` | Déclare une fonction C |
| `c'text'` | Littéral de chaîne C (sans interpolation) |
| `s.str` | Le `char*` derrière une chaîne V |
| `unsafe { cstring_to_vstring(p) }` | Copie une chaîne C dans une chaîne V |
| `struct C.Name { ... }` | Redéclare une struct C |
| `@[typedef] struct C.Name {}` | Redéclare une struct C typedefée |
| `@[export: 'name']` | Exporte une fonction V vers C |
| `voidptr` / `byteptr` / `charptr` | Pointeurs non typé / d'octets / de texte |
| `v -shared -o lib.so file.v` | Compile une bibliothèque partagée |
| `v -o out.c file.v` | Émet du C au lieu de compiler |
| `v translate file.c` | Traduit C en V (nécessite C2V) |

## Exercices

1. Déclarez et appelez `abs` de C depuis `<stdlib.h>` pour un `int`, puis `fabs` de C depuis `<math.h>` pour un `f64`.
2. Écrivez une fonction V `fn clamp(x int, lo int, hi int) int`, exportez-la sous `v_clamp`, et compilez-la en bibliothèque partagée. Vérifiez le symbole avec `objdump -p lib.dll | findstr v_clamp` (ou `nm` sous Unix).
3. Triez en C un tableau de chaînes avec `qsort` et un callback V. Indice : les éléments sont des pointeurs `&char`, et le callback compare deux valeurs `&&char` avec `C.strcmp`.

## Inclure des en-têtes et passer des drapeaux

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` colle l'en-tête C dans le C généré. `#flag` passe un drapeau au compilateur C pour ce module - bibliothèques (`-l`), chemins d'inclusion (`-I`) et chemins de bibliothèques (`-L`).

## Déclarer des fonctions C

Une fonction C se déclare comme une fonction V avec `C.` dans son nom et sans corps :

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

En voici une qui s'exécute :

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## Les types à travers la frontière

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

Les littéraux de chaîne C s'écrivent `c'text'`.

## Exporter des fonctions V vers C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

Le côté C voit une fonction nommée `my_v_function`.

## Règles de mémoire

- Un pointeur V confié à C ne doit pas être libéré ni déplacé tant que C le détient.
- C ne doit pas garder le pointeur après que l'objet V est sorti de sa portée.
- Gardez chaque bloc `unsafe` aussi petit que possible, avec un commentaire disant pourquoi il est sain.

## Compiler

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## Référence

| Forme | Signification |
|---|---|
| `#include "x.h"` | Inclut un en-tête C |
| `#flag -lm` | Passe un drapeau au compilateur C |
| `fn C.f(int) int` | Déclare une fonction C |
| `c'text'` | Littéral de chaîne C |
| `@[export: 'name']` | Exporte une fonction V sous un nom C |
| `voidptr` | Pointeur C non typé |
| `unsafe { ... }` | Travail de pointeurs que le compilateur ne peut pas vérifier |

## Suivant

[Chapitre 16 : Tests](ch16-testing.md)
