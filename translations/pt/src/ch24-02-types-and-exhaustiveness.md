# Types and Exhaustiveness

Um enum mais `match` faz um caso faltante virar erro de compilação:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Adicione uma quarta variante e esta função para de compilar até todo `match`
tratá-la. Isso é uma prova por construção: o compilador recusa o
programa incompleto.

## Options em vez de null

O sistema de tipos força o caso faltante a ser tratado:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Não há como usar o valor sem decidir o que `none` significa.
