# Collections

Tableaux, tableaux fixes, maps et chaînes. Les chapitres sont [Collections](ch08-collections.md) et [Chaînes de caractères](ch08-03-strings.md).

## Tableaux

```v
fn main() {
	mut nums := [3, 1, 2]
	nums << 4
	nums.sort()
	println(nums)
	println(nums.len)
	println(nums[0])
	println(nums[1..3])
}
```
```output
[1, 2, 3, 4]
4
1
[2, 3]
```

`<<` ajoute, `[a..b]` découpe, et `sort()` trie sur place.

## Tableaux de taille fixe

Un `[N]T` a sa longueur dans le type et est une valeur, pas une référence :

```v
fn main() {
	grid := [3]int{}
	println(grid.len)
	println(grid)
}
```
```output
3
[0, 0, 0]
```

## Maps

```v
fn main() {
	mut ages := map[string]int{}
	ages['ada'] = 36
	ages['linus'] = 56
	println(ages['ada'])
	println('linus' in ages)
	ages.delete('linus')
	println(ages.len)
}
```
```output
36
true
1
```

L'ordre d'itération des maps n'est pas stable, donc évitez d'afficher une map elle-même.

## Chaînes de caractères

```v
fn main() {
	s := 'Hello, V'
	println(s.len)
	println(s.to_upper())
	println(s.contains('V'))
	println(s.split(', '))
	println(s.replace('V', 'World'))
}
```
```output
8
HELLO, V
true
['Hello', 'V']
Hello, World
```

## Construire une chaîne

```v
import strings

fn main() {
	mut sb := strings.new_builder(16)
	for word in ['V', 'is', 'fast'] {
		sb.write_string(word)
		sb.write_string(' ')
	}
	println(sb.str().trim_space())
}
```
```output
V is fast
```

## Suivant

[Chapitre 9 : Gestion des erreurs](ch09-error-handling.md).
