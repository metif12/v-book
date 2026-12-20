# La compilación y la aserción

La mayor ganancia suele ser la compilación de release:

```bash
v -prod -o bench bench.v
```

Un segundo ajuste, más pequeño, es el recolector de basura, elegido con `-gc`. El por defecto es Boehm en su modo estándar; `v help build-c` lista las variantes:

| Modo | Qué dice la ayuda |
|---|---|
| (por defecto) `-gc boehm` | El recolector de basura por defecto |
| `-gc boehm_full` / `boehm_full_opt` | Recolección completa, opcionalmente optimizada |
| `-gc boehm_incr` / `boehm_incr_opt` | Incremental/generacional, opcionalmente optimizada |
| `-gc boehm_leak` | Modo de detección de fugas, para depurar |
| `-gc none` | Sin recolector de basura |

Compara los números que obtengas, en ese orden, antes de tocar una línea de código:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Conserva una aserción

Un benchmark que calcula la respuesta equivocada rápido no vale nada. Cada ejemplo que compara dos implementaciones termina con `assert`:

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
