# Stratégies mémoire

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

## Autofree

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
