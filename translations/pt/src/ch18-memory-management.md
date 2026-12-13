# Capítulo 18: Aprofundamento em Gerenciamento de Memória

Todo valor em um programa vive em algum lugar: no frame de stack de uma função, ou na
heap onde ele pode sobreviver ao frame que o criou. Quem libera a memória da heap
depois - um coletor de lixo, o compilador, ou você - é a escolha
sobre a qual este capítulo trata. A resposta padrão de V funciona para quase todo programa; o
resto deste capítulo é para os casos em que você precisa de outra.

## O básico

### Stack e heap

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

### O coletor de lixo padrão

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

### Desligando o coletor: `-gc none`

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

### Autofree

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

### Alocação em arena: `-prealloc`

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

## Aprofundando

### VGC: o coletor próprio de V

V também traz seu próprio coletor, escrito em V: `-gc vgc`. É um coletor
mark-and-sweep tricolor concorrente com marcação paralela e alocação por classes de tamanho,
e como é código V mais um pequeno cabeçalho de plataforma, também
funciona ao compilar cruzado. Ele é selecionado explicitamente:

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

Boehm ainda é o padrão; `-gc vgc` é o opt-in. Os modos disponíveis são
listados na referência.

### Verificação de posse: `-ownership`

V tem um sistema de posse opcional, inspirado em Rust, que pega use-after-move
em tempo de compilação. Ele fica desligado por padrão e é habilitado com `-ownership`. Ele rastreia
valores possuídos - strings criadas com `.to_owned()` ou `.clone()`, e agregados
que contêm campos donos - e rejeita usar um depois que ele foi movido:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Atribuir um valor possuído o move; passá-lo para uma função por valor o move
também. `.clone()` faz uma cópia independente, e `&` empresta sem
mover:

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

O modo de posse define uma flag de compilação `ownership`, então o código pode se adaptar:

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

É um verificador, não um substituto do coletor: um programa pode ser compilado
com `-ownership` e qualquer modo de GC. Rode-o em um programa que já funciona, e
corrija o que ele reporta - ou deixe desligado, que é o que a maioria dos programas faz.

### Layout de struct: `sizeof`, packing e posicionamento na heap

`sizeof` e `__offsetof` expõem o que o compilador decidiu sobre um tipo:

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

Esses números são para um build de 64 bits. Uma struct recebe padding para cada campo começar
em um offset alinhado - é por isso que `Mixed` é maior que a soma de seus campos.
`@[packed]` remove o padding quando tamanho importa mais que velocidade:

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

`@[heap]` é a outra direção: ele diz ao compilador para sempre alocar uma
struct na heap, o que importa quando uma referência a ela precisa sobreviver à
função que a criou:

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

### Struct of arrays: `@[soa]`

Para dados que são varridos campo a campo - partículas, entidades, colunas de uma
tabela - um array de structs desperdiça cache: cada elemento arrasta todos os seus campos
junto. `@[soa]` faz o backend C gerar um tipo companheiro struct-of-arrays
para uma struct: um array por campo, mais `len` e `cap`, com
`_new`, `_push`, `_get`, `_free` e helpers relacionados. O companheiro é um tipo
no nível de C, então você o alcança através de interop com C:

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

Percorrer cada `id` toca só o array `id` - esse é o ponto do
layout.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Usar `byte` | `byte(65)` é `unknown function: byte` | Use `u8`; `sizeof(u8) == 1` |
| `-gc none` em um programa de longa duração | A memória cresce sem limite | Mantenha o coletor, use `-autofree`, ou libere manualmente |
| `-prealloc` em um servidor | Arenas são liberadas em massa, não por requisição | Use o coletor ou arenas com escopo do `arena` |
| Passar uma string possuída duas vezes com `-ownership` | Erro de compilação: use of moved value | Faça `.clone()` dela ou passe `&s` |
| Usar um valor depois de `free()` | Comportamento indefinido - a memória pode ser reutilizada | Libere só o que você não usa mais |
| Esperar que a atribuição de `[]int` copie | Os dois nomes compartilham o buffer | Chame `.clone()` |
| Imprimir um endereço como se fosse estável | Ele muda entre execuções e builds | Nunca compare endereços impressos |

## Referência

### Flags de coletor e memória

| Flag | Efeito |
|---|---|
| (padrão) / `-gc boehm` | Coletor conservativo Boehm |
| `-gc boehm_full`, `-gc boehm_incr` | Coleta completa / incremental-generacional |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | Variantes otimizadas das duas |
| `-gc boehm_leak` | Modo de detecção de vazamentos para `gc_check_leaks()` |
| `-gc none` | Sem coletor; libere manualmente ou deixe o SO limpar |
| `-gc vgc` | O coletor mark-and-sweep concorrente próprio de V |
| `-autofree` | Insere liberações onde valores morrem |
| `-manualfree` | Não as insere |
| `-prealloc` | Alocação em arena para programas em lote de vida curta |
| `-ownership` | Verificação de move/borrow em tempo de compilação |
| `-race` | Detector de corridas; não usa GC nem `-prealloc` |

### Atributos de alocação

| Atributo | Efeito |
|---|---|
| `@[heap]` | Sempre aloca a struct na heap |
| `@[packed]` | Remove o padding entre campos |
| `@[soa]` | Gera um tipo companheiro struct-of-arrays |

### Funções de runtime

| Função | Significado |
|---|---|
| `gc_collect()` | Roda uma coleta agora (se houver um coletor) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Bytes de blocos alocados atualmente em uso |
| `gc_check_leaks()` | Reporta vazamentos sob `-gc boehm_leak`; no-op caso contrário |
| `free(ptr)` | Libera um ponteiro (em `unsafe`) |
| `container.free()` | Libera um array, map ou string (em `unsafe`) |

### Condições de tempo de compilação

| Condição | Verdadeira quando |
|---|---|
| `prealloc` | Compilado com `-prealloc` |
| `autofree` | Compilado com `-autofree` |
| `ownership ?` | Compilado com `-ownership` |
| `gcboehm` | Usando Boehm |
| `vgc ?` | Usando VGC |

## Exercícios

1. Rode o exemplo de uso de heap com o GC padrão e com `-gc none`, e explique cada booleano.
2. Escreva uma struct com um campo string, passe-a por valor para uma função duas vezes sob `-ownership`, leia o erro, depois corrija com um parâmetro `&`.
3. Adicione `@[packed]` a uma struct contendo um `u8` e um `int`, e compare `sizeof` com e sem ele.

## Próximo

[Capítulo 19: Ferramentas](ch19-tooling.md)
