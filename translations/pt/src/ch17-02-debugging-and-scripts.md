# Depuração e scripts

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

#### Diagnosticando: v doctor e v env

`v doctor` imprime os detalhes que um relatório de bug precisa: a versão do compilador, o estado
do git, o ambiente, e a toolchain C que encontrou. Ele também sinaliza uma `vlib`
que não pertence ao executável `v`, ou um checkout que não está no
commit de onde V foi compilado.

```bash
v doctor
```

`v env` imprime as configurações que o compilador usa, uma por linha, com o valor
para o qual V recorreria quando uma variável não está definida - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`. Um nome dá só seu valor, que é o que uma
substituição de shell quer, e `-json` dá todos eles como um objeto:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Cobertura

Cobertura é um processo de duas etapas: compile com `-coverage`, execute, depois leia os
contadores.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Apague o diretório de cobertura entre execuções: os contadores são anexados, então um
antigo reporta cobertura que não existe mais. `-no-skip-unused` às vezes é necessário
para que funções só alcançáveis por reflexão sejam compiladas e contadas.

## Encolhendo um erro de compilador

`v reduce` minimiza um programa que falha para o menor código-fonte que ainda
reproduz o erro:

```bash
v reduce -m 'unknown function' bad.v
```

Sem `-m`, ele só procura um erro de compilação C, então um erro de checker precisa
do texto passado. O resultado cai em `rpdc_<file>.v` na pasta atual.
Combine com `v bug`, que abre uma issue pré-preenchida no GitHub, para o relatório
carregar um reprodutor mínimo em vez do arquivo que você estava editando.

## Cronometrando e repetindo

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` é a resposta quando você se pergunta qual de dois comandos é realmente
mais barato. `v repeat` executa um comando várias vezes e reporta uma média e dispersão,
com execuções de aquecimento `-w`, séries `-s` e limites de regressão `-m`/`-f` para CI.
`v retry` é para chamadas de rede instáveis ou uma porta ocupada; `-r` e `-t` mudam seus
limites, e `--` antes do comando mantém as flags dele fora do parser de V.

## Profiling

Profiling é uma flag de build em vez de um comando. `-profile` instrumenta o
programa, escreve um profile quando ele sai, e `-prof` é a grafia mais curta:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

O relatório tem cinco colunas: contagem de chamadas, tempo total, tempo exclusivo, tempo
médio, e o nome da função. A coluna de tempo exclusivo é o que mostra onde o
programa realmente gasta seu tempo, e é nela que se ordena:

```bash
sort -n -k3 profile.txt | tail
```

Companheiros úteis:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Para uma medição rápida, um cronômetro dentro do programa geralmente basta -
[Desempenho e Benchmarking](ch19-performance-and-benchmarking.md) tem o
padrão.

