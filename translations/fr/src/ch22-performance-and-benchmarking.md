# Performance et benchmarking

Optimisez ce que vous avez mesuré, et arrêtez quand la mesure dit que vous pouvez arrêter. Ce chapitre montre comment mesurer un programme V, ce que les chiffres désignent généralement, et quels changements valent presque toujours la peine.

Deux règles le traversent. D'abord, un programme plus rapide doit toujours calculer la même réponse - chaque benchmark ici garde son assertion. Ensuite, un chiffre d'une seule exécution est du bruit : les temps varient avec la machine, la compilation et la météo, donc le livre ne vous promet jamais un gain précis, seulement un moyen de trouver le vôtre.

## Les bases

### Un micro-benchmark

Un chronomètre, une boucle, et assez d'itérations pour que le bruit du minuteur disparaisse :

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` démarre une horloge, et `sw.elapsed()` renvoie une `time.Duration` avec les accesseurs `nanoseconds()`, `microseconds()` et `milliseconds()`. Le bloc est `v no_run` parce que sa sortie est du timing - lancez-le vous-même, plusieurs fois.

Lancez-le plusieurs fois et prenez le meilleur chiffre plutôt que la moyenne : le bruit ne fait qu'ajouter du temps, donc le minimum est le plus proche de la vérité.

### La compilation compte plus que le code

Le plus gros gain est généralement la compilation de release :

```bash
v -prod -o bench bench.v
```

Un second réglage, plus petit, est le ramasse-miettes, choisi avec `-gc`. Le défaut est Boehm dans son mode standard ; `v help build-c` liste les variantes :

| Mode | Ce que dit l'aide |
|---|---|
| (défaut) `-gc boehm` | Le ramasse-miettes par défaut |
| `-gc boehm_full` / `boehm_full_opt` | Collecte complète, éventuellement optimisée |
| `-gc boehm_incr` / `boehm_incr_opt` | Incrémentale/générationnelle, éventuellement optimisée |
| `-gc boehm_leak` | Mode détection de fuites, pour le débogage |
| `-gc none` | Aucun ramasse-miettes du tout |

Comparez les chiffres obtenus, dans cet ordre, avant de toucher une ligne de code :

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

### Gardez une assertion

Un benchmark qui calcule vite la mauvaise réponse ne vaut rien. Chaque exemple qui compare deux implémentations se termine par `assert` :

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```

## Pour aller plus loin

### Où passe généralement le temps

Quatre choses expliquent la plupart des chemins lents dans un programme V :

1. **L'allocation dans une boucle.** Chaque `s += 'x'`, chaque littéral de tableau dans une boucle, et les interpolations de chaînes que le compilateur signale allouent.
2. **Une copie passée par erreur.** Une grosse struct passée sans `&` est copiée à chaque appel.
3. **Une recherche linéaire qui pourrait être une table.** Une clé de map est une recherche par hachage ; un parcours de tranche est `O(n)`.
4. **Une collection reconstruite à chaque usage.** Trier deux fois la même tranche, ré-analyser le même fichier.

### Chaînes : `+=` versus `strings.Builder`

`slow += part` peut allouer un nouveau tampon et copier l'ancien contenu à chaque itération. `strings.Builder` fait grandir un seul tampon à la place :

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` prend une capacité de départ, `write_string` ajoute, et `str()` renvoie la chaîne finie. La même forme s'applique aux tableaux.

### Tranches et capacité

Un tableau grandit en réallouant et copiant quand sa capacité est épuisée. Réserver d'avance transforme beaucoup de petites réallocations en une seule :

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` est le nombre d'éléments stockés ; `cap` est le nombre qui tient avant que le tampon doive grandir. `[]T{cap: n}` réserve sans changer `len`. Utilisez-le quand la taille finale est connue - construire une liste de 10 000 enregistrements devrait en réserver 10 000.

### Des références au lieu de copies

Une struct de quelques dizaines d'octets se copie à bon compte ; une struct contenant un tableau, une map ou une longue chaîne non. Passer une référence garde l'appel bon marché sans renoncer à l'immuabilité :

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` est en lecture seule : l'appelé ne peut pas modifier la valeur de l'appelant, donc la copie disparaît sans le risque de mutabilité. Un récepteur `mut` est l'autre moitié - il est aussi passé par référence, c'est pourquoi `add` ne copie pas la tranche à chaque appel.

### L'algorithme d'abord

Une recherche dans une map remplace un parcours linéaire quand la collection est grande :

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

La version avec map paie la construction de la map une fois puis répond en temps constant ; la version linéaire paie à chaque requête. Pour une seule recherche le parcours l'emporte, pour beaucoup la map - exactement le genre de décision qu'une mesure, pas une intuition, doit trancher.

### Laissez le compilateur aider

`-warn-about-allocs` avertit des allocations que la source ne montre pas : initialisation de tableau, interpolation de chaîne, concaténation de chaînes, transtypages vers des interfaces, et locales déplacées vers le tas parce que leur adresse s'échappe :

```bash
v -warn-about-allocs main.v
```

Lisez la liste une fois avant une release ; chaque avertissement nomme une ligne et un genre (`allocation (array initialization)`, `allocation (string interpolation)`), et beaucoup sont inoffensifs. Le but est de voir ceux qui sont dans des boucles.

`-profile file.txt` écrit un profil par fonction après l'exécution du programme. Chaque ligne a le nombre d'appels, le temps total, la moyenne par appel et le nom de la fonction, trié par nom :

```bash
v -profile profile.txt main.v
```

Lisez-le par temps total, pas par moyenne : la fonction qui a consommé le plus de temps au total est celle qui mérite du travail. Le profileur n'est pas sûr en multi-thread, donc traitez les profils de programmes concurrents avec méfiance. `-profile -` écrit sur stdout, et `-profile-fns a,b` limite le rapport aux fonctions choisies et à leurs appelées.

### Des attributs qui aident - avec prudence

Deux attributs valent la peine d'être connus :

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` demande au compilateur d'inliner une petite fonction. `@[direct_array_access]` désactive la vérification des bornes dans cette fonction, c'est pourquoi elle ne doit contenir que du code qui reste prouvablement dans les limites. Le drapeau `-no-bounds-checking` du compilateur fait la même chose globalement, et le texte d'aide note que l'impact de la vérification des bornes est généralement inférieur à 3 % - donc c'est un dernier recours après profilage, pas un premier geste.

### Benchmarker honnêtement

- Échauffez, puis mesurez : les premières itérations paient les caches et l'initialisation paresseuse.
- Fixez l'entrée ; un benchmark qui change ses données entre les exécutions mesure les données.
- Chronométrez le travail, pas la préparation : démarrez le chronomètre après avoir construit l'entrée.
- Comparez le même mode de compilation et la même machine.
- Gardez l'assertion dans le programme chronométré.
- Si un changement n'apparaît pas hors du bruit, il n'a pas eu lieu.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Chronométrer une compilation de debug | Les chiffres décrivent le mauvais binaire | Comparez des compilations `-prod` |
| Une exécution, un chiffre | Le bruit décide du « gagnant » | Lancez plusieurs fois, prenez le meilleur |
| Inclure la préparation dans la zone chronométrée | L'analyse écrase le code testé | Démarrez le chronomètre après la préparation |
| Benchmark sans assertion | Des réponses rapides et fausses | `assert` le résultat |
| `arr.len` utilisé comme capacité | Des réallocations imprévues | Réservez avec `[]T{cap: n}` |
| Optimiser avant de profiler | Du temps passé sur du code froid | `-profile`, puis travaillez le haut |
| `-prod` avec TinyCC | `tcc is not allowed with -prod` | Utilisez gcc ou clang |
| `@[direct_array_access]` sur du code risqué | Les accès hors bornes ne sont plus attrapés | Vérifiez vous-même les indices |

## Référence

| Élément | Signification |
|---|---|
| `time.new_stopwatch()` | Démarre un minuteur |
| `sw.elapsed()` | Une `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Accesseurs de durée |
| `strings.new_builder(cap)` | Tampon de chaîne extensible |
| `b.write_string(s)` / `b.str()` | Ajoute / termine |
| `[]T{cap: n}` | Tableau avec capacité réservée |
| `-prod` | Compilation de release |
| `-gc none` | Aucun ramasse-miettes |
| `-profile file.txt` | Profil par fonction |
| `-profile-fns a,b` | Limite le profilage à des fonctions |
| `-warn-about-allocs` | Avertit là où le code alloue |
| `-no-bounds-checking` | Désactive globalement les vérifications de bornes |
| `@[inline]` | Suggère l'inlining |
| `@[direct_array_access]` | Pas de vérification de bornes dans cette fonction |

## Exercices

1. Benchmarkez une recherche linéaire dans une tranche, puis la même tâche avec une map, et comparez - à quelle taille d'entrée la map l'emporte-t-elle ?
2. Réécrivez une boucle `s += part` avec `strings.Builder` et confirmez que le résultat est identique avec un `assert`.
3. Lancez `v -profile out.txt` sur un programme à vous et nommez les trois fonctions au temps total le plus élevé.
