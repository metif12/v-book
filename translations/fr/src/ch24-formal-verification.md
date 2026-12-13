# Chapitre 24 : Vérification formelle et V

## Ce qu'est la vérification formelle

Les tests montrent qu'une propriété tient pour les cas essayés. La vérification formelle montre qu'elle tient pour **chaque** exécution, en raisonnant sur le programme comme objet mathématique. Les ingrédients habituels sont une spécification (préconditions, postconditions, invariants), un modèle de la sémantique du programme, et un outil qui prouve que la spécification découle - un vérificateur de types, un model checker, un solveur SMT ou un assistant de preuve.

## Où en est V

V n'a **aucun vérificateur formel** : pas de contrats `requires`/`ensures`, pas d'invariants de boucle, pas d'intégration SMT, pas d'assistant de preuve. Ce qu'il a, c'est un ensemble de vérifications qui éliminent des classes entières de bugs à la compilation - une vérification légère obtenue sans écrire de preuve :

| Garantie | Mécanisme |
|---|---|
| Chaque valeur a un type | Typage statique, pas de conversions implicites |
| Pas de déréférencement null | Options `?T` |
| Les échecs sont gérés | Résultats `!T` |
| Les ensembles fermés sont traités | Types somme et `match` exhaustif |
| Pas d'usage après déplacement (optionnel) | `-ownership` |
| Le code spécifique au type est valide | `$if` avec `$compile_error` |
| Invariants aux frontières | `assert` et tests |

## Exhaustivité

Un enum plus `match` fait d'un cas manquant une erreur de compilation :

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Ajoutez une quatrième variante et cette fonction cesse de compiler jusqu'à ce que chaque `match` la traite. C'est une preuve par construction : le compilateur refuse le programme incomplet.

## Des options au lieu de null

Le système de types force le cas manquant à être traité :

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Il n'y a aucun moyen d'utiliser la valeur sans décider ce que signifie `none`.

## Gardes à la compilation

`$if` s'exécute pendant la compilation, et `$compile_error` transforme une condition violée en échec de compilation - une forme simple de contrat sur du code générique :

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invariants avec assert

`assert` énonce un invariant qui doit tenir là où il est écrit. Il est vérifié à l'exécution (et retiré en compilation `-prod`), donc il documente et attrape des bugs aux frontières - il ne prouve pas l'invariant.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Vérification de propriété

`v -ownership` est une analyse statique optionnelle qui rejette l'usage d'une valeur après son déplacement - un usage après libération attrapé à la compilation :

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Voir [Ramasse-miettes](ch04-02-garbage-collection.md) pour les modes.

## Concevoir pour la vérification

- **Rendez les états illégaux irreprésentables.** Préférez un type somme à une struct pleine de drapeaux qui peuvent se contredire.
- **Validez à la frontière, puis faites confiance au type.** Analysez l'entrée une fois vers des types qui ne peuvent pas être faux.
- **Assertissez ce que vous croyez.** Un `assert` qui ne se déclenche jamais est de la documentation ; un qui se déclenche est un bug trouvé tôt.
- **Testez des propriétés, pas seulement des exemples.** « Pour toute liste, trier deux fois égale trier une fois » attrape plus qu'un échantillon.
- **Activez les vérificateurs que vous avez** (`-ownership`, `-race` pour les tests de concurrence).

## Ce que V ne peut pas prouver aujourd'hui

- Les contrats de fonction et les invariants de boucle.
- L'absence de dépassement d'entier - l'arithmétique reboucle silencieusement.
- L'absence de courses de données - `-race` détecte les courses à l'exécution, il ne prouve pas leur absence.
- La terminaison.

## Référence

| Vous voulez | V vous donne |
|---|---|
| Une propriété pour toutes les valeurs d'un enum | Un `match` exhaustif |
| Pas de crash null | `?T` |
| Des erreurs gérées | `!T` |
| Une précondition à la compilation | `$if` + `$compile_error` |
| Un invariant à l'exécution | `assert` |
| Un déplacement vérifié statiquement | `-ownership` |
| Une course trouvée pendant les tests | `-race` |

## Exercices

1. Écrivez un `match` sur un enum de trois formes et ajoutez une quatrième variante - lisez l'erreur du compilateur.
2. Écrivez une fonction générique dont la branche `$else` appelle `$compile_error`, et essayez de l'instancier avec `bool`.
3. Ajoutez un `assert` à une fonction qui calcule un maximum, et expliquez quelle entrée le casserait.

## Suivant

[Annexe A : Mots-clés](appendix-a-keywords.md)
