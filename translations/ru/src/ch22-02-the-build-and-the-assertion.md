# The Build and the Assertion

Самое большое ускорение обычно даёт релизная сборка:

```bash
v -prod -o bench bench.v
```

Вторая, меньшая ручка - сборщик мусора, выбираемый через `-gc`. По умолчанию
Boehm в стандартном режиме; `v help build-c` перечисляет варианты:

| Режим | Что говорит справка |
|---|---|
| (по умолчанию) `-gc boehm` | Сборщик мусора по умолчанию |
| `-gc boehm_full` / `boehm_full_opt` | Полная сборка, при желании оптимизированная |
| `-gc boehm_incr` / `boehm_incr_opt` | Инкрементальная/поколенческая, при желании оптимизированная |
| `-gc boehm_leak` | Режим поиска утечек, для отладки |
| `-gc none` | Совсем без сборщика мусора |

Сравните полученные числа в этом порядке, прежде чем трогать хоть строку кода:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Сохраняйте assert

Бенчмарк, который быстро вычисляет неверный ответ, бесполезен. Каждый
пример, сравнивающий две реализации, заканчивается `assert`:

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
