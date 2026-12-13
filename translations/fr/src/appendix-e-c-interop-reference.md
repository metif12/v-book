# Annexe E : Référence d'interop V et C

V compile via C, donc parler à C est direct : incluez l'en-tête, déclarez la fonction, et V génère l'appel. Cette annexe est la référence rapide ; la visite guidée est le [Chapitre 16 : Interop C](ch16-c-interop.md).

Une convention à suivre dès le premier jour : gardez les appels `C.` dans des fichiers nommés `foo.c.v` (et les appels `JS.` dans `foo.js.v`). Le compilateur sait alors quel code est spécifique au backend, et `-Wimpure-v` peut signaler un appel d'interop qui s'est échappé dans du code ordinaire.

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

[Annexe F : Traductions](appendix-f-translations.md)
