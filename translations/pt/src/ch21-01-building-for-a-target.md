# Building for a Target

Sem flags, `v file.v` escreve um executável ao lado do código-fonte, e `-o`
diz onde:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` criar `build/` não é um palpite: V cria o caminho de saída.

## Escolhendo um alvo

`-os` seleciona o sistema operacional e `-arch` a arquitetura de CPU:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Os alvos testados continuamente são `windows`, `linux` e `macos`. `v help
build-c` lista o resto - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` e mais - mas o suporte a eles muda com o tempo, então a saída de help
do seu próprio `v` é a autoridade.

As próprias releases de V incluem binários nativos para Windows ARM64, então o compilador roda
nativamente nessa plataforma também. Compilar *para* uma arquitetura continua
sujeito às regras da toolchain do host abaixo.

O que realmente acontece depende do host. Um programa que só usa V puro
não precisa de bibliotecas do alvo para *gerar* código, mas o link final ainda roda um
compilador C para o alvo. Em um host Windows com o compilador padrão, um
alvo Linux para no link:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

A mensagem é a instrução. Gere C e entregue a uma toolchain que
conhece o alvo:

```bash
v -os linux -o app.c main.v
```

Em um host com o compilador cruzado correspondente instalado, o mesmo comando pode
linkar diretamente; `-cc` seleciona o compilador C, e a
variável de ambiente `VCROSS_COMPILER_NAME` substitui o compilador cruzado
padrão por uma sessão (o help nota `x86_64-w64-mingw32-gcc` para alvos
Windows e `clang` para alvos Linux).
