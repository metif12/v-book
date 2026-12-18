# Bonjour le monde

Tout programme V commence quelque part. Cette page est le rituel complet, par l'exemple - voir [Bonjour, le Monde !](ch01-02-hello-world.md) pour la prose.

## Le plus petit programme

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` est le point d'entrée, et `println` écrit une ligne sur la sortie standard.

## Des valeurs dans la ligne

L'interpolation de chaînes utilise `${...}` entre guillemets simples :

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## Commentaires

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## Les instructions s'exécutent dans l'ordre

Les accolades groupent les instructions, il n'y a pas de points-virgules, et `main` les exécute de haut en bas :

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## Suivant

Continuez avec [Variables et types](by-example-02-variables-and-types.md), ou lisez [Chapitre 1 : Premiers pas](ch01-getting-started.md) pour l'histoire complète.
