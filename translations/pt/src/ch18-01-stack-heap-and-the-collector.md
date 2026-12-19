# Stack, Heap and the Collector

Escalares locais e structs pequenas vivem na stack. Eles são baratos: alocar
um é mover o ponteiro de stack, e liberar um acontece automaticamente quando a
função retorna.

Memória de heap é diferente. Ela é alocada sob demanda, compartilhada através de ponteiros,
e liberada separadamente. Strings, arrays e maps são apoiados na heap, e uma struct
cujo endereço escapa de uma função é promovida para a heap pelo compilador.

É por isso que copiar se comporta diferente para os dois grupos:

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

Uma struct é um valor: `b := a` a copia, então `a` fica intacto. Uma variável de array
é um pequeno cabeçalho apontando para um buffer compartilhado: `ys := xs` copia o cabeçalho, então
ambos os nomes veem os mesmos elementos. Use `.clone()` quando quiser um array
independente.

## O coletor de lixo padrão

Por padrão V traz um coletor de lixo: memória de heap para a qual nada mais aponta
é recuperada para você. Você aloca normalmente e nunca chama `free`:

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

O coletor padrão é o Boehm-Demers-Weiser (`-gc boehm`). Ele
rastreia o que o programa ainda consegue alcançar e recupera o resto: memória que
nada aponta é liberada, e memória que ainda é alcançável é mantida, mesmo
que seja mantida um pouco mais do que estritamente necessário.

Você pode perguntar ao coletor o que ele está fazendo. `gc_heap_usage()` retorna uma
struct `GCHeapUsage` e `gc_memory_use()` retorna os bytes em uso:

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

O mesmo programa compilado com `-gc none` imprime `false` três vezes: sem um
coletor não há nada para reportar.
