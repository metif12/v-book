# Ramasse-miettes

Chaque allocation sur le tas a besoin de quelqu'un pour la libérer. La réponse par défaut de V est un ramasse-miettes : il trouve la mémoire vers laquelle plus rien ne pointe et la récupère. La plupart des programmes gardent ce défaut et n'y pensent jamais.

## Le collecteur par défaut

V utilise le ramasse-miettes conservateur Boehm-Demers-Weiser sauf si vous demandez un autre mode. « Conservateur » signifie qu'il traite comme pointeur tout ce qui y ressemble : il peut garder un objet en vie un peu plus longtemps que nécessaire, mais il ne libère jamais un objet encore accessible.

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Vous n'appelez jamais `free()` pour cela. Le compromis est un peu de CPU pour le parcours, et de la mémoire qui peut être rendue plus tard que vous ne le voudriez.

## Choisir un mode

| Mode | Drapeau | Qui libère | Idéal pour |
|---|---|---|---|
| GC Boehm (défaut) | `-gc boehm` ou rien | Le collecteur | Programmes ordinaires, serveurs, tout ce qui tourne longtemps |
| Aucun collecteur | `-gc none` | Vous, ou l'OS à la sortie | Outils éphémères, compilateurs, tâches par lots |
| Arène | `-prealloc` | Tout d'un coup, à la sortie | Travail par lots ponctuel et mono-thread |
| Autofree | `-autofree` | Le compilateur insère les libérations | Programmes qui ne doivent pas faire tourner de collecteur |

## -gc none

```bash
v -gc none main.v
```

Rien n'est collecté. La mémoire reste jusqu'à ce que vous la libériez ou que le processus se termine. Pour un outil qui s'exécute une fois et sort - un compilateur, un convertisseur, un script - c'est souvent un gros gain : pas de parcours, pas de pauses, et le système d'exploitation récupère tout à la sortie.

Ce que vous abandonnez : un cycle de références fuit, et un programme de longue durée grossit sans limite à moins de libérer à la main avec `unsafe { ptr.free() }` (voir [Gestion mémoire](ch04-ownership-and-memory.md)).

## -prealloc

```bash
v -prealloc main.v
```

Les allocations viennent de grandes arènes, et tout est libéré quand le processus se termine. Cela convient aux programmes éphémères, mono-thread, de style par lots - pas aux serveurs.

## -autofree

Le compilateur insère des libérations là où une valeur cesse d'être utilisée. C'est plus strict que le collecteur : partager une valeur d'une façon que le compilateur ne peut pas suivre est rejeté plutôt que fui. [Autofree](ch04-03-autofree.md) le couvre.

## Nouveau dans la série 0.5.x

V 0.5.2 a ajouté deux fonctionnalités mémoire qui valent la peine d'être connues :

- **VGC** - un collecteur concurrent tri-color mark-and-sweep écrit en V (traduit de Go), aux côtés des modes classiques ci-dessus.
- **`-ownership`** - un vérificateur optionnel à la compilation qui rejette l'usage d'une valeur après son déplacement :

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Compilations avec détection de courses

`-race` a besoin du collecteur par défaut : `-gc none` et `-prealloc` cachent les allocations à ThreadSanitizer. Un programme que vous voulez tester pour les courses est un programme que vous exécutez sous le GC.

## Pour aller plus loin

- Boehm arrête le monde pendant son parcours. Une boucle chaude sensible à la latence devrait allouer peu, sinon les pauses apparaîtront dans la queue de latence.
- La mémoire n'est pas rendue au système d'exploitation rapidement, donc le RSS d'un processus peut rester élevé après un pic. C'est normal pour les collecteurs.
- `v -stats run main.v` rapporte les allocations - mesurez avant de changer de mode.

## Référence

| Drapeau | Effet |
|---|---|
| (défaut) / `-gc boehm` | Collecteur à parcours Boehm |
| `-gc none` | Aucun collecteur ; nettoyage manuel ou par l'OS |
| `-prealloc` | Allocation par arène, libérée à la sortie |
| `-autofree` | Libérations insérées par le compilateur |
| `-ownership` | Vérification des déplacements à la compilation (pas un collecteur) |
| `-race` | Détecteur de courses ; nécessite le collecteur par défaut |

## Exercices

1. Compilez le même programme avec le GC par défaut et avec `-gc none`, et comparez la sortie de `v -stats run`.
2. Expliquez pourquoi un serveur ne devrait pas être compilé avec `-prealloc`.
3. Pourquoi `-race` refuse-t-il de fonctionner avec `-gc none` ?

## Le ramasse-miettes par défaut

Par défaut, V embarque un ramasse-miettes : la mémoire du tas vers laquelle plus rien ne pointe est récupérée pour vous. Vous allouez normalement et n'appelez jamais `free` :

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Le collecteur par défaut est le collecteur Boehm-Demers-Weiser (`-gc boehm`). Il parcourt ce que le programme peut encore atteindre et récupère le reste : la mémoire vers laquelle plus rien ne pointe est libérée, et celle qui est encore atteignable est gardée, même un peu plus longtemps que strictement nécessaire.

Vous pouvez demander au collecteur ce qu'il fait. `gc_heap_usage()` renvoie une struct `GCHeapUsage` et `gc_memory_use()` renvoie les octets utilisés :

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

Le même programme compilé avec `-gc none` affiche `false` trois fois : sans collecteur il n'y a rien à rapporter.

## Allocation par arène : `-prealloc`

`-prealloc` alloue depuis de grandes arènes et les libère en bloc. Il vise les programmes éphémères, mono-thread, de style par lots - le même créneau que `-gc none`, sans les libérations manuelles :

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` affiche `arena allocation`. La condition `$if prealloc` permet au code de bibliothèque de s'adapter au mode.

Pour des arènes à portée limitée dans un programme, importez le module `arena`. Tant qu'une arène est empilée sur un thread, les allocations de ce thread en viennent et sont libérées ensemble :

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

Le `clone()` copie chaque résultat hors de l'arène avant que `reset()` ne réutilise sa mémoire. Les arènes gardent la mémoire bornée dans les programmes de longue durée compilés avec `-gc none`.

## Suivant

[Autofree](ch04-03-autofree.md)
