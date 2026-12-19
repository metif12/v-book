# Stack, Heap and the Collector

Les scalaires locaux et les petites structs vivent sur la pile. Ils sont bon marché : en allouer un revient à déplacer le pointeur de pile, et le libérer se fait automatiquement au retour de la fonction.

La mémoire du tas est différente. Elle est allouée à la demande, partagée via des pointeurs, et libérée séparément. Les chaînes, tableaux et maps sont adossés au tas, et une struct dont l'adresse s'échappe d'une fonction est promue au tas par le compilateur.

C'est pourquoi la copie se comporte différemment pour les deux groupes :

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

Une struct est une valeur : `b := a` la copie, donc `a` reste intact. Une variable tableau est un petit en-tête pointant vers un tampon partagé : `ys := xs` copie l'en-tête, donc les deux noms voient les mêmes éléments. Utilisez `.clone()` quand vous voulez un tableau indépendant.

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
