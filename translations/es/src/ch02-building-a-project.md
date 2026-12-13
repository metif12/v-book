# Capítulo 2: Construyendo un Proyecto

Un programa es más que un archivo. Un proyecto V tiene una estructura de carpetas, un manifiesto, un formateador y pruebas - y `v` te da los cuatro. Este capítulo configura el flujo de trabajo que usarás en todos los proyectos posteriores.

## Lo que aprenderás

- [Estructura del Proyecto](ch02-01-project-structure.md) - carpetas, módulos y el punto de entrada.
- [v.mod](ch02-02-vmod.md) - el manifiesto del proyecto y sus dependencias.
- [Formateo con v fmt](ch02-03-formatting.md) - un estilo canónico, escrito por la herramienta.
- [Pruebas con v test](ch02-04-testing.md) - pruebas que se ejecutan con un solo comando.

## Una probada

`v init` genera el esqueleto de un proyecto en el directorio actual. Su `main.v` es el programa que ya conoces:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Luego, los cuatro comandos del capítulo:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## Cómo leer este capítulo

- **Nuevo en V:** sigue las cuatro páginas en orden - se construyen unas sobre otras.
- **Vienes de otro lenguaje:** las diferencias interesantes son la regla de V de un módulo por directorio y la ausencia de un archivo de gestor de paquetes más allá de `v.mod`.
- **Configurando un proyecto nuevo:** las tablas de referencia de [Estructura del Proyecto](ch02-01-project-structure.md) y [v.mod](ch02-02-vmod.md) son todo lo que necesitas.

## Resumen

Ahora tienes un proyecto que se ejecuta, se formatea y se prueba a sí mismo. El siguiente capítulo es el lenguaje en sí.

## Siguiente

[Capítulo 3: Conceptos Comunes](ch03-common-concepts.md)
