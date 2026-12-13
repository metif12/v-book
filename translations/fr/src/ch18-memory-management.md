# Chapitre 18 : Approfondissement de la gestion mémoire

Chaque valeur d'un programme vit quelque part : dans la frame de pile d'une fonction, ou sur le tas où elle peut survivre à la frame qui l'a créée. Qui libère ensuite la mémoire du tas - un ramasse-miettes, le compilateur, ou vous - est le choix dont traite ce chapitre. La réponse par défaut de V convient à presque tous les programmes ; le reste de ce chapitre est pour les cas où il vous en faut une autre.

## Les bases

### Pile et tas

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

### Le ramasse-miettes par défaut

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

### Désactiver le collecteur : `-gc none`

`-gc none` désactive entièrement le collecteur. La mémoire reste allouée jusqu'à ce que vous la libériez ou que le processus se termine :

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

Pour un outil éphémère - un compilateur, un convertisseur, un script - c'est souvent un gain : pas de parcours, pas de pauses, et le système d'exploitation récupère tout à la sortie. Pour un programme de longue durée, c'est une fuite sauf si vous libérez avec soin.

`free()` fonctionne sur les pointeurs et sur les conteneurs intégrés. Il appartient à un bloc `unsafe` - le compilateur avertit quand il est appelé en dehors :

```bash
v -gc none main.v
```

### Autofree

`-autofree` fait insérer par le compilateur des appels `free` là où la durée de vie d'une valeur se termine, donc moins d'objets atteignent jamais le collecteur :

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

Le compilateur libère ce qu'il peut prouver mort et laisse le reste au GC, donc autofree n'est pas un interrupteur qui supprime le collecteur - c'est un complément. Il est toujours marqué en cours de développement ; le collecteur par défaut reste le choix sûr. `-manualfree` désactive les libérations insérées, par compilation ou par fonction avec `@[manualfree]`.

### Allocation par arène : `-prealloc`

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

## Pour aller plus loin

### VGC : le collecteur de V

V embarque aussi son propre collecteur, écrit en V : `-gc vgc`. C'est un collecteur concurrent tri-color mark-and-sweep avec marquage parallèle et allocation par classes de taille, et comme c'est du code V plus un petit en-tête de plateforme, il fonctionne aussi en compilation croisée. Il se sélectionne explicitement :

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm reste le défaut ; `-gc vgc` est un choix explicite. Les modes disponibles sont listés dans la référence.

### Vérification de propriété : `-ownership`

V a un système de propriété optionnel, inspiré de Rust, qui attrape l'usage après déplacement à la compilation. Il est désactivé par défaut et s'active avec `-ownership`. Il suit les valeurs possédées - les chaînes créées avec `.to_owned()` ou `.clone()`, et les agrégats qui contiennent des champs possédants - et rejette l'usage d'une valeur après son déplacement :

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Affecter une valeur possédée la déplace ; la passer à une fonction par valeur la déplace aussi. `.clone()` en fait une copie indépendante, et `&` emprunte sans déplacer :

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

Le mode ownership définit un drapeau de compilation `ownership`, donc le code peut s'adapter :

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

C'est un vérificateur, pas un remplacement du collecteur : un programme peut être compilé avec `-ownership` et n'importe quel mode GC. Lancez-le sur un programme qui marche déjà, et corrigez ce qu'il signale - ou laissez-le désactivé, ce que font la plupart des programmes.

### Disposition des structs : `sizeof`, emballage et placement sur le tas

`sizeof` et `__offsetof` exposent ce que le compilateur a décidé d'un type :

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

Ces nombres valent pour une compilation 64 bits. Une struct est remplie pour que chaque champ commence à un décalage aligné - c'est pourquoi `Mixed` est plus grand que la somme de ses champs. `@[packed]` retire le remplissage quand la taille compte plus que la vitesse :

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` est l'autre direction : il dit au compilateur d'allouer toujours une struct sur le tas, ce qui compte quand une référence vers elle doit survivre à la fonction qui l'a créée :

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Structures de tableaux : `@[soa]`

Pour des données parcourues champ par champ - particules, entités, colonnes d'une table - un tableau de structs gaspille le cache : chaque élément traîne tous ses champs avec lui. `@[soa]` fait générer par le backend C un type compagnon structure-de-tableaux pour une struct : un tableau par champ, plus `len` et `cap`, avec `_new`, `_push`, `_get`, `_free` et des aides associées. Le compagnon est un type de niveau C, donc vous l'atteignez par l'interop C :

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

Parcourir chaque `id` ne touche que le tableau `id` - c'est le but de cette disposition.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Utiliser `byte` | `byte(65)` donne `unknown function: byte` | Utilisez `u8` ; `sizeof(u8) == 1` |
| `-gc none` dans un programme de longue durée | La mémoire croît sans limite | Gardez le collecteur, utilisez `-autofree`, ou libérez à la main |
| `-prealloc` dans un serveur | Les arènes sont libérées en bloc, pas par requête | Utilisez le collecteur ou les arènes à portée `arena` |
| Passer deux fois une chaîne possédée avec `-ownership` | Erreur de compilation : use of moved value | Faites `.clone()` ou passez `&s` |
| Utiliser une valeur après `free()` | Comportement indéfini - la mémoire peut être réutilisée | Ne libérez que ce que vous n'utilisez plus |
| Croire que l'affectation `[]int` copie | Les deux noms partagent le tampon | Appelez `.clone()` |
| Afficher une adresse comme si elle était stable | Elle change entre exécutions et compilations | Ne comparez jamais des adresses affichées |

## Référence

### Drapeaux de collecteur et de mémoire

| Drapeau | Effet |
|---|---|
| (défaut) / `-gc boehm` | Collecteur conservateur Boehm |
| `-gc boehm_full`, `-gc boehm_incr` | Collecte complète / incrémentale-générationnelle |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | Variantes optimisées des deux |
| `-gc boehm_leak` | Mode de détection de fuites pour `gc_check_leaks()` |
| `-gc none` | Aucun collecteur ; libérez à la main ou laissez l'OS nettoyer |
| `-gc vgc` | Le collecteur concurrent mark-and-sweep de V |
| `-autofree` | Insère des libérations là où les valeurs meurent |
| `-manualfree` | Ne les insère pas |
| `-prealloc` | Allocation par arène pour les programmes éphémères |
| `-ownership` | Vérification des déplacements/emprunts à la compilation |
| `-race` | Détecteur de courses ; n'utilise aucun GC ni `-prealloc` |

### Attributs d'allocation

| Attribut | Effet |
|---|---|
| `@[heap]` | Alloue toujours la struct sur le tas |
| `@[packed]` | Retire le remplissage entre les champs |
| `@[soa]` | Génère un type compagnon structure-de-tableaux |

### Fonctions d'exécution

| Fonction | Signification |
|---|---|
| `gc_collect()` | Lance une collecte maintenant (s'il y a un collecteur) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Octets de blocs alloués actuellement utilisés |
| `gc_check_leaks()` | Signale les fuites sous `-gc boehm_leak` ; sans effet sinon |
| `free(ptr)` | Libère un pointeur (dans `unsafe`) |
| `container.free()` | Libère un tableau, map ou chaîne (dans `unsafe`) |

### Conditions à la compilation

| Condition | Vraie quand |
|---|---|
| `prealloc` | Compilé avec `-prealloc` |
| `autofree` | Compilé avec `-autofree` |
| `ownership ?` | Compilé avec `-ownership` |
| `gcboehm` | Utilise Boehm |
| `vgc ?` | Utilise VGC |

## Exercices

1. Lancez l'exemple d'usage du tas avec le GC par défaut et avec `-gc none`, et expliquez chaque booléen.
2. Écrivez une struct avec un champ chaîne, passez-la par valeur à une fonction deux fois sous `-ownership`, lisez l'erreur, puis corrigez avec un paramètre `&`.
3. Ajoutez `@[packed]` à une struct contenant un `u8` et un `int`, et comparez `sizeof` avec et sans.

## Suivant

[Chapitre 19 : Outillage](ch19-tooling.md)
