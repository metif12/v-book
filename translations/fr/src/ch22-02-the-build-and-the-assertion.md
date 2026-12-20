# La compilation et l'assertion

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

## Gardez une assertion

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
