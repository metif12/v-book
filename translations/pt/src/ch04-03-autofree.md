# Autofree

Autofree é um modo em que o compilador insere chamadas a `free` para você, rastreando
o tempo de vida de cada valor em tempo de compilação em vez de rodar um coletor de lixo.

```bash
v -autofree main.v
```

## Como ele pensa

Todo valor na heap tem um dono. Quando o dono sai de escopo, o compilador
coloca uma liberação no fim daquele escopo. Retornar um valor move a posse para
o chamador; guardá-lo em uma struct move para lá.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## O que ele te custa

O compilador só pode liberar o que consegue seguir. Código que compartilha um valor de uma
forma que a análise não consegue provar segura é rejeitado em vez de vazar, e as
regras são mais rígidas que as de um coletor de rastreamento. É por isso que autofree é uma
escolha para ambientes restritos, não o padrão.

## Quando usar

- Você não pode entregar um coletor (alvos embarcados, WASM, código quase de tempo real).
- Você quer memória liberada deterministicamente no fim de um escopo.
- Não para programas comuns - o coletor é mais tolerante
  ([Coleta de Lixo](ch04-02-garbage-collection.md)).

## Comparado com o coletor

| | GC (padrão) | Autofree |
|---|---|---|
| Quem libera | O coletor em tempo de execução | O compilador, estaticamente |
| Segue dados compartilhados | Sim | Só o que consegue provar |
| Pausas | Pausas de rastreamento | Nenhuma |
| Restrições no seu código | Nenhuma | Regras mais rígidas |

## Referência

| Flag | Efeito |
|---|---|
| `-autofree` | Insere liberações no fim do escopo em vez de coletar |

## Exercícios

1. Compile o exemplo com e sem `-autofree` e observe que ambos imprimem o mesmo resultado.
2. Explique por que autofree não consegue seguir um array guardado em dois lugares.

## Próximo

[Referências](ch04-04-references.md)
