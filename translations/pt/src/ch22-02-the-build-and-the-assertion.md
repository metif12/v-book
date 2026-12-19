# The Build and the Assertion

O maior ganho único geralmente é o build de release:

```bash
v -prod -o bench bench.v
```

Um segundo ajuste, menor, é o coletor de lixo, escolhido com `-gc`. O
padrão é Boehm no seu modo padrão; `v help build-c` lista as variantes:

| Modo | O que o help diz |
|---|---|
| (padrão) `-gc boehm` | O coletor de lixo padrão |
| `-gc boehm_full` / `boehm_full_opt` | Coleta completa, opcionalmente otimizada |
| `-gc boehm_incr` / `boehm_incr_opt` | Incremental/generacional, opcionalmente otimizada |
| `-gc boehm_leak` | Modo de detecção de vazamentos, para depuração |
| `-gc none` | Nenhum coletor de lixo |

Compare os números que você obtém, nessa ordem, antes de tocar em uma linha de código:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Mantenha uma asserção

Um benchmark que calcula a resposta errada rapidamente não vale nada. Todo
exemplo que compara duas implementações termina com `assert`:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
