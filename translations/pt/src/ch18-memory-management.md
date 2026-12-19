# Capítulo 18: Aprofundamento em Gerenciamento de Memória

Todo valor em um programa vive em algum lugar: no frame de stack de uma função, ou na
heap onde ele pode sobreviver ao frame que o criou. Quem libera a memória da heap
depois - um coletor de lixo, o compilador, ou você - é a escolha
sobre a qual este capítulo trata. A resposta padrão de V funciona para quase todo programa; o
resto deste capítulo é para os casos em que você precisa de outra.


## In this chapter

- [Stack, Heap and the Collector](ch18-01-stack-heap-and-the-collector.md)
- [Memory Strategies](ch18-02-memory-strategies.md)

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
