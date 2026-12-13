# Olá, Mundo!

O primeiro programa com que todo livro começa:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

Salve como `hello.v`, depois execute:

```bash
v run hello.v
```

## Do que o programa é feito

- `fn main()` - o ponto de entrada. Todo executável tem exatamente uma função `main`;
  V começa ali e para quando ela retorna.
- `println(...)` - um builtin que imprime seu argumento e uma nova linha.
- `'Hello, World!'` - um literal de string. Strings em V são escritas com aspas simples.

## Executando de formas diferentes

| Comando | Faz |
|---|---|
| `v run hello.v` | Compila na memória e executa imediatamente |
| `v hello.v` | Gera `hello.exe` (Windows) ou `hello` |
| `v -o hello.exe hello.v` | Compila com um nome escolhido |
| `v -o hello.c hello.v` | Para em C, escreve o código-fonte gerado |

O último vale a pena ver uma vez: V compila através de C. `hello.v` vira C,
e o compilador C constrói o executável. É por isso que V é rápido de compilar e
ainda produz um binário nativo pequeno.

## Imprimindo em stderr

`println` escreve na saída padrão; `eprintln` escreve na saída de erro,
que é onde diagnósticos pertencem:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

Ambas as linhas aparecem em um terminal, mas um shell pode redirecioná-las
separadamente (`program > out.txt 2> err.txt`).

## Comentários

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## Uma pequena variação

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` interpola qualquer expressão em uma string.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Falta `fn main()` | O linker não tem ponto de entrada | Adicione |
| Escrever `main()` sem `fn` | Erro de parse | `fn main() { ... }` |
| Parênteses desbalanceados | Erro de parse apontando a linha | Conte `(` e `)` |
| Executar `v run` de outra pasta | O arquivo não é encontrado | Passe o caminho, ou `cd` primeiro |

## Exercícios

1. Mude a saudação e execute com `v run`.
2. Compile com `v` e execute o executável resultante.
3. Escreva um programa que imprime seu nome na saída padrão e um aviso na saída de erro.

## Próximo

[Olá, V!](ch01-03-hello-v.md)
