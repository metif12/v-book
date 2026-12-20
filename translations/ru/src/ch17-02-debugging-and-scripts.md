# Отладка и скрипты

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### Диагностика: v doctor и v env

`v doctor` печатает детали, нужные отчёту об ошибке: версию компилятора,
состояние git, окружение и найденную инструментальную цепочку C. Он также отмечает `vlib`,
не принадлежащий исполняемому файлу `v`, или копию репозитория не на том
коммите, из которого собран V.

```bash
v doctor
```

`v env` печатает настройки, которые использует компилятор, по одной на строку, со значением,
на которое V откатился бы, если переменная не задана, - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`. Одно имя даёт только его значение, что нужно подстановке
в оболочке, а `-json` даёт все сразу одним объектом:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Покрытие

Покрытие - процесс из двух шагов: скомпилировать с `-coverage`, запустить, затем прочитать
счётчики.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Удаляйте каталог покрытия между запусками: счётчики дописываются, поэтому
устаревший сообщает покрытие, которого больше нет. Иногда нужен `-no-skip-unused`,
чтобы функции, достижимые только через рефлексию, компилировались и учитывались.

## Уменьшение ошибки компилятора

`v reduce` минимизирует падающую программу до самого маленького исходника, который всё ещё
воспроизводит ошибку:

```bash
v reduce -m 'unknown function' bad.v
```

Без `-m` он ищет только ошибку компиляции C, поэтому ошибке проверяющего нужен
переданный текст. Результат попадает в `rpdc_<file>.v` в текущей папке.
Соедините его с `v bug`, который открывает предзаполненный issue на GitHub, - так отчёт
несёт минимальный воспроизводимый пример вместо файла, который вы случайно редактировали.

## Замер времени и повторение

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` - ответ, когда вы гадаете, какая из двух команд на самом деле
дешевле. `v repeat` запускает команду несколько раз и сообщает среднее и разброс,
с `-w` прогревочными запусками, `-s` сериями и пределами регрессии `-m`/`-f` для CI.
`v retry` - для нестабильных сетевых вызовов или занятого порта; `-r` и `-t` меняют его
пределы, а `--` перед командой не даёт её собственным флагам попасть в разбор V.

## Профилирование

Профилирование - это флаг сборки, а не команда. `-profile` инструментирует
программу, пишет профиль при выходе, а `-prof` - более короткое написание:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

В отчёте пять столбцов: число вызовов, общее время, собственное время, среднее
время и имя функции. Именно столбец собственного времени показывает, где
программа на самом деле проводит время, и по нему стоит сортировать:

```bash
sort -n -k3 profile.txt | tail
```

Полезные дополнения:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Для быстрого замера часто достаточно секундомера внутри программы -
[Производительность и бенчмаркинг](ch19-performance-and-benchmarking.md) содержит этот
шаблон.

