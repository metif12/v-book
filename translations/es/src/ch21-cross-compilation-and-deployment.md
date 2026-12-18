# Compilación Cruzada y Despliegue

Un lenguaje compilado vale su costo al final del pipeline: un comando produce un binario sin runtime que instalar. Este capítulo cubre apuntar a otros sistemas operativos, construir un binario de release, y empaquetar lo que sale.

La idea única detrás de todo esto: V genera C para el *objetivo*, y un toolchain de C lo enlaza. `-os` y `-arch` eligen el objetivo; si obtienes un ejecutable depende de si hay un enlazador coincidente disponible.

## Lo básico

### Compilar para el host

Sin banderas, `v file.v` escribe un ejecutable junto al fuente, y `-o` dice dónde:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

Que `-o build/app` cree `build/` no es una suposición: V crea la ruta de salida.

### Elegir un objetivo

`-os` selecciona el sistema operativo y `-arch` la arquitectura de CPU:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Los objetivos probados continuamente son `windows`, `linux` y `macos`. `v help build-c` lista el resto - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` y más - pero el soporte cambia con el tiempo, así que la salida de ayuda de tu propio `v` es la autoridad.

Las propias releases de V incluyen binarios nativos de Windows ARM64, así que el compilador también corre nativamente en esa plataforma. La compilación cruzada *hacia* una arquitectura sigue sujeta a las reglas del toolchain del host de abajo.

Lo que realmente ocurre depende del host. Un programa que solo usa V puro no necesita bibliotecas del objetivo para *generar* código, pero el enlazado final igual ejecuta un compilador de C para el objetivo. En un host Windows con el compilador por defecto, un objetivo Linux se detiene en el enlazado:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

El mensaje es la instrucción. Genera C y entrégalo a un toolchain que conozca el objetivo:

```bash
v -os linux -o app.c main.v
```

En un host con el compilador cruzado correspondiente instalado, el mismo comando puede enlazar directamente; `-cc` selecciona el compilador de C, y la variable de entorno `VCROSS_COMPILER_NAME` sobrescribe el compilador cruzado por defecto para una sesión (la ayuda menciona `x86_64-w64-mingw32-gcc` para objetivos Windows y `clang` para objetivos Linux).

### El pseudo-objetivo `cross`

`-os cross` pide C portable en lugar de un binario:

```bash
v -os cross -o app.c main.v
```

El texto de ayuda es preciso al respecto: V no resuelve un `$if` dependiente del objetivo mientras genera; conserva cada rama y emite la condición como una guarda del preprocesador de C. Puedes ver el efecto en los archivos generados - una compilación `-os linux` contiene solo los literales de la rama Linux, mientras que una compilación `-os cross` los contiene todos. Las guardas tienen esta forma:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

Así se produce el `vc/v.c` de bootstrap: un archivo C que el compilador de cualquier plataforma puede terminar.

### Código específico de plataforma

`$if` es en tiempo de compilación: solo la rama correspondiente se emite para el objetivo.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

El bloque es `v no_run` porque su salida difiere por plataforma, pero ese es justamente el punto: la rama de la plataforma equivocada nunca se emite, así que una compilación cruzada nunca tiene que compilar la llamada al registro en Linux ni la llamada a `epoll` en Windows.

## Profundizando

### Compilaciones de producción

`-prod` activa las optimizaciones de V y convierte la mayoría de advertencias en errores:

```bash
v -prod -o app main.v
```

Esa segunda mitad es la parte útil en la práctica: una variable sin usar que es una advertencia en una compilación normal detiene una compilación de producción, así que `-prod` sirve además como puerta de calidad. Arregla la advertencia en lugar de silenciarla.

Vale la pena saberlo antes de confiar en ello:

- El tiempo de compilación sube.
- `-prod` es una bandera de compilación, no un modo de ejecución: compila primero, luego ejecuta el binario.
- TinyCC no es un compilador `-prod`; V se detiene con `tcc is not allowed with -prod`.
- El C optimizado igual pasa por tu compilador de C. Si el toolchain mismo está mal configurado, el error es un error de C, no de V.

### Configuración en tiempo de compilación

`-d flag=value` define una bandera de compilación, leída con `$d('flag', default)`:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

El mismo mecanismo mueve `$if`, incluidas banderas que solo existen en algunas compilaciones. El sufijo `?` significa "puede no estar definida":

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Ejecútalo sin más y imprime `trace off`; `v -d trace run trace.v` imprime `trace on`. Dos banderas predefinidas vienen del modo de compilación: `$if prod` es verdadera en una compilación `-prod`, y `$if debug` es verdadera en una compilación `-g`.

### Compilaciones de depuración y perfiles

`-g` conserva información de depuración y activa `$if debug`, que es el lugar para comprobaciones caras:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` imprime `checks enabled`; una compilación normal imprime `checks disabled`. La misma división con `-profile file.txt` registra tiempos por función - consulta el [Capítulo 22](ch22-performance-and-benchmarking.md).

### Backends

El backend por defecto es `c`. `v help build` lista los demás, y su madurez varía:

- `-b native` compila a código de máquina sin C. En un host amd64 está limitado a Linux/amd64: en Windows se detiene con `the amd64 backend currently supports only linux/amd64`.
- `-b js` emite JavaScript para un runtime JS como Node. Consulta `v help build-js` para lo que soporta tu compilación - el backend es experimental y no toda construcción de V sobrevive el viaje.

Para el despliegue, el valor seguro sigue siendo el backend de C: alcanza toda plataforma que V soporta, y el binario es un ejecutable nativo normal.

### Enviar el binario

Un pipeline de release para una CLI pequeña:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` falla cuando un archivo necesita formateo, y `v vet` informa construcciones sospechosas - ambos son buenas puertas. Archiva cada binario con un checksum y da a los archivos nombres que un usuario pueda instalar sin un README.

Un binario V de producción lleva el runtime de V dentro; contra lo que todavía enlaza es contra la biblioteca C del sistema operativo. El enlazado estático elimina incluso esa dependencia y es trabajo del toolchain de C, pasado a través de V:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` y `-ldflags` se pasan al compilador de C tal cual. En un Linux basado en musl también puedes fijar la libc con `-musl`, que es lo que comprueba la rama `$if musl ?` en código de biblioteca.

### Imágenes de contenedor

Como un binario de release es autocontenido, la etapa de runtime es trivial. Una compilación multi-etapa mantiene el compilador fuera de la imagen final:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Incrustar assets

Un servidor que necesita un archivo CSS y un favicon es más fácil de enviar cuando viven dentro del binario. `v bin2v` convierte archivos en código V:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

El archivo generado guarda cada archivo como una constante:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` convierte el array de bytes de vuelta en un `string`. Las constantes generadas son privadas a su módulo, así que genéralas en el módulo que las usa - normalmente `main`, como arriba. El binario entonces no tiene sorpresas de directorio de trabajo: los assets siempre están ahí.

### Actualizar el toolchain

`v up` actualiza el compilador a la última versión desde el repositorio de V, y de paso comprueba el TinyCC incluido:

```bash
v up
```

Ejecútalo entre releases, no en medio de uno - un compilador nuevo puede añadir advertencias que una compilación `-prod` convierte en errores.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Enlazar cruzado a otro SO sin un toolchain del objetivo | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` y compila con el toolchain del objetivo, o compila en el objetivo |
| `-os linux -arch arm64` desde un host Windows | El sysroot incluido solo tiene archivos de runtime x86_64 | Compila para arm64 en el objetivo o en CI |
| Esperar que `-os` ejecute el binario | Una compilación cruzada produce un archivo que no puedes ejecutar en el host | Ejecútalo en el objetivo (o un emulador) |
| `-prod` con el TinyCC por defecto | `tcc is not allowed with -prod` | Usa gcc o clang |
| Salida dependiente de la plataforma en una prueba | La salida esperada difiere por SO | Prueba las ramas por plataforma con `$if` y afirma por rama |
| Hacer commit antes de formatear | `v fmt -verify` falla el pipeline | Ejecuta `v fmt -w .` |

## Referencia

| Bandera / comando | Significado |
|---|---|
| `-o path` | Ruta de salida; se crean los directorios padre |
| `-os <os>` | Sistema operativo objetivo |
| `-os cross` | C portable, todas las ramas `$if` conservadas como guardas |
| `-arch <arch>` | Arquitectura de CPU objetivo |
| `-cc <compiler>` | Compilador de C a usar |
| `-prod` | Compilación optimizada; la mayoría de advertencias se vuelven errores |
| `-g` | Compilación de depuración; activa `$if debug` |
| `-d flag[=value]` | Define en tiempo de compilación, leído con `$d` |
| `-gc <mode>` | Elección de recolector de basura; `-gc none` lo desactiva |
| `-cflags <flag>` | Pasa una bandera al compilador de C |
| `-ldflags <flag>` | Pasa una bandera al enlazador |
| `-musl` / `-glibc` | Fija la libc objetivo |
| `-b <backend>` | `c` (por defecto), `native`, `js`, ... |
| `v bin2v` | Incrusta archivos como código V |
| `v up` | Actualiza el compilador de V |
| `v fmt -verify .` / `v vet .` | Puertas de formato y lint |

## Ejercicios

1. Compila cruzado un "hello, world" para Windows desde tu máquina, y comprueba el tipo del binario con `file app.exe`.
2. Añade un define `-d version=` a un programa e imprímelo desde `$d`.
3. Escribe un programa que imprima el SO para el que se *compiló*, compílalo para dos objetivos a salida `.c`, y encuentra la rama seleccionada en cada archivo generado.
