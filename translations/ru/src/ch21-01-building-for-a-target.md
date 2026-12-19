# Building for a Target

Без флагов `v file.v` пишет исполняемый файл рядом с исходником, а `-o`
говорит, куда:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

То, что `-o build/app` создаёт `build/`, не догадка: V создаёт выходной путь.

## Выбор цели

`-os` выбирает операционную систему, а `-arch` - архитектуру CPU:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Непрерывно тестируются цели `windows`, `linux` и `macos`. `v help
build-c` перечисляет остальные - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` и другие - но их поддержка со временем меняется, поэтому справка вашего
собственного `v` - это источник истины.

Релизы самого V включают нативные бинарники Windows ARM64, поэтому компилятор работает
нативно и на этой платформе. Кросс-компиляция *в* архитектуру по-прежнему
подчиняется правилам инструментальной цепочки хоста, описанным ниже.

Что произойдёт на самом деле, зависит от хоста. Программе, использующей только чистый V,
для *генерации* кода не нужны библиотеки цели, но финальная линковка всё равно запускает
C-компилятор для цели. На хосте Windows со стандартным компилятором цель Linux
останавливается на линковке:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Сообщение - это инструкция. Сгенерируйте C и отдайте его инструментальной цепочке, которая
знает цель:

```bash
v -os linux -o app.c main.v
```

На хосте с установленным подходящим кросс-компилятором та же команда может
слинковать напрямую; `-cc` выбирает C-компилятор, а
переменная окружения `VCROSS_COMPILER_NAME` на сессию переопределяет кросс-компилятор
по умолчанию (справка упоминает `x86_64-w64-mingw32-gcc` для целей Windows
и `clang` для целей Linux).
