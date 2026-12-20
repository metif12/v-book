# Appeler C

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

## Littéraux de chaîne C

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

## Passer des chaînes V à C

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

## Fonctions C variadiques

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
