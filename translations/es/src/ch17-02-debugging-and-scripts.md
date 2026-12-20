# Depuración y scripts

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

#### Diagnosticar: v doctor y v env

`v doctor` imprime los detalles que necesita un informe de bug: la versión del compilador, el estado de git, el entorno, y el toolchain de C que encontró. También señala un `vlib` que no pertenece al ejecutable `v`, o un checkout que no está en el commit desde el que se compiló V.

```bash
v doctor
```

`v env` imprime los ajustes que usa el compilador, uno por línea, con el valor al que V recurriría cuando una variable no está definida - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Un nombre da solo su valor, que es lo que quiere una sustitución de shell, y `-json` los da todos como un objeto:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Cobertura

La cobertura es un proceso de dos pasos: compila con `-coverage`, ejecuta, y luego lee los contadores.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Borra el directorio de cobertura entre ejecuciones: los contadores se añaden, así que uno viejo informa cobertura que ya no existe. A veces hace falta `-no-skip-unused` para que las funciones solo alcanzables por reflexión se compilen y se cuenten.

## Reducir un error del compilador

`v reduce` minimiza un programa que falla al código más pequeño que todavía reproduce el error:

```bash
v reduce -m 'unknown function' bad.v
```

Sin `-m`, solo busca un error de compilación de C, así que un error de un checker necesita su texto pasado. El resultado aterriza en `rpdc_<file>.v` en la carpeta actual. Combínalo con `v bug`, que abre un issue prellenado en GitHub, para que el informe lleve un reproductor mínimo en lugar del archivo que estabas editando por casualidad.

## Cronometrar y repetir

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` es la respuesta cuando te preguntas cuál de dos comandos es realmente más barato. `v repeat` ejecuta un comando varias veces e informa una media y dispersión, con `-w` ejecuciones de calentamiento, `-s` series y `-m`/`-f` límites de regresión para CI. `v retry` es para llamadas de red inestables o un puerto ocupado; `-r` y `-t` cambian sus límites, y `--` antes del comando mantiene sus propias banderas fuera del parser de V.

## Perfilado

El perfilado es una bandera de compilación más que un comando. `-profile` instrumenta el programa, escribe un perfil cuando sale, y `-prof` es la forma corta:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

El informe tiene cinco columnas: número de llamadas, tiempo total, tiempo exclusivo, tiempo promedio, y el nombre de la función. La columna de tiempo exclusivo es la que muestra dónde pasa realmente el tiempo el programa, y es por la que hay que ordenar:

```bash
sort -n -k3 profile.txt | tail
```

Compañeros útiles:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Para una medición rápida, un cronómetro dentro del programa suele bastar - [Rendimiento y Benchmarking](ch19-performance-and-benchmarking.md) tiene el patrón.

