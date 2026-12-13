# Chapitre 16 : Interop C

V compile vers C, ce qui rend l'interop C étonnamment directe : vous incluez un en-tête C, redéclarez côté V les fonctions dont vous avez besoin, et vous les appelez. La même porte s'ouvre dans les deux sens - une fonction V marquée `@[export]` peut être liée depuis C. Ce chapitre couvre l'appel de C, l'appel depuis C, et les règles de types et de mémoire qui décident si la frontière est sûre.

Gardez les appels `C.` dans des fichiers nommés `foo.c.v` quand vous pouvez : le suffixe indique au compilateur (et aux lecteurs) que le fichier est spécifique au backend, et permet à `-Wimpure-v` de signaler l'interop qui s'est échappée dans du code ordinaire.

## Les bases

### Appeler une fonction C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

Trois lignes font le travail :

- `#include <math.h>` est collé dans le C généré, donc le compilateur C voit la vraie déclaration.
- `fn C.sqrt(f64) f64` redéclare juste la fonction que vous appelez, avec des types V. V ne lit pas l'en-tête, donc il ne sait rien de `sqrt` tant que vous n'avez pas écrit cette ligne. Elle n'a pas besoin de corps - l'implémentation vit dans la bibliothèque C.
- `#flag linux -lm` passe `-lm` à l'éditeur de liens C sur Linux seulement, où `sqrt` vit dans la bibliothèque mathématique. Sous Windows, la ligne est ignorée et le programme se compile quand même.

Les noms de paramètres sont facultatifs dans une déclaration `C.` ; seuls les types comptent.

### Littéraux de chaîne C

Les fonctions C qui prennent du texte prennent généralement un `char*`. En V, écrivez un littéral de chaîne C avec `c'...'` - c'est une chaîne C terminée par zéro, pas une chaîne V :

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` est un pointeur vers des octets bruts - le type que `puts` accepte pour son argument de chaîne C. `c'...'` n'interpole **pas**, contrairement aux chaînes V ordinaires :

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

Il affiche le texte littéral `hello ${name}`. Construisez la chaîne côté V d'abord, puis passez sa représentation C.

### Passer des chaînes V à C

Une chaîne V est terminée par zéro, et son champ `str` est le `char*` sous-jacent. Déclarez le paramètre comme `charptr` (ou `&char`) et passez `s.str` :

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` correspond au `size_t` de C pour la valeur de retour. La chaîne V doit rester vivante pendant que C utilise le pointeur - ce qui est garanti ici, car l'appel se termine avant que `s` ne sorte de sa portée.

Dans l'autre sens, `cstring_to_vstring` copie une chaîne C dans une chaîne V. C'est risqué car V ne peut pas vérifier que le pointeur est valide ou terminé :

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

### Fonctions C variadiques

`printf` et sa famille prennent un format plus un nombre variable d'arguments. V les déclare en `...voidptr`, et le paramètre de format en `const_format &char` pour ne pas perdre le `const` :

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Passez `name.str` pour une chaîne V et la valeur elle-même pour les nombres. Le compilateur C ne peut pas vérifier le format contre les arguments - un mauvais spécificateur `%` est un comportement indéfini, pas une erreur V.

### Callbacks

Une fonction C qui prend un pointeur de fonction accepte une fonction V de signature correspondante. `atexit` est le plus petit exemple :

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

Le cas plus intéressant est `qsort`, où C appelle votre fonction de comparaison de nombreuses fois :

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

Le callback reçoit des pointeurs non typés, donc il les retransforme en `&int` dans `unsafe`. `nums.data` est le tampon du tableau, `nums.len` sa longueur, et `sizeof(int)` la taille des éléments - les trois correspondent à ce qu'attend `qsort`.

### Appeler V depuis C

Marquez les fonctions que C doit voir avec `@[export: 'name']` :

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compilez-la en bibliothèque partagée :

```bash
v -shared -o libvmath.so mylib.v
```

Côté C, le symbole exporté est `v_add` :

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

Seules les fonctions `@[export]` sont visibles dans la bibliothèque - une fonction V simple ne l'est pas. Si le côté C fait partie d'une compilation plus large, vous pouvez aussi demander à V la source C et la compiler vous-même :

```bash
v -o out.c mylib.v
```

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

## Suivant

[Chapitre 17 : Fonctionnalités avancées](ch17-advanced-features.md)
