# ¡Hola, Mundo!

El primer programa con el que empieza todo libro:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

Guárdalo como `hello.v` y ejecútalo:

```bash
v run hello.v
```

## De qué está hecho el programa

- `fn main()` - el punto de entrada. Todo ejecutable tiene exactamente una función `main`; V empieza ahí y se detiene cuando retorna.
- `println(...)` - un builtin que imprime su argumento y un salto de línea.
- `'Hello, World!'` - un literal de string. Los strings de V se escriben con comillas simples.

## Ejecutándolo de distintas formas

| Comando | Hace |
|---|---|
| `v run hello.v` | Compila en memoria y ejecuta de inmediato |
| `v hello.v` | Construye `hello.exe` (Windows) o `hello` |
| `v -o hello.exe hello.v` | Construye con un nombre elegido |
| `v -o hello.c hello.v` | Se detiene en C, escribe el código fuente generado |

El último vale la pena verlo una vez: V compila a través de C. `hello.v` se convierte en C, y el compilador de C construye el ejecutable. Por eso V compila rápido y aun así produce un binario nativo pequeño.

## Imprimiendo a stderr

`println` escribe a la salida estándar; `eprintln` escribe a la salida de error, que es donde van los diagnósticos:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

Ambas líneas aparecen en una terminal, pero una shell puede redirigirlas por separado (`program > out.txt 2> err.txt`).

## Comentarios

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## Una pequeña variación

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` interpola cualquier expresión dentro de un string.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Falta `fn main()` | El enlazador no tiene punto de entrada | Añádelo |
| Escribir `main()` sin `fn` | Error de parseo | `fn main() { ... }` |
| Paréntesis desbalanceados | Error de parseo señalando la línea | Cuenta `(` y `)` |
| Ejecutar `v run` desde otra carpeta | No se encuentra el archivo | Pasa la ruta, o haz `cd` primero |

## Ejercicios

1. Cambia el saludo y ejecútalo con `v run`.
2. Compílalo con `v` y ejecuta el ejecutable resultante.
3. Escribe un programa que imprima tu nombre en stdout y una advertencia en stderr.

## Siguiente

[¡Hola, V!](ch01-03-hello-v.md)
