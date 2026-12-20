# Guardas e invariantes

`$if` roda enquanto compila, e `$compile_error` transforma uma condição violada
em uma falha de build - uma forma simples de contrato em código genérico:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invariantes com assert

`assert` declara um invariante que precisa valer onde está escrito. Ele é verificado
em tempo de execução (e removido em builds `-prod`), então documenta e pega bugs
nas fronteiras - ele não prova o invariante.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Verificação de posse

`v -ownership` é uma análise estática opt-in que rejeita usar um valor depois que
ele foi movido - um use-after-free pego em tempo de compilação:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Veja [Coleta de Lixo](ch04-02-garbage-collection.md) para os modos.
