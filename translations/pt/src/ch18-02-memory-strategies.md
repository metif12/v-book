# Estratégias de memória

`-gc none` desabilita o coletor por inteiro. A memória continua alocada até você
liberá-la ou o processo sair:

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

Para uma ferramenta de vida curta - um compilador, um conversor, um script - isso é muitas vezes um
ganho: sem rastreamento, sem pausas, e o sistema operacional recupera tudo na
saída. Para um programa de longa duração é um vazamento a menos que você libere com cuidado.

`free()` funciona em ponteiros e nos contêineres embutidos. Ele pertence a um
bloco `unsafe` - o compilador avisa quando é chamado fora de um:

```bash
v -gc none main.v
```

## Autofree

`-autofree` faz o compilador inserir chamadas a `free` onde o tempo de vida de um valor
termina, então menos objetos chegam ao coletor:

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

O compilador libera o que consegue provar que está morto e deixa o resto para o GC, então
autofree não é um interruptor que remove o coletor - é um complemento. Ele
ainda é marcado como trabalho em andamento; o coletor padrão continua sendo a escolha segura.
`-manualfree` desliga as liberações inseridas, por build ou por função com
`@[manualfree]`.

## Alocação em arena: `-prealloc`

`-prealloc` aloca de grandes arenas e as libera em massa. É voltado a
programas de vida curta, single-threaded e estilo lote - o mesmo nicho que
`-gc none`, sem as liberações manuais:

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

`v -prealloc run main.v` imprime `arena allocation`. A condição `$if prealloc`
deixa código de biblioteca se adaptar ao modo.

Para arenas com escopo dentro de um programa, importe o módulo `arena`. Enquanto uma arena é
empilhada em uma thread, as alocações dessa thread vêm dela e são liberadas
juntas:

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

O `clone()` copia cada resultado para fora da arena antes de `reset()` reutilizar sua
memória. Arenas mantêm a memória limitada em programas de longa duração compilados com
`-gc none`.
