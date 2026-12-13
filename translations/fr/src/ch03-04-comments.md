# Commentaires

Le code s'explique une fois, à la personne qui l'écrit. Les commentaires l'expliquent à nouveau plus tard, à quelqu'un qui le lit froidement. La syntaxe des commentaires de V est minimale, et les conventions ci-dessous sont celles que suit la bibliothèque standard.

## Commentaires de ligne

`//` commence un commentaire qui va jusqu'à la fin de la ligne :

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V n'a pas de commentaire de bloc. Un commentaire qui ferait quatre lignes est un indice que le code a besoin d'être renommé, ou que l'explication a sa place dans le README.

## Commentaires de documentation

Un commentaire `//` placé directement au-dessus d'une déclaration en est la documentation. `v doc` et `v missdoc` le lisent, et c'est ce que les éditeurs affichent au survol :

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

Les commentaires de doc commencent par le nom de la chose qu'ils documentent, au présent à la troisième personne : "returns", pas "Return". Ils décrivent ce que l'appelant obtient, pas comment la fonction fonctionne à l'intérieur.

Un module a un seul commentaire de documentation, en haut du fichier, après la ligne `module` :

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

Le commentaire de module se place entre la ligne `module` et la première déclaration, et décrit le module dans son ensemble plutôt qu'une fonction en particulier.

> **Note**
> Dans un fichier `module main`, le commentaire de doc au-dessus de `fn main` est la description du programme lui-même, donc gardez-le en une phrase.

## Marquer le travail inachevé

Un commentaire `TODO` ou `FIXME` est une note au prochain lecteur, et les éditeurs le soulignent :

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

Gardez-les près de la ligne qu'ils décrivent, et donnez une raison — « TODO: support negative widths (#42) » est une tâche, « TODO » est une décoration.

## Les commentaires qui méritent leur place

Le commentaire utile dit pourquoi, parce que le code dit déjà quoi :

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

Le prochain lecteur voit que le délai double. Il ne voit pas que c'est délibéré.

## Exercices

1. Prenez un commentaire qui répète le code (`i++ // increment i`) et supprimez-le. Répétez jusqu'à ce que plus rien ne répète le code.
2. Écrivez un commentaire de doc pour une fonction écrite plus tôt, dans le style qu'attend `v doc`.
3. Lancez `v doc` sur un module qui vous appartient et vérifiez que chaque déclaration exportée a un commentaire.
